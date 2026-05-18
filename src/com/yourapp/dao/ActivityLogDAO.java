package com.yourapp.dao;

import java.sql.*;

public class ActivityLogDAO {

    public void log(String username, String action) {
        String sql = "INSERT INTO activity_log (username, action) VALUES (?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, action);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}