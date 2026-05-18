<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%
    String currentPage = request.getAttribute("currentPage") != null
        ? (String) request.getAttribute("currentPage") : "";
%>
<div class="sidebar">
    <div class="sidebar-brand">E Comerce Admin</div>
    <nav>
        <a href="${pageContext.request.contextPath}/dashboard"
           class="nav-item <%= "dashboard".equals(currentPage) ? "active" : "" %>">
            <span class="icon">D</span> Dashboard
        </a>
        <a href="${pageContext.request.contextPath}/products"
           class="nav-item <%= "products".equals(currentPage) ? "active" : "" %>">
            <span class="icon">P</span> Products
        </a>
        <a href="${pageContext.request.contextPath}/orders"
           class="nav-item <%= "orders".equals(currentPage) ? "active" : "" %>">
            <span class="icon">O</span> Orders
        </a>
        <a href="${pageContext.request.contextPath}/users"
           class="nav-item <%= "users".equals(currentPage) ? "active" : "" %>">
            <span class="icon">U</span> Users
        </a>
    </nav>
    <a href="${pageContext.request.contextPath}/login" class="logout-btn">Logout</a>
</div>