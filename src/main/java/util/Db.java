package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * The one place that knows how to reach MySQL.
 *
 * Settings come from environment variables, so no password is stored in the code:
 *   DB_URL       (optional) default: jdbc:mysql://localhost:3306/student_db
 *   DB_USER      (optional) default: root
 *   DB_PASSWORD  (required) your MySQL password
 */
public final class Db {

    private static final String URL  = env("DB_URL", "jdbc:mysql://localhost:3306/student_db");
    private static final String USER = env("DB_USER", "root");
    private static final String PASS = System.getenv("DB_PASSWORD");

    private Db() {}

    private static String env(String name, String fallback) {
        String v = System.getenv(name);
        return (v == null || v.isEmpty()) ? fallback : v;
    }

    public static Connection getConnection() throws SQLException {
        if (PASS == null) {
            throw new SQLException("DB_PASSWORD environment variable is not set. See the README.");
        }
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
