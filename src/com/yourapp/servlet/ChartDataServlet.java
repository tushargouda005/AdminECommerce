package com.yourapp.servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import com.yourapp.dao.DBConnection;

public class ChartDataServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        res.setContentType("application/json");
        PrintWriter out = res.getWriter();

        try (Connection con = DBConnection.getConnection()) {

            // Orders by status
            StringBuilder statusLabels = new StringBuilder();
            StringBuilder statusCounts = new StringBuilder();
            ResultSet rs1 = con.prepareStatement(
                "SELECT status, COUNT(*) as cnt FROM orders GROUP BY status"
            ).executeQuery();
            while (rs1.next()) {
                statusLabels.append("\"").append(rs1.getString("status")).append("\",");
                statusCounts.append(rs1.getInt("cnt")).append(",");
            }

            // Product stock
            StringBuilder productNames  = new StringBuilder();
            StringBuilder productStocks = new StringBuilder();
            ResultSet rs2 = con.prepareStatement(
                "SELECT name, stock FROM products ORDER BY stock ASC LIMIT 6"
            ).executeQuery();
            while (rs2.next()) {
                productNames.append("\"").append(rs2.getString("name")).append("\",");
                productStocks.append(rs2.getInt("stock")).append(",");
            }

            String sl = statusLabels.length()  > 0 ? statusLabels.substring(0,  statusLabels.length()  - 1) : "";
            String sc = statusCounts.length()  > 0 ? statusCounts.substring(0,  statusCounts.length()  - 1) : "";
            String pn = productNames.length()  > 0 ? productNames.substring(0,  productNames.length()  - 1) : "";
            String ps = productStocks.length() > 0 ? productStocks.substring(0, productStocks.length() - 1) : "";

            out.print("{\"statusLabels\":[" + sl + "],\"statusCounts\":[" + sc + "],\"productNames\":[" + pn + "],\"productStocks\":[" + ps + "]}");

        } catch (SQLException e) {
            out.print("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
}