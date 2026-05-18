
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*, com.yourapp.model.Product" %>

<%
request.setAttribute("currentPage", "products");
    if (session.getAttribute("username") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<Product> products = (List<Product>) request.getAttribute("products");
    Product editProduct    = (Product) request.getAttribute("editProduct");
    String keyword         = request.getAttribute("keyword")  != null ? (String) request.getAttribute("keyword")  : "";
    String category        = request.getAttribute("category") != null ? (String) request.getAttribute("category") : "";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Products</title>
  <link rel="stylesheet"
          type="text/css"
          href="${pageContext.request.contextPath}/admin/shared-style.css">
</head>
<body>
<div class="layout">
    <%@ include file="sidebar.jsp" %>
    <div class="main">
        <div class="topbar">
            <span class="page-title">Products</span>
            <span class="topbar-user">Logged in as <strong><%= session.getAttribute("username") %></strong></span>
        </div>
        <div class="content">

<div class="content">
    <h2>Products</h2>

    <!-- Add / Edit Form -->
    <div class="form-box">
        <h3><%= editProduct != null ? "Edit Product" : "Add New Product" %></h3>
        <form action="${pageContext.request.contextPath}/products" method="post">
            <% if (editProduct != null) { %>
                <input type="hidden" name="action" value="update"/>
                <input type="hidden" name="id"     value="<%= editProduct.getId() %>"/>
            <% } %>
            <div class="form-row">
                <div class="form-group">
                    <label>Name</label>
                    <input type="text" name="name" value="<%= editProduct != null ? editProduct.getName() : "" %>" required/>
                </div>
                <div class="form-group">
                    <label>Category</label>
                    <select name="category">
                        <% String[] cats = {"Electronics","Accessories","Clothing","Food","Other"};
                           for (String cat : cats) {
                               boolean sel = editProduct != null && cat.equals(editProduct.getCategory()); %>
                        <option value="<%= cat %>" <%= sel ? "selected" : "" %>><%= cat %></option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label>Price</label>
                    <input type="number" name="price" step="0.01" value="<%= editProduct != null ? editProduct.getPrice() : "" %>" required/>
                </div>
                <div class="form-group">
                    <label>Stock</label>
                    <input type="number" name="stock" value="<%= editProduct != null ? editProduct.getStock() : "" %>" required/>
                </div>
                <div class="form-group">
                    <label>Image URL</label>
                    <input type="text" name="image_url" value="<%= editProduct != null ? editProduct.getImageUrl() : "" %>" placeholder="https://..."/>
                </div>
                <div class="form-group">
                    <label>Description</label>
                    <input type="text" name="description" value="<%= editProduct != null ? editProduct.getDescription() : "" %>"/>
                </div>
                <div class="form-group" style="justify-content:flex-end;">
                    <button type="submit" class="<%= editProduct != null ? "btn-update" : "btn-add" %>">
                        <%= editProduct != null ? "Update Product" : "Add Product" %>
                    </button>
                </div>
            </div>
        </form>
    </div>

    <!-- Search and Filter -->
    <div class="filter-box">
        <form action="${pageContext.request.contextPath}/products" method="get" style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
            <input type="text" name="keyword" placeholder="Search by name..." value="<%= keyword %>"/>
            <select name="category">
    <option value="">All Categories</option>
    <% String[] filterCats = {"Electronics","Accessories","Clothing","Food","Other"};
       for (String filterCat : filterCats) { %>
    <option value="<%= filterCat %>" <%= filterCat.equals(category) ? "selected" : "" %>><%= filterCat %></option>
    <% } %>
</select>
            <button type="submit" class="btn-search">Search</button>
            <a href="${pageContext.request.contextPath}/products" style="font-size:13px;color:#666;">Clear</a>
        </form>
    </div>

    <!-- Products Table -->
    <table>
        <tr><th>ID</th><th>Image</th><th>Name</th><th>Category</th><th>Price</th><th>Stock</th><th>Actions</th></tr>
        <% if (products != null) { for (Product p : products) { %>
        <tr>
            <td><%= p.getId() %></td>
            <td>
                <% if (p.getImageUrl() != null && !p.getImageUrl().isEmpty()) { %>
                    <img class="thumb" src="<%= p.getImageUrl() %>" alt="img"/>
                <% } else { %>
                    <div style="width:40px;height:40px;background:#eee;border-radius:4px;"></div>
                <% } %>
            </td>
            <td><%= p.getName() %></td>
            <td><%= p.getCategory() %></td>
            <td>Rs.<%= p.getPrice() %></td>
            <td class="<%= p.getStock() < 5 ? "low" : "" %>">
                <%= p.getStock() %><%= p.getStock() < 5 ? " [Low Stock]" : "" %>
            </td>
            <td>
                <a href="${pageContext.request.contextPath}/products?action=edit&id=<%= p.getId() %>">
                    <button class="btn-edit">Edit</button>
                </a>
                <a href="${pageContext.request.contextPath}/products?action=delete&id=<%= p.getId() %>"
                   onclick="return confirm('Delete <%= p.getName() %>?')">
                    <button class="btn-delete">Delete</button>
                </a>
            </td>
        </tr>
        <% }} %>
    </table>
</div>
    </div>
</div>
</body>
</html>