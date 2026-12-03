package controller;

import dao.ClassDAO;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.servlet.ServletException;           // Tomcat 10+: use jakarta.servlet.*
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/teacher")
public class TeacherServlet extends HttpServlet {

    private final ClassDAO dao = new ClassDAO();

    private static String teacher(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null || !"teacher".equals(s.getAttribute("role"))) return null;
        return (String) s.getAttribute("user");
    }

    private static long id(Map<String, Object> m) { return ((Number) m.get("id")).longValue(); }

    private static long toLong(String s, long fallback) {
        try { return Long.parseLong(s.trim()); } catch (RuntimeException e) { return fallback; }
    }

    private static Integer toInt(String s) {
        try { return Integer.valueOf(s.trim()); } catch (RuntimeException e) { return null; }
    }

    private static String trim(String s) { return s == null ? "" : s.trim(); }

    // ---------- show the dashboard ----------
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String t = teacher(req);
        if (t == null) { resp.sendRedirect(req.getContextPath() + "/login?role=teacher"); return; }

        HttpSession ses = req.getSession();
        String flash = (String) ses.getAttribute("flash");
        ses.removeAttribute("flash");

        req.setAttribute("classes", new ArrayList<Object>());
        try {
            List<Map<String, Object>> classes = dao.classesOf(t);
            req.setAttribute("classes", classes);

            Map<String, Object> current = null;
            long want = toLong(req.getParameter("classId"), -1);
            for (Map<String, Object> c : classes) if (id(c) == want) current = c;
            if (current == null && !classes.isEmpty()) current = classes.get(0);

            if (current != null) {
                long cid = id(current);
                req.setAttribute("current", current);
                req.setAttribute("students", dao.studentsIn(cid));
                req.setAttribute("unassigned", dao.unassignedStudents());
                List<Map<String, Object>> subjects = dao.subjectsIn(cid);
                req.setAttribute("subjects", subjects);
                req.setAttribute("notices", dao.noticesOf(cid));
                req.setAttribute("events", dao.eventsOf(cid));
                req.setAttribute("deadlines", dao.deadlinesOf(cid));

                Map<String, Object> subject = null;
                long sid = toLong(req.getParameter("subjectId"), -1);
                for (Map<String, Object> s : subjects) if (id(s) == sid) subject = s;
                if (subject == null && !subjects.isEmpty()) subject = subjects.get(0);
                if (subject != null) {
                    req.setAttribute("subject", subject);
                    req.setAttribute("results", dao.results(cid, id(subject)));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            flash = "Can't reach the database. Check that MySQL is running.";
        }
        req.setAttribute("flash", flash);
        req.getRequestDispatcher("/WEB-INF/views/teacher-dashboard.jsp").forward(req, resp);
    }

    // ---------- every form on the page posts here ----------
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String t = teacher(req);
        if (t == null) { resp.sendRedirect(req.getContextPath() + "/login?role=teacher"); return; }
        req.setCharacterEncoding("UTF-8");

        String action = trim(req.getParameter("action"));
        long classId = toLong(req.getParameter("classId"), -1);
        long subjectId = toLong(req.getParameter("subjectId"), -1);
        String flash = null;

        try {
            if ("createClass".equals(action)) {
                String name = trim(req.getParameter("name"));
                if (name.isEmpty() || name.length() > 60) {
                    flash = "Enter a class name (up to 60 characters).";
                } else {
                    classId = dao.createClass(t, name);
                    flash = "Class created. Add your students next.";
                }
            } else if (classId < 0 || !dao.ownsClass(t, classId)) {
                flash = "That class isn't yours.";
                classId = -1;
            } else {
                switch (action) {
                    case "addStudent":
                        dao.addStudent(classId, trim(req.getParameter("username")));
                        flash = "Student added to the class.";
                        break;
                    case "removeStudent":
                        dao.removeStudent(classId, trim(req.getParameter("username")));
                        flash = "Student removed from the class.";
                        break;
                    case "addSubject": {
                        String code = trim(req.getParameter("code")), name = trim(req.getParameter("name"));
                        Integer credits = toInt(req.getParameter("credits"));
                        if (code.isEmpty() || code.length() > 12 || name.isEmpty() || name.length() > 60
                                || credits == null || credits < 1 || credits > 10) {
                            flash = "Enter a code (up to 12 characters), a name and credits from 1 to 10.";
                        } else {
                            dao.addSubject(classId, code, name, credits);
                            flash = "Subject added.";
                        }
                        break;
                    }
                    case "saveResults":
                        flash = saveResults(req, classId, subjectId);
                        break;
                    case "addNotice": {
                        String title = trim(req.getParameter("title")), body = trim(req.getParameter("body"));
                        if (title.isEmpty() || title.length() > 120 || body.length() > 500) {
                            flash = "Enter a title (up to 120 characters) and a message up to 500 characters.";
                        } else {
                            dao.addNotice(classId, title, body);
                            flash = "Notice posted.";
                        }
                        break;
                    }
                    case "addEvent": {
                        String title = trim(req.getParameter("title")), place = trim(req.getParameter("place"));
                        LocalDate date = parseDate(req.getParameter("date"));
                        if (title.isEmpty() || title.length() > 120 || place.length() > 80 || date == null) {
                            flash = "Enter an event title and pick a date.";
                        } else {
                            dao.addEvent(classId, title, java.sql.Date.valueOf(date), place);
                            flash = "Event added.";
                        }
                        break;
                    }
                    case "addDeadline": {
                        String title = trim(req.getParameter("title"));
                        LocalDate date = parseDate(req.getParameter("date"));
                        Long sid = null;
                        long wanted = toLong(req.getParameter("deadlineSubject"), -1);
                        for (Map<String, Object> s : dao.subjectsIn(classId)) if (id(s) == wanted) sid = wanted;
                        if (title.isEmpty() || title.length() > 120 || date == null) {
                            flash = "Enter a deadline title and pick a date.";
                        } else {
                            dao.addDeadline(classId, sid, title, java.sql.Date.valueOf(date));
                            flash = "Deadline added.";
                        }
                        break;
                    }
                    case "delete":
                        dao.deleteRow(trim(req.getParameter("type")), toLong(req.getParameter("id"), -1), classId);
                        flash = "Removed.";
                        break;
                    default:
                        flash = "Unknown action.";
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            flash = "Something went wrong saving that. Check that MySQL is running and the tables exist.";
        }

        req.getSession().setAttribute("flash", flash);
        String to = req.getContextPath() + "/teacher";
        if (classId >= 0) {
            to += "?classId=" + classId + (subjectId >= 0 ? "&subjectId=" + subjectId : "");
        }
        resp.sendRedirect(to);
    }

    private String saveResults(HttpServletRequest req, long classId, long subjectId) throws SQLException {
        Set<Long> valid = new HashSet<>();
        for (Map<String, Object> s : dao.subjectsIn(classId)) valid.add(id(s));
        if (!valid.contains(subjectId)) return "Pick a subject first.";

        int saved = 0, skipped = 0;
        for (Map<String, Object> st : dao.studentsIn(classId)) {
            String u = (String) st.get("username");
            String m = trim(req.getParameter("marks_" + u));
            String a = trim(req.getParameter("att_" + u));
            String h = trim(req.getParameter("held_" + u));
            if (m.isEmpty() && a.isEmpty() && h.isEmpty()) continue;
            Integer mi = toInt(m), ai = toInt(a), hi = toInt(h);
            if (mi == null || ai == null || hi == null || mi < 0 || mi > 100 || ai < 0 || hi < 0 || ai > hi) {
                skipped++;
                continue;
            }
            dao.saveResult(subjectId, u, mi, ai, hi);
            saved++;
        }
        return saved + " saved"
                + (skipped > 0 ? ", " + skipped + " skipped. Fill all three boxes, keep marks between 0 and 100, "
                        + "and don't let attended go above classes held." : ".");
    }

    private static LocalDate parseDate(String s) {
        try { return LocalDate.parse(trim(s)); } catch (RuntimeException e) { return null; }
    }
}
