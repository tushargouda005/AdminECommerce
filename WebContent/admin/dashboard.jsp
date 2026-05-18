<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("currentPage", "dashboard");
    List<Map<String, String>> recentOrders   = (List<Map<String, String>>) request.getAttribute("recentOrders");
    List<Map<String, String>> recentProducts = (List<Map<String, String>>) request.getAttribute("recentProducts");
    List<Map<String, String>> activityLog    = (List<Map<String, String>>) request.getAttribute("activityLog");
%>
<!DOCTYPE html>
<html>
<head>
    <title style="margin: 20px;font-weight: 100;">Dashboard</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
      <link rel="stylesheet"
          type="text/css"
          href="${pageContext.request.contextPath}/admin/shared-style.css">
    
</head>
<body>
<div class="layout">
    <%@ include file="sidebar.jsp" %>
    <div class="main">
        <div class="topbar">
            <span class="page-title">Dashboard</span>
            <span class="topbar-user">Logged in as <strong><%= session.getAttribute("username") %></strong></span>
        </div>
        <div class="content">

            <!-- Stats -->
            <div class="stats">
                <div class="stat-card blue">
                    <div class="stat-label">Total Products</div>
                    <div class="stat-value"><%= request.getAttribute("totalProducts") %></div>
                </div>
                <div class="stat-card green">
                    <div class="stat-label">Total Orders</div>
                    <div class="stat-value"><%= request.getAttribute("totalOrders") %></div>
                </div>
                <div class="stat-card orange">
                    <div class="stat-label">Pending Orders</div>
                    <div class="stat-value"><%= request.getAttribute("pendingOrders") %></div>
                </div>
                <div class="stat-card purple">
                    <div class="stat-label">Total Users</div>
                    <div class="stat-value"><%= request.getAttribute("totalUsers") %></div>
                </div>
                <div class="stat-card red">
                    <div class="stat-label">Low Stock Items</div>
                    <div class="stat-value"><%= request.getAttribute("lowStock") %></div>
                </div>
                <div class="stat-card teal">
                    <div class="stat-label">Revenue (Delivered)</div>
                    <div class="stat-value">Rs.<%= request.getAttribute("revenue") %></div>
                </div>
            </div>

            <!-- Charts -->
            <div class="row">
                <div class="card" style="flex:1;min-width:280px;">
                    <div class="card-title">Orders by Status</div>
                    <canvas id="ordersChart" height="200"></canvas>
                </div>
                <div class="card" style="flex:2;min-width:300px;">
                    <div class="card-title">Product Stock Levels</div>
                    <canvas id="stockChart" height="200"></canvas>
                </div>
            </div>

            <!-- Recent Tables -->
            <div class="row">
                <div class="card" style="flex:1;min-width:300px;">
                    <div class="card-title">Recent Orders</div>
                    <table class="tbl">
                        <tr><th>#</th><th>Customer</th><th>Amount</th><th>Status</th></tr>
                        <% if (recentOrders != null) { for (Map<String,String> o : recentOrders) { %>
                        <tr>
                            <td><%= o.get("id") %></td>
                            <td><%= o.get("customer_name") %></td>
                            <td>Rs.<%= o.get("total_amount") %></td>
                            <td><span class="badge <%= o.get("status") %>"><%= o.get("status") %></span></td>
                        </tr>
                        <% }} %>
                    </table>
                </div>
                <div class="card" style="flex:1;min-width:300px;">
                    <div class="card-title">Recent Products</div>
                    <table class="tbl">
                        <tr><th> </th><th>Name</th><th>Price</th><th>Stock</th></tr>
                        <% if (recentProducts != null) { for (Map<String,String> p : recentProducts) {
                               int stk = Integer.parseInt(p.get("stock")); %>
                        <tr>
                            <td><%= p.get("id") %></td>
                            <td><%= p.get("name") %></td>
                            <td>Rs.<%= p.get("price") %></td>
                            <td class="<%= stk < 5 ? "low" : "" %>"><%= stk %><%= stk < 5 ? " [Low]" : "" %></td>
                        </tr>
                        <% }} %>
                    </table>
                </div>
            </div>

            <!-- Activity Log -->
            <div class="card">
                <div class="card-title">Activity Log</div>
                <% if (activityLog != null && !activityLog.isEmpty()) {
                       for (Map<String,String> a : activityLog) { %>
                <div class="activity-item">
                    <strong><%= a.get("username") %></strong> — <%= a.get("action") %>
                    <span class="activity-time"><%= a.get("created_at") %></span>
                </div>
                <% } } else { %>
                <p class="empty">No activity yet.</p>
                <% } %>
            </div>

        </div>
    </div>
</div>
<script>
fetch('${pageContext.request.contextPath}/api/chart-data')
.then(r => r.json())
.then(data => {
    new Chart(document.getElementById('ordersChart'), {
        type: 'doughnut',
        data: {
            labels: data.statusLabels,
            datasets: [{ data: data.statusCounts,
                backgroundColor: ['#ffa726','#66bb6a','#42a5f5','#ab47bc','#ef5350'] }]
        },
        options: { plugins: { legend: { position: 'bottom' } } }
    });
    new Chart(document.getElementById('stockChart'), {
        type: 'bar',
        data: {
            labels: data.productNames,
            datasets: [{ label: 'Stock', data: data.productStocks, backgroundColor: '#42a5f5' }]
        },
        options: { plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true } } }
    });
}).catch(() => {});
</script>
</body>
</html>