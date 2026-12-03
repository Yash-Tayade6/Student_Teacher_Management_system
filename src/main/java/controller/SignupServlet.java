package controller;

import dao.UserDAO;

import java.io.IOException;
import java.sql.SQLException;
import java.util.regex.Pattern;

import javax.servlet.ServletException;           // Tomcat 10+: use jakarta.servlet.*
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/signup")
public class SignupServlet extends HttpServlet {

    private static final Pattern USERNAME = Pattern.compile("^[A-Za-z0-9_.]{3,30}$");
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/signup.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        String role = req.getParameter("role");
        String fullName = trim(req.getParameter("fullName"));
        String username = trim(req.getParameter("username"));
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirm");

        // Keep what they typed (HTML-escaped) so a failed signup doesn't wipe the form
        req.setAttribute("fullNameValue", esc(fullName));
        req.setAttribute("usernameValue", esc(username));

        if (!"teacher".equals(role) && !"student".equals(role)) {
            fail(req, resp, "Choose Teacher or Student.");
        } else if (fullName.length() < 2 || fullName.length() > 80) {
            fail(req, resp, "Enter your full name.");
        } else if (!USERNAME.matcher(username).matches()) {
            fail(req, resp, "Username must be 3-30 letters, numbers, dots or underscores.");
        } else if (password == null || password.length() < 8) {
            fail(req, resp, "Password must be at least 8 characters.");
        } else if (!password.equals(confirm)) {
            fail(req, resp, "The two passwords do not match.");
        } else {
            try {
                if (userDAO.register(role, fullName, username, password)) {
                    resp.sendRedirect(req.getContextPath() + "/login?registered=1&role=" + role);
                } else {
                    fail(req, resp, "That username is taken. Try another one.");
                }
            } catch (SQLException e) {
                e.printStackTrace();
                fail(req, resp, "Can't reach the database. Check that MySQL is running.");
            }
        }
    }

    private void fail(HttpServletRequest req, HttpServletResponse resp, String message)
            throws ServletException, IOException {
        req.setAttribute("error", message);
        req.getRequestDispatcher("/signup.jsp").forward(req, resp);
    }

    private static String trim(String s) { return s == null ? "" : s.trim(); }

    private static String esc(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
