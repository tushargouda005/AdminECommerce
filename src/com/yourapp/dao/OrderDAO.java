package com.yourapp.dao;

import com.yourapp.model.Order;
import com.yourapp.model.OrderItem;
import java.sql.*;
import java.util.*;

public class OrderDAO {

    public List<Order> getAllOrders() throws SQLException {
        return getFilteredOrders("");
    }

    public List<Order> getFilteredOrders(String status) throws SQLException {
        List<Order> list = new ArrayList<>();
        String sql = status.isEmpty()
            ? "SELECT * FROM orders ORDER BY created_at DESC"
            : "SELECT * FROM orders WHERE status=? ORDER BY created_at DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (!status.isEmpty()) ps.setString(1, status);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Order o = new Order();
                o.setId(rs.getInt("id"));
                o.setCustomerName(rs.getString("customer_name"));
                o.setTotalAmount(rs.getDouble("total_amount"));
                o.setStatus(rs.getString("status"));
                o.setItems(getItemsByOrderId(con, rs.getInt("id")));
                list.add(o);
            }
        }
        return list;
    }

    public List<OrderItem> getItemsByOrderId(Connection con, int orderId) throws SQLException {
        List<OrderItem> items = new ArrayList<>();
        String sql = "SELECT oi.*, p.name as product_name FROM order_items oi " +
                     "JOIN products p ON oi.product_id = p.id WHERE oi.order_id=?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, orderId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            OrderItem item = new OrderItem();
            item.setId(rs.getInt("id"));
            item.setOrderId(rs.getInt("order_id"));
            item.setProductId(rs.getInt("product_id"));
            item.setProductName(rs.getString("product_name"));
            item.setQuantity(rs.getInt("quantity"));
            item.setPrice(rs.getDouble("price"));
            items.add(item);
        }
        return items;
    }

    public String updateStatus(int id, String newStatus) throws SQLException {
        // Check current status first
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement check = con.prepareStatement("SELECT status FROM orders WHERE id=?");
            check.setInt(1, id);
            ResultSet rs = check.executeQuery();
            if (rs.next()) {
                String current = rs.getString("status");
                if ("delivered".equals(current) || "cancelled".equals(current)) {
                    return "Order is already " + current + " and cannot be edited.";
                }
            }

            // If marking delivered, reduce stock
            if ("delivered".equals(newStatus)) {
                List<OrderItem> items = getItemsByOrderId(con, id);
                for (OrderItem item : items) {
                    // Check stock
                    PreparedStatement stockCheck = con.prepareStatement(
                        "SELECT stock FROM products WHERE id=?"
                    );
                    stockCheck.setInt(1, item.getProductId());
                    ResultSet sr = stockCheck.executeQuery();
                    if (sr.next()) {
                        int stock = sr.getInt("stock");
                        if (stock < item.getQuantity()) {
                            return "Insufficient stock for product: " + item.getProductName() +
                                   " (Available: " + stock + ", Required: " + item.getQuantity() + ")";
                        }
                    }
                }
                // Deduct stock
                for (OrderItem item : items) {
                    PreparedStatement deduct = con.prepareStatement(
                        "UPDATE products SET stock = stock - ? WHERE id=?"
                    );
                    deduct.setInt(1, item.getQuantity());
                    deduct.setInt(2, item.getProductId());
                    deduct.executeUpdate();
                }
            }

            PreparedStatement ps = con.prepareStatement("UPDATE orders SET status=? WHERE id=?");
            ps.setString(1, newStatus);
            ps.setInt(2, id);
            ps.executeUpdate();
            return "success";
        }
    }

    public String createOrder(String customerName, int[] productIds,
                               int[] quantities, Connection con) throws SQLException {
        // Validate stock for all items first
        double total = 0;
        for (int i = 0; i < productIds.length; i++) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT name, price, stock FROM products WHERE id=?"
            );
            ps.setInt(1, productIds[i]);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int stock = rs.getInt("stock");
                if (quantities[i] > stock) {
                    return "Insufficient stock for: " + rs.getString("name") +
                           " (Available: " + stock + ")";
                }
                total += rs.getDouble("price") * quantities[i];
            }
        }

        // Create order
        PreparedStatement insertOrder = con.prepareStatement(
            "INSERT INTO orders (customer_name, total_amount, status) VALUES (?,?,'pending')",
            Statement.RETURN_GENERATED_KEYS
        );
        insertOrder.setString(1, customerName);
        insertOrder.setDouble(2, total);
        insertOrder.executeUpdate();
        ResultSet keys = insertOrder.getGeneratedKeys();
        keys.next();
        int orderId = keys.getInt(1);

        // Insert order items
        for (int i = 0; i < productIds.length; i++) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT price FROM products WHERE id=?"
            );
            ps.setInt(1, productIds[i]);
            ResultSet rs = ps.executeQuery();
            rs.next();
            double price = rs.getDouble("price");

            PreparedStatement insertItem = con.prepareStatement(
                "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?,?,?,?)"
            );
            insertItem.setInt(1, orderId);
            insertItem.setInt(2, productIds[i]);
            insertItem.setInt(3, quantities[i]);
            insertItem.setDouble(4, price);
            insertItem.executeUpdate();
        }
        return "success";
    }
}