package controller;

import dao.AdminDAO;
import dao.UserDAO;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;           // Tomcat 10+: use jakarta.servlet.*
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final AdminDAO adminDAO = new AdminDAO();   // keeps existing admin accounts working as teachers

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String role = req.getParameter("role");
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if (!"teacher".equals(role) && !"student".equals(role)) {
            fail(req, resp, "Choose Teacher or Student.");
            return;
        }
        if (username == null || password == null
                || username.trim().isEmpty() || password.isEmpty()) {
            fail(req, resp, "Enter both your username and password.");
            return;
        }
        username = username.trim();

        try {
            String fullName = userDAO.authenticate(role, username, password);
            if (fullName == null && "teacher".equals(role) && adminDAO.validate(username, password)) {
                fullName = username;                      // legacy admin account
            }

            if (fullName == null) {
                fail(req, resp, "Wrong username or password for a " + role
                        + " account. Check the role, username and password and try again.");
                return;
            }

            HttpSession old = req.getSession(false);
            if (old != null) {
                old.invalidate();                         // fresh session on login
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("role", role);
            session.setAttribute("user", username);
            session.setAttribute("fullName", fullName);
            session.setMaxInactiveInterval(30 * 60);      // 30 minutes

            if ("teacher".equals(role)) {
                session.setAttribute("admin", username);  // existing dashboard.jsp checks this
                resp.sendRedirect(req.getContextPath() + "/teacher");
            } else {
                resp.sendRedirect(req.getContextPath() + "/student-dashboard");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            fail(req, resp, "Can't reach the database. Check that MySQL is running.");
        }
    }

    private void fail(HttpServletRequest req, HttpServletResponse resp, String message)
            throws ServletException, IOException {
        req.setAttribute("error", message);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }
}
