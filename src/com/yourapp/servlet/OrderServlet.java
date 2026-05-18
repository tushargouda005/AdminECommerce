package com.yourapp.servlet;

import java.util.ArrayList; 
import java.util.List;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;

import com.yourapp.dao.*;
import com.yourapp.model.Order;
import com.yourapp.model.Product;

public class OrderServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String statusFilter = req.getParameter("status") != null ? req.getParameter("status") : "";

        try {
            List<Order> orders = new OrderDAO().getFilteredOrders(statusFilter);
            List<Product> products = new ProductDAO().getAllProducts();
            req.setAttribute("orders", orders);
            req.setAttribute("products", products);
            req.setAttribute("statusFilter", statusFilter);
            req.getRequestDispatcher("/admin/orders.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String user   = (String) req.getSession().getAttribute("username");

        try {
            if ("updateStatus".equals(action)) {
                int id       = Integer.parseInt(req.getParameter("id"));
                String status = req.getParameter("status");
                String result = new OrderDAO().updateStatus(id, status);
                if (!"success".equals(result)) {
                    req.getSession().setAttribute("orderError", result);
                } else {
                    new ActivityLogDAO().log(user, "Updated order #" + id + " to " + status);
                }

            } else if ("createOrder".equals(action)) {
    String customerName = req.getParameter("customer_name");
    String[] pidStrs    = req.getParameterValues("product_id");
    String[] qtyStrs    = req.getParameterValues("quantity");

    if (pidStrs != null && qtyStrs != null && customerName != null && !customerName.trim().isEmpty()) {
        // Filter out empty values
        List<Integer> pids = new ArrayList<>();
        List<Integer> qtys = new ArrayList<>();
        for (int i = 0; i < pidStrs.length; i++) {
            if (pidStrs[i] != null && !pidStrs[i].trim().isEmpty()
             && qtyStrs[i] != null && !qtyStrs[i].trim().isEmpty()) {
                pids.add(Integer.parseInt(pidStrs[i].trim()));
                qtys.add(Integer.parseInt(qtyStrs[i].trim()));
            }
        }
        if (!pids.isEmpty()) {
            int[] pidsArr = pids.stream().mapToInt(Integer::intValue).toArray();
            int[] qtysArr = qtys.stream().mapToInt(Integer::intValue).toArray();
            try (Connection con = DBConnection.getConnection()) {
                String result = new OrderDAO().createOrder(customerName.trim(), pidsArr, qtysArr, con);
                if (!"success".equals(result)) {
                    req.getSession().setAttribute("orderError", result);
                } else {
                    new ActivityLogDAO().log(user, "Created order for " + customerName);
                }
            }
        }
    }
}
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        res.sendRedirect(req.getContextPath() + "/orders");
    }
}