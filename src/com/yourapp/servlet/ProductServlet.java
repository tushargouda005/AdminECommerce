package com.yourapp.servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.SQLException;
import java.util.List;
import com.yourapp.dao.*;
import com.yourapp.model.Product;

public class ProductServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String action   = req.getParameter("action");
        String keyword  = req.getParameter("keyword")  != null ? req.getParameter("keyword")  : "";
        String category = req.getParameter("category") != null ? req.getParameter("category") : "";

        try {
            if ("edit".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                Product p = new ProductDAO().getProductById(id);
                req.setAttribute("editProduct", p);
            }

            if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                new ProductDAO().deleteProduct(id);
                String user = (String) req.getSession().getAttribute("username");
                new ActivityLogDAO().log(user, "Deleted product ID " + id);
                res.sendRedirect(req.getContextPath() + "/products");
                return;
            }

            List<Product> products = new ProductDAO().searchProducts(keyword, category);
            req.setAttribute("products", products);
            req.setAttribute("keyword",  keyword);
            req.setAttribute("category", category);
            req.getRequestDispatcher("/admin/products.jsp").forward(req, res);

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String action = req.getParameter("action");
        String user   = (String) req.getSession().getAttribute("username");

        try {
            Product p = new Product();
            p.setName(req.getParameter("name"));
            p.setDescription(req.getParameter("description"));
            p.setPrice(Double.parseDouble(req.getParameter("price")));
            p.setStock(Integer.parseInt(req.getParameter("stock")));
            p.setCategory(req.getParameter("category"));
            p.setImageUrl(req.getParameter("image_url"));

            if ("update".equals(action)) {
                p.setId(Integer.parseInt(req.getParameter("id")));
                new ProductDAO().updateProduct(p);
                new ActivityLogDAO().log(user, "Updated product: " + p.getName());
            } else {
                new ProductDAO().addProduct(p);
                new ActivityLogDAO().log(user, "Added product: " + p.getName());
            }

            res.sendRedirect(req.getContextPath() + "/products");

        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}