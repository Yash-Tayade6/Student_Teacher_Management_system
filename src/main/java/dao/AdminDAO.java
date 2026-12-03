package dao;

import java.sql.SQLException;

/** Legacy admin login hook. Not used: teachers sign in through the normal users table. Always returns false. */
public class AdminDAO {
    public boolean validate(String username, String password) throws SQLException {
        return false;
    }
}
