<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PageHouse BookStore</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%);
            color: #1b5e20;
            min-height: 100vh;
        }
        .container {
            max-width: 720px;
            margin: 2.5rem auto;
            padding: 0 1.2rem;
        }
        .nav-grid {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }
        .nav-link {
            display: block;
            background: white;
            color: #2e7d32;
            text-decoration: none;
            text-align: center;
            padding: 1.15rem 1.5rem;
            border-radius: 12px;
            font-size: 1.25rem;
            font-weight: 600;
            box-shadow: 0 3px 8px rgba(46,125,50,0.12);
            transition: all 0.2s ease;
            border: 2px solid transparent;
        }
        .nav-link:hover {
            background: #43a047;
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(46,125,50,0.2);
            border-color: #2e7d32;
        }
        .user-status {
            text-align: center;
            margin: 0.5rem 0 0.8rem;
            font-size: 1.15rem;
            color: #388e3c;
            font-weight: 500;
        }
        .admin-note {
            text-align: center;
            font-size: 0.9rem;
            color: #666;
            margin: 0.5rem 0 1rem;
            line-height: 1.4;
        }
        .shipment-box {
            margin-top: 2.5rem;
            background: #fff8e1;
            border-radius: 12px;
            padding: 1.4rem 1.2rem;
            text-align: center;
            box-shadow: 0 2px 6px rgba(0,0,0,0.06);
        }
        .shipment-box h3 {
            margin: 0 0 0.8rem;
            color: #e65100;
            font-size: 1.35rem;
        }
        .shipment-box a {
            color: #ef6c00;
            font-weight: 600;
            text-decoration: none;
            margin: 0 0.4rem;
        }
        .shipment-box a:hover {
            text-decoration: underline;
        }
        .note {
            margin-top: 0.8rem;
            font-size: 0.88rem;
            color: #666;
            line-height: 1.4;
        }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>

    <div class="container">
        <div class="nav-grid">
            <a class="nav-link" href="listprod.jsp">Begin Shopping</a>
            <a class="nav-link" href="listorder.jsp">List All Orders</a>
            <a class="nav-link" href="showcart.jsp">View Cart</a>

            <% if (userName == null) { %>
                <a class="nav-link" href="login.jsp">Log In</a>
            <% } else { %>
                <div class="user-status">Signed in as: <%= escapeHtml(userName) %></div>
                <a class="nav-link" href="logout.jsp">Log Out</a>
            <% } %>

            <a class="nav-link" href="customer.jsp">Customer Information</a>
            <a class="nav-link" href="admin.jsp">Administrator Report</a>

            <% if (userName != null && userName.equalsIgnoreCase("arnold")) { %>
                <a class="nav-link" href="adminProducts.jsp">Manage Products</a>
                <a class="nav-link" href="adminInventory.jsp">Manage Inventory</a>
                <a class="nav-link" href="inventory.jsp">Warehouse Inventory</a>
            <% } else { %>
                <p class="admin-note">
                    Login with admin account to manage products and inventory<br>
                    <small>(e.g. arnold / 304Arnold!)</small>
                </p>
            <% } %>
        </div>

        <div class="shipment-box">
            <h3>Shipment Tests</h3>
            <p>
                <a href="ship.jsp?orderId=1">Process order 1</a> |
                <a href="ship.jsp?orderId=3">Process order 3</a>
            </p>
            <p class="note">Shipment processing changes inventory once implemented. Use the lab sample database for these tests.</p>
        </div>
    </div>
</body>
</html>