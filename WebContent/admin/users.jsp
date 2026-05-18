<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*, com.yourapp.model.User" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("currentPage", "users");
    List<User> users = (List<User>) request.getAttribute("users");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Users</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/admin/shared-style.css">
</head>
<body>
<div class="layout">
    <%@ include file="sidebar.jsp" %>
    <div class="main">
        <div class="topbar">
            <span class="page-title">Users</span>
            <span class="topbar-user">Logged in as <strong><%= session.getAttribute("username") %></strong></span>
        </div>
        <div class="content">
            <div class="card">
                <div class="card-title">All Users</div>
                <table class="tbl">
                    <tr><th>ID</th><th>Username</th><th>Role</th></tr>
                    <% if (users != null) { for (User u : users) { %>
                    <tr>
                        <td><%= u.getId() %></td>
                        <td><%= u.getUsername() %></td>
                        <td><span class="badge <%= u.getRole() %>"><%= u.getRole() %></span></td>
                    </tr>
                    <% }} %>
                </table>
            </div>
        </div>
    </div>
</div>
</body>
</html>