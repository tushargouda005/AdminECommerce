package com.yourapp.servlet;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.SQLException;
import java.util.List;
import com.yourapp.dao.UserDAO;
import com.yourapp.model.User;

public class UserServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        try {
            List<User> users = new UserDAO().getAllUsers();
            req.setAttribute("users", users);
            req.getRequestDispatcher("/admin/users.jsp").forward(req, res);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}