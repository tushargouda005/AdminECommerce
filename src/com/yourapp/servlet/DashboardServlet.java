package com.yourapp.servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import com.yourapp.dao.DBConnection;

public class DashboardServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        if (req.getSession().getAttribute("username") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            ResultSet rs1 = con.prepareStatement("SELECT COUNT(*) FROM products").executeQuery();
            rs1.next(); req.setAttribute("totalProducts", rs1.getInt(1));

            ResultSet rs2 = con.prepareStatement("SELECT COUNT(*) FROM orders").executeQuery();
            rs2.next(); req.setAttribute("totalOrders", rs2.getInt(1));

            ResultSet rs3 = con.prepareStatement("SELECT COUNT(*) FROM users").executeQuery();
            rs3.next(); req.setAttribute("totalUsers", rs3.getInt(1));

            ResultSet rs4 = con.prepareStatement("SELECT COUNT(*) FROM orders WHERE status='pending'").executeQuery();
            rs4.next(); req.setAttribute("pendingOrders", rs4.getInt(1));

            ResultSet rs5 = con.prepareStatement("SELECT COALESCE(SUM(total_amount),0) FROM orders WHERE status='delivered'").executeQuery();
            rs5.next(); req.setAttribute("revenue", rs5.getDouble(1));

            ResultSet rs6 = con.prepareStatement("SELECT COUNT(*) FROM products WHERE stock < 5").executeQuery();
            rs6.next(); req.setAttribute("lowStock", rs6.getInt(1));

            // Recent orders
            List<Map<String, String>> recentOrders = new ArrayList<>();
            ResultSet rs7 = con.prepareStatement(
                "SELECT id, customer_name, total_amount, status FROM orders ORDER BY created_at DESC LIMIT 5"
            ).executeQuery();
            while (rs7.next()) {
                Map<String, String> o = new LinkedHashMap<>();
                o.put("id",            String.valueOf(rs7.getInt("id")));
                o.put("customer_name", rs7.getString("customer_name"));
                o.put("total_amount",  String.valueOf(rs7.getDouble("total_amount")));
                o.put("status",        rs7.getString("status"));
                recentOrders.add(o);
            }
            req.setAttribute("recentOrders", recentOrders);

            // Recent products
            List<Map<String, String>> recentProducts = new ArrayList<>();
            ResultSet rs8 = con.prepareStatement(
                "SELECT id, name, price, stock, category FROM products ORDER BY created_at DESC LIMIT 5"
            ).executeQuery();
            while (rs8.next()) {
                Map<String, String> p = new LinkedHashMap<>();
                p.put("id",       String.valueOf(rs8.getInt("id")));
                p.put("name",     rs8.getString("name"));
                p.put("price",    String.valueOf(rs8.getDouble("price")));
                p.put("stock",    String.valueOf(rs8.getInt("stock")));
                p.put("category", rs8.getString("category"));
                recentProducts.add(p);
            }
            req.setAttribute("recentProducts", recentProducts);

            // Activity log
            List<Map<String, String>> activityLog = new ArrayList<>();
            ResultSet rs9 = con.prepareStatement(
                "SELECT username, action, created_at FROM activity_log ORDER BY created_at DESC LIMIT 8"
            ).executeQuery();
            while (rs9.next()) {
                Map<String, String> a = new LinkedHashMap<>();
                a.put("username",   rs9.getString("username"));
                a.put("action",     rs9.getString("action"));
                a.put("created_at", rs9.getString("created_at"));
                activityLog.add(a);
            }
            req.setAttribute("activityLog", activityLog);

        } catch (SQLException e) {
            throw new ServletException(e);
        }

        req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, res);
    }
}