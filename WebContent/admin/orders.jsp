<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*, com.yourapp.model.Order, com.yourapp.model.OrderItem, com.yourapp.model.Product" %>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("currentPage", "orders");
    List<Order> orders     = (List<Order>) request.getAttribute("orders");
    List<Product> products = (List<Product>) request.getAttribute("products");
    String statusFilter    = request.getAttribute("statusFilter") != null ? (String) request.getAttribute("statusFilter") : "";
    String orderError      = (String) session.getAttribute("orderError");
    if (orderError != null) session.removeAttribute("orderError");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Orders</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Arial, sans-serif; background: #f0f2f5; color: #222; }
        .layout { display: flex; min-height: 100vh; }

        .sidebar { width: 220px; min-height: 100vh; background: #1a1a2e; display: flex; flex-direction: column; flex-shrink: 0; position: fixed; top: 0; left: 0; height: 100vh; }
        .sidebar-brand { padding: 22px 24px; font-size: 18px; font-weight: bold; color: #4fc3f7; border-bottom: 1px solid #2a2a4e; }
        .sidebar nav { flex: 1; padding: 16px 0; }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 24px; color: #aaa; text-decoration: none; font-size: 14px; }
        .nav-item:hover { background: #2a2a4e; color: white; }
        .nav-item.active { background: #4fc3f7; color: #1a1a2e; font-weight: bold; }
        .nav-item .icon { width: 28px; height: 28px; border-radius: 6px; background: rgba(255,255,255,0.1); display: flex; align-items: center; justify-content: center; font-size: 12px; font-weight: bold; }
        .nav-item.active .icon { background: rgba(0,0,0,0.15); }
        .logout-btn { display: block; padding: 14px 24px; color: #ff6b6b; text-decoration: none; font-size: 13px; border-top: 1px solid #2a2a4e; }
        .logout-btn:hover { background: #2a2a4e; }

        .main { margin-left: 220px; flex: 1; display: flex; flex-direction: column; }
        .topbar { background: white; padding: 14px 28px; display: flex; justify-content: space-between; align-items: center; box-shadow: 0 1px 4px rgba(0,0,0,0.08); position: sticky; top: 0; z-index: 10; }
        .page-title { font-size: 16px; font-weight: bold; color: #333; }
        .topbar-user { font-size: 13px; color: #666; }
        .content { padding: 24px 28px; }

        .error-box { background: #ffebee; border-left: 4px solid #ef5350; padding: 12px 16px; border-radius: 6px; margin-bottom: 18px; color: #b71c1c; font-size: 13px; }

        .form-box { background: white; padding: 20px; border-radius: 10px; margin-bottom: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.07); }
        .form-box h3 { margin-bottom: 16px; font-size: 15px; color: #333; font-weight: 600; border-bottom: 1px solid #f0f0f0; padding-bottom: 12px; }

        input[type="text"] { padding: 9px 14px; border: 1px solid #ddd; border-radius: 6px; font-size: 13px; }
        input[type="text"]:focus { outline: none; border-color: #4fc3f7; }

        /* Product grid */
        .product-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 12px; margin: 16px 0; }

        .product-card {
            border: 2px solid #e8e8e8; border-radius: 10px;
            padding: 14px; background: white; transition: all 0.2s;
        }
        .product-card:hover { border-color: #90caf9; box-shadow: 0 2px 8px rgba(0,0,0,0.08); }
        .product-card.selected { border-color: #4caf50; background: #f1fff3; }
        .product-card.out-of-stock { opacity: 0.45; pointer-events: none; background: #fafafa; }

        .pcat  { font-size: 10px; color: #aaa; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 4px; }
        .pname { font-size: 14px; font-weight: bold; color: #222; margin-bottom: 4px; }
        .pprice { font-size: 13px; color: #2e7d32; font-weight: bold; margin-bottom: 6px; }
        .pstock { font-size: 12px; color: #888; margin-bottom: 10px; }
        .pstock.low { color: #ef5350; font-weight: bold; }

        .qty-control { display: flex; align-items: center; gap: 10px; margin-bottom: 10px; }
        .qty-btn {
            width: 30px; height: 30px; border-radius: 6px;
            background: #1a1a2e; color: white; font-size: 18px; font-weight: bold;
            border: none; cursor: pointer; display: flex; align-items: center; justify-content: center; line-height: 1;
        }
        .qty-btn:hover:not(:disabled) { background: #4fc3f7; color: #1a1a2e; }
        .qty-btn:disabled { background: #e0e0e0; color: #aaa; cursor: not-allowed; }
        .qty-display { font-size: 16px; font-weight: bold; min-width: 28px; text-align: center; color: #222; }

        .add-btn {
            width: 100%; padding: 7px; border-radius: 6px; font-size: 12px; font-weight: bold;
            background: #e3f2fd; color: #1565c0; border: 1px solid #90caf9; cursor: pointer;
        }
        .add-btn:hover { background: #bbdefb; }
        .add-btn.added { background: #e8f5e9; color: #2e7d32; border-color: #a5d6a7; }

        /* Summary */
        .summary-box { background: #f9f9f9; border: 1px solid #e8e8e8; border-radius: 10px; padding: 16px; margin: 16px 0; }
        .summary-box h4 { font-size: 12px; color: #888; text-transform: uppercase; margin-bottom: 12px; letter-spacing: 0.5px; }
        .summary-item { display: flex; justify-content: space-between; align-items: center; padding: 8px 0; border-bottom: 1px solid #eee; font-size: 13px; }
        .summary-item:last-child { border-bottom: none; }
        .summary-total { display: flex; justify-content: space-between; padding-top: 12px; font-weight: bold; font-size: 15px; border-top: 2px solid #e0e0e0; margin-top: 8px; }
        .remove-btn { background: none; border: none; color: #ef5350; font-size: 14px; cursor: pointer; padding: 2px 6px; border-radius: 4px; }
        .remove-btn:hover { background: #ffebee; }
        .empty-msg { color: #bbb; font-size: 13px; text-align: center; padding: 20px 0; }

        .submit-btn { background: #4caf50; color: white; padding: 11px 28px; font-size: 14px; border: none; border-radius: 8px; cursor: pointer; font-weight: bold; }
        .submit-btn:hover { background: #43a047; }

        /* Filter */
        .filter-box { background: white; padding: 14px 20px; border-radius: 10px; margin-bottom: 18px; display: flex; gap: 10px; flex-wrap: wrap; align-items: center; box-shadow: 0 2px 8px rgba(0,0,0,0.07); }
        select { padding: 8px 12px; border: 1px solid #ddd; border-radius: 6px; font-size: 13px; background: white; cursor: pointer; }

        /* Order cards */
        .order-card { background: white; border-radius: 10px; margin-bottom: 16px; box-shadow: 0 2px 8px rgba(0,0,0,0.07); overflow: hidden; }
        .order-header { padding: 14px 18px; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #f0f0f0; flex-wrap: wrap; gap: 10px; background: #fafafa; }
        .order-header .info { font-size: 14px; }
        .order-body { padding: 14px 18px; }
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        th { background: #f5f5f5; padding: 9px 10px; text-align: left; color: #555; font-weight: 600; }
        td { padding: 9px 10px; border-bottom: 1px solid #f0f0f0; }
        tr:last-child td { border-bottom: none; }
        .total-row td { font-weight: bold; background: #f9f9f9; }

        .badge { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: bold; text-transform: uppercase; }
        .badge.pending    { background: #fff3e0; color: #e65100; }
        .badge.delivered  { background: #e8f5e9; color: #2e7d32; }
        .badge.processing { background: #e3f2fd; color: #1565c0; }
        .badge.shipped    { background: #f3e5f5; color: #6a1b9a; }
        .badge.cancelled  { background: #ffebee; color: #b71c1c; }
        .locked { font-size: 12px; color: #999; font-style: italic; }
    </style>
</head>
<body>
<div class="layout">

    <div class="sidebar">
        <div class="sidebar-brand">E Commerce Admin</div>
        <nav>
            <a href="${pageContext.request.contextPath}/dashboard" class="nav-item"><span class="icon">D</span> Dashboard</a>
            <a href="${pageContext.request.contextPath}/products" class="nav-item"><span class="icon">P</span> Products</a>
            <a href="${pageContext.request.contextPath}/orders"   class="nav-item active"><span class="icon">O</span> Orders</a>
            <a href="${pageContext.request.contextPath}/users"    class="nav-item"><span class="icon">U</span> Users</a>
        </nav>
        <a href="${pageContext.request.contextPath}/login" class="logout-btn">Logout</a>
    </div>

    <div class="main">
        <div class="topbar">
            <span class="page-title">Orders</span>
            <span class="topbar-user">Logged in as <strong><%= session.getAttribute("username") %></strong></span>
        </div>
        <div class="content">

            <% if (orderError != null) { %>
            <div class="error-box"><strong>Error:</strong> <%= orderError %></div>
            <% } %>

            <!-- Create New Order -->
            <div class="form-box">
                <h3>Create New Order</h3>

                <div>
                    <label style="font-size:12px;color:#666;display:block;margin-bottom:6px;">Customer Name</label>
                    <input type="text" id="customerName" placeholder="Enter customer name" style="min-width:280px;"/>
                </div>

                <div style="margin-top:16px;margin-bottom:8px;font-size:12px;color:#888;text-transform:uppercase;letter-spacing:0.5px;">Select Products</div>

                <!-- Product grid -->
                <div class="product-grid">
                    <% if (products != null) { for (Product p : products) {
                        boolean oos = p.getStock() == 0; %>
                    <div class="product-card <%= oos ? "out-of-stock" : "" %>"
                         id="pcard-<%= p.getId() %>"
                         data-id="<%= p.getId() %>"
                        data-name="<%= p.getName().replace("\"", "&quot;") %>"
                         data-price="<%= p.getPrice() %>"
                         data-stock="<%= p.getStock() %>">
                        <div class="pcat"><%= p.getCategory() %></div>
                        <div class="pname"><%= p.getName() %></div>
                        <div class="pprice">Rs.<%= p.getPrice() %></div>
                        <div class="pstock <%= p.getStock() < 5 && !oos ? "low" : "" %>">
                            <%= oos ? "Out of Stock" : "Stock: " + p.getStock() + (p.getStock() < 5 ? " (Low)" : "") %>
                        </div>
                        <div class="qty-control">
                            <button type="button" class="qty-btn"id="minus-<%= p.getId() %>"
    onclick="changeQty('<%= p.getId() %>', -1)"
    disabled>-</button>
                            <span class="qty-display" id="qty-<%= p.getId() %>">0</span>
                            <button type="button" class="qty-btn" id="plus-<%= p.getId() %>"
                                    onclick="changeQty('<%= p.getId() %>', 1)">+</button>
                        </div>
                        <button type="button" class="add-btn" id="addbtn-<%= p.getId() %>"
                                onclick="addToOrder('<%= p.getId() %>')">Add to Order</button>
                    </div>
                    <% } } %>
                </div>

                <!-- Order summary -->
                <div class="summary-box">
                    <h4>Order Summary</h4>
                    <div id="summaryItems">
                        <div class="empty-msg">No items added yet.</div>
                    </div>
                    <div class="summary-total" id="summaryTotal" style="display:none;">
                        <span>Total</span>
                        <span id="totalAmount">Rs.0.00</span>
                    </div>
                </div>

                <button type="button" class="submit-btn" onclick="submitOrder()">Create Order</button>

                <!-- Hidden form -->
                <form id="orderForm" action="${pageContext.request.contextPath}/orders" method="post" style="display:none;">
                    <input type="hidden" name="action" value="createOrder"/>
                    <input type="hidden" name="customer_name" id="formCustomer"/>
                    <div id="formItems"></div>
                </form>
            </div>

            <!-- Filter -->
            <div class="filter-box">
                <form action="${pageContext.request.contextPath}/orders" method="get" style="display:flex;gap:10px;align-items:center;flex-wrap:wrap;">
                    <label style="font-size:13px;color:#555;">Filter by Status:</label>
                    <select name="status" onchange="this.form.submit()">
                        <option value="">All Orders</option>
                        <% String[] filterStatuses = {"pending","processing","shipped","delivered","cancelled"};
                           for (String fs : filterStatuses) { %>
                        <option value="<%= fs %>" <%= fs.equals(statusFilter) ? "selected" : "" %>><%= fs %></option>
                        <% } %>
                    </select>
                    <a href="${pageContext.request.contextPath}/orders" style="font-size:13px;color:#666;">Clear</a>
                </form>
            </div>

            <!-- Orders List -->
            <% if (orders != null) { for (Order o : orders) { %>
            <div class="order-card">
                <div class="order-header">
                    <div class="info">
                        <strong>Order #<%= o.getId() %></strong> &nbsp;|&nbsp;
                        <%= o.getCustomerName() %> &nbsp;|&nbsp;
                        <strong>Rs.<%= o.getTotalAmount() %></strong>
                        &nbsp;&nbsp;<span class="badge <%= o.getStatus() %>"><%= o.getStatus() %></span>
                    </div>
                    <div>
                        <% if (o.isEditable()) { %>
                        <form action="${pageContext.request.contextPath}/orders" method="post"
                              style="display:inline-flex;gap:8px;align-items:center;">
                            <input type="hidden" name="action" value="updateStatus"/>
                            <input type="hidden" name="id"     value="<%= o.getId() %>"/>
                            <select name="status">
                                <% String[] os3 = {"pending","processing","shipped","delivered","cancelled"};
                                   for (String s : os3) { %>
                                <option value="<%= s %>" <%= s.equals(o.getStatus()) ? "selected" : "" %>><%= s %></option>
                                <% } %>
                            </select>
                            <button type="submit" style="background:#1a1a2e;color:white;padding:7px 14px;border:none;border-radius:6px;cursor:pointer;font-size:13px;">Update</button>
                        </form>
                        <% } else { %>
                        <span class="locked">Locked — order is <%= o.getStatus() %></span>
                        <% } %>
                    </div>
                </div>
                <div class="order-body">
                    <table>
                        <tr><th>Product</th><th>Qty</th><th>Unit Price</th><th>Subtotal</th></tr>
                        <% if (o.getItems() != null) {
                               double runTotal = 0;
                               for (OrderItem item : o.getItems()) {
                                   double sub = item.getPrice() * item.getQuantity();
                                   runTotal += sub; %>
                        <tr>
                            <td><%= item.getProductName() %></td>
                            <td><%= item.getQuantity() %></td>
                            <td>Rs.<%= item.getPrice() %></td>
                            <td>Rs.<%= sub %></td>
                        </tr>
                        <% } %>
                        <tr class="total-row">
                            <td colspan="3" style="text-align:right;padding-right:10px;">Total</td>
                            <td>Rs.<%= runTotal %></td>
                        </tr>
                        <% } %>
                    </table>
                </div>
            </div>
            <% } } %>

        </div>
    </div>
</div>

<script>
    const orderItems = {};

    function changeQty(pid, delta) {
        const card     = document.getElementById('pcard-' + pid);
        const stock    = parseInt(card.getAttribute('data-stock'));
        const qtyEl    = document.getElementById('qty-' + pid);
        const minusBtn = document.getElementById('minus-' + pid);
        const plusBtn  = document.getElementById('plus-' + pid);

        let current = parseInt(qtyEl.textContent);
        if (isNaN(current)) current = 0;

        current = current + delta;
        if (current < 0) current = 0;
        if (current > stock) current = stock;

        qtyEl.textContent = current;
        minusBtn.disabled = (current === 0);
        plusBtn.disabled  = (current >= stock);

        // If already in order, update live
        if (orderItems[pid]) {
            if (current === 0) {
                removeFromOrder(pid);
            } else {
                orderItems[pid].qty = current;
                renderSummary();
            }
        }
    }

    function addToOrder(pid) {
        const card  = document.getElementById('pcard-' + pid);
        const qtyEl = document.getElementById('qty-' + pid);
        const qty   = parseInt(qtyEl.textContent);

        if (isNaN(qty) || qty === 0) {
            alert('Press + to select quantity first.');
            return;
        }

        const name  = card.getAttribute('data-name');
        const price = parseFloat(card.getAttribute('data-price'));
        const stock = parseInt(card.getAttribute('data-stock'));

        orderItems[pid] = { name: name, price: price, qty: qty, stock: stock };

        card.classList.add('selected');
        const btn = document.getElementById('addbtn-' + pid);
        btn.textContent = 'Added';
        btn.classList.add('added');

        renderSummary();
    }

    function removeFromOrder(pid) {
        delete orderItems[pid];

        const card  = document.getElementById('pcard-' + pid);
        const btn   = document.getElementById('addbtn-' + pid);
        const qtyEl = document.getElementById('qty-' + pid);
        const stock = parseInt(card.getAttribute('data-stock'));

        card.classList.remove('selected');
        btn.textContent = 'Add to Order';
        btn.classList.remove('added');
        qtyEl.textContent = '0';
        document.getElementById('minus-' + pid).disabled = true;
        document.getElementById('plus-' + pid).disabled  = (stock === 0);

        renderSummary();
    }

    function renderSummary() {
        const container = document.getElementById('summaryItems');
        const totalDiv  = document.getElementById('summaryTotal');
        const totalEl   = document.getElementById('totalAmount');
        const keys      = Object.keys(orderItems);

        if (keys.length === 0) {
            container.innerHTML = '<div class="empty-msg">No items added yet.</div>';
            totalDiv.style.display = 'none';
            return;
        }

        let html = '', total = 0;
        keys.forEach(function(pid) {
            const item = orderItems[pid];
            const sub  = item.price * item.qty;
            total += sub;
            html += '<div class="summary-item">'
                  + '<span><strong>' + (item.name || 'Product') + '</strong> x ' + item.qty + '</span>'
                  + '<span style="display:flex;align-items:center;gap:8px;">'
                  + 'Rs.' + sub.toFixed(2)
                  + '<button class="remove-btn" onclick="removeFromOrder(' + pid + ')" title="Remove">x</button>'
                  + '</span>'
                  + '</div>';
        });

        container.innerHTML = html;
        totalDiv.style.display = 'flex';
        totalEl.textContent = 'Rs.' + total.toFixed(2);
    }

    function submitOrder() {
        const customerName = document.getElementById('customerName').value.trim();
        if (!customerName) {
            alert('Please enter a customer name.');
            return;
        }

        const keys = Object.keys(orderItems);
        if (keys.length === 0) {
            alert('Please add at least one product.');
            return;
        }

        document.getElementById('formCustomer').value = customerName;

        let formHTML = '';
        keys.forEach(function(pid) {
            formHTML += '<input type="hidden" name="product_id" value="' + pid + '"/>';
            formHTML += '<input type="hidden" name="quantity" value="' + orderItems[pid].qty + '"/>';
        });
        document.getElementById('formItems').innerHTML = formHTML;
        document.getElementById('orderForm').submit();
    }
</script>
</body>
</html>
