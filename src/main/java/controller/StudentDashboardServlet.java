package controller;

import dao.ClassDAO;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Map;

import javax.servlet.ServletException;           // Tomcat 10+: use jakarta.servlet.*
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/student-dashboard")
public class StudentDashboardServlet extends HttpServlet {

    private final ClassDAO dao = new ClassDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession s = req.getSession(false);
        if (s == null || !"student".equals(s.getAttribute("role"))) {
            resp.sendRedirect(req.getContextPath() + "/login?role=student");
            return;
        }
        String username = (String) s.getAttribute("user");

        req.setAttribute("subjects", new ArrayList<Object>());
        req.setAttribute("notices", new ArrayList<Object>());
        req.setAttribute("events", new ArrayList<Object>());
        req.setAttribute("deadlines", new ArrayList<Object>());
        try {
            Map<String, Object> cls = dao.classOfStudent(username);
            req.setAttribute("cls", cls);
            if (cls != null) {
                long id = ((Number) cls.get("id")).longValue();
                req.setAttribute("subjects", dao.subjectsFor(username, id));
                req.setAttribute("notices", dao.noticesOf(id));
                req.setAttribute("events", dao.eventsOf(id));
                req.setAttribute("deadlines", dao.deadlinesOf(id));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("dbError", "Can't reach the database. Check that MySQL is running.");
        }
        req.getRequestDispatcher("/WEB-INF/views/student-dashboard.jsp").forward(req, resp);
    }
}
