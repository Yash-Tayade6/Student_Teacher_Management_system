package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import util.Db;

/** Everything about classes, students-in-class, subjects, results, notices, events and deadlines. */
public class ClassDAO {

    // ---------- small helpers ----------
    private List<Map<String, Object>> query(String sql, Object... p) throws SQLException {
        try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < p.length; i++) ps.setObject(i + 1, p[i]);
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                List<Map<String, Object>> out = new ArrayList<>();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++) row.put(md.getColumnLabel(i), rs.getObject(i));
                    out.add(row);
                }
                return out;
            }
        }
    }

    private int update(String sql, Object... p) throws SQLException {
        try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < p.length; i++) ps.setObject(i + 1, p[i]);
            return ps.executeUpdate();
        }
    }

    // ---------- classes and students ----------
    public List<Map<String, Object>> classesOf(String teacher) throws SQLException {
        return query("SELECT id, name FROM classes WHERE teacher_username = ? ORDER BY id", teacher);
    }

    public long createClass(String teacher, String name) throws SQLException {
        try (Connection c = Db.getConnection();
             PreparedStatement ps = c.prepareStatement(
                     "INSERT INTO classes (name, teacher_username) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, name);
            ps.setString(2, teacher);
            ps.executeUpdate();
            try (ResultSet k = ps.getGeneratedKeys()) {
                k.next();
                return k.getLong(1);
            }
        }
    }

    public boolean ownsClass(String teacher, long classId) throws SQLException {
        return !query("SELECT 1 FROM classes WHERE id = ? AND teacher_username = ?", classId, teacher).isEmpty();
    }

    /** Students who have signed up but are not in any class yet. */
    public List<Map<String, Object>> unassignedStudents() throws SQLException {
        return query("SELECT username, full_name AS fullName FROM users WHERE role = 'student' "
                + "AND username NOT IN (SELECT student_username FROM class_students) ORDER BY full_name");
    }

    public List<Map<String, Object>> studentsIn(long classId) throws SQLException {
        return query("SELECT cs.student_username AS username, u.full_name AS fullName "
                + "FROM class_students cs JOIN users u ON u.username = cs.student_username "
                + "WHERE cs.class_id = ? ORDER BY u.full_name", classId);
    }

    public void addStudent(long classId, String username) throws SQLException {
        update("INSERT IGNORE INTO class_students (student_username, class_id) "
                + "SELECT username, ? FROM users WHERE username = ? AND role = 'student'", classId, username);
    }

    public void removeStudent(long classId, String username) throws SQLException {
        update("DELETE r FROM results r JOIN subjects s ON s.id = r.subject_id "
                + "WHERE s.class_id = ? AND r.student_username = ?", classId, username);
        update("DELETE FROM class_students WHERE class_id = ? AND student_username = ?", classId, username);
    }

    // ---------- subjects and results ----------
    public List<Map<String, Object>> subjectsIn(long classId) throws SQLException {
        return query("SELECT id, code, name, credits FROM subjects WHERE class_id = ? ORDER BY code", classId);
    }

    public void addSubject(long classId, String code, String name, int credits) throws SQLException {
        update("INSERT INTO subjects (class_id, code, name, credits) VALUES (?, ?, ?, ?)", classId, code, name, credits);
    }

    /** Every student in the class with their marks/attendance for one subject (null if not entered yet). */
    public List<Map<String, Object>> results(long classId, long subjectId) throws SQLException {
        return query("SELECT cs.student_username AS username, u.full_name AS fullName, r.marks, r.attended, r.held "
                + "FROM class_students cs JOIN users u ON u.username = cs.student_username "
                + "LEFT JOIN results r ON r.subject_id = ? AND r.student_username = cs.student_username "
                + "WHERE cs.class_id = ? ORDER BY u.full_name", subjectId, classId);
    }

    public void saveResult(long subjectId, String username, int marks, int attended, int held) throws SQLException {
        update("INSERT INTO results (subject_id, student_username, marks, attended, held) VALUES (?, ?, ?, ?, ?) AS nv "
                + "ON DUPLICATE KEY UPDATE marks = nv.marks, attended = nv.attended, held = nv.held",
                subjectId, username, marks, attended, held);
    }

    // ---------- notices, events, deadlines ----------
    public List<Map<String, Object>> noticesOf(long classId) throws SQLException {
        return query("SELECT id, title, body, created_at AS createdAt FROM notices "
                + "WHERE class_id = ? ORDER BY created_at DESC, id DESC LIMIT 10", classId);
    }

    public List<Map<String, Object>> eventsOf(long classId) throws SQLException {
        return query("SELECT id, title, event_date AS eventDate, place FROM events "
                + "WHERE class_id = ? AND event_date >= CURDATE() ORDER BY event_date", classId);
    }

    public List<Map<String, Object>> deadlinesOf(long classId) throws SQLException {
        return query("SELECT d.id, d.title, d.due_date AS dueDate, s.code AS code FROM deadlines d "
                + "LEFT JOIN subjects s ON s.id = d.subject_id "
                + "WHERE d.class_id = ? AND d.due_date >= CURDATE() ORDER BY d.due_date", classId);
    }

    public void addNotice(long classId, String title, String body) throws SQLException {
        update("INSERT INTO notices (class_id, title, body) VALUES (?, ?, ?)", classId, title, body);
    }

    public void addEvent(long classId, String title, java.sql.Date date, String place) throws SQLException {
        update("INSERT INTO events (class_id, title, event_date, place) VALUES (?, ?, ?, ?)", classId, title, date, place);
    }

    public void addDeadline(long classId, Long subjectId, String title, java.sql.Date date) throws SQLException {
        update("INSERT INTO deadlines (class_id, subject_id, title, due_date) VALUES (?, ?, ?, ?)",
                classId, subjectId, title, date);
    }

    /** type is one of: subject, notice, event, deadline. */
    public void deleteRow(String type, long id, long classId) throws SQLException {
        String table;
        switch (type) {
            case "subject":  table = "subjects";  break;
            case "notice":   table = "notices";   break;
            case "event":    table = "events";    break;
            case "deadline": table = "deadlines"; break;
            default: return;
        }
        update("DELETE FROM " + table + " WHERE id = ? AND class_id = ?", id, classId);
    }

    // ---------- student side ----------
    public Map<String, Object> classOfStudent(String username) throws SQLException {
        List<Map<String, Object>> rows = query(
                "SELECT c.id, c.name, COALESCE(u.full_name, c.teacher_username) AS teacher "
                + "FROM class_students cs JOIN classes c ON c.id = cs.class_id "
                + "LEFT JOIN users u ON u.username = c.teacher_username WHERE cs.student_username = ?", username);
        return rows.isEmpty() ? null : rows.get(0);
    }

    public List<Map<String, Object>> subjectsFor(String username, long classId) throws SQLException {
        return query("SELECT s.code, s.name, s.credits, r.marks, r.attended, r.held FROM subjects s "
                + "LEFT JOIN results r ON r.subject_id = s.id AND r.student_username = ? "
                + "WHERE s.class_id = ? ORDER BY s.code", username, classId);
    }
}
