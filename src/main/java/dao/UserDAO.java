package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

import util.Db;
import util.PasswordUtil;

/** Teachers and students live in one "users" table, told apart by the role column. */
public class UserDAO {

    /** Returns false if the username is already taken. */
    public boolean register(String role, String fullName, String username, String password)
            throws SQLException {
        String sql = "INSERT INTO users (role, full_name, username, password_hash) VALUES (?,?,?,?)";
        try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, role);
            ps.setString(2, fullName);
            ps.setString(3, username);
            ps.setString(4, PasswordUtil.hash(password));
            ps.executeUpdate();
            return true;
        } catch (SQLIntegrityConstraintViolationException dup) {
            return false;
        }
    }

    /** Returns the user's full name when role + username + password match, otherwise null. */
    public String authenticate(String role, String username, String password) throws SQLException {
        String sql = "SELECT full_name, password_hash FROM users WHERE role = ? AND username = ?";
        try (Connection c = Db.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, role);
            ps.setString(2, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && PasswordUtil.verify(password, rs.getString("password_hash"))) {
                    return rs.getString("full_name");
                }
            }
        }
        return null;
    }

}
