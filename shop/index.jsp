<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
%>


<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>G & A Grocery</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%);
            color: #1b5e20;
            min-height: 100vh;
        }
        header {
            background: #2e7d32;
            color: white;
            text-align: center;
            padding: 2.2rem 1rem;
            box-shadow: 0 4px 12px rgba(0,0,0,0.12);
        }
        header h1 {
            margin: 0;
            font-size: 2.4rem;
            letter-spacing: -0.5px;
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
    <div class"container">
        <div class="nav-grid">
            <a class="nav-link" href="listprod.jsp">Begin Shopping</a>
            <a class="nav-link" href="listorder.jsp">List All Orders</a>
            <% if (userName == null) { %>
                <a class="nav-link" href="login.jsp">Log In</a>
            <% } else { %>
                <div class="user-status">Signed in as: <%= escapeHtml(userName) %></div>
                <a class="nav-link" href="logout.jsp">Log Out</a>
            <% } %>
            <a class="nav-link" href="customer.jsp">Customer Information</a>
            <a class="nav-link" href="admin.jsp">Administrator Report</a>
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
<!-- <body>
<h1 align="center">Welcome to G & A Grocery</h1>

<h2 align="center"><a href="listprod.jsp">Begin Shopping</a></h2>
<h2 align="center"><a href="listorder.jsp">List All Orders</a></h2>

<% if (userName == null) { %>
<h2 align="center"><a href="login.jsp">Log In</a></h2>
<% } else { %>
<h3 align="center">Signed in as: <%= escapeHtml(userName) %></h3>
<h2 align="center"><a href="logout.jsp">Log Out</a></h2>
<% } %>

<h2 align="center"><a href="customer.jsp">Customer Information</a></h2>
<h2 align="center"><a href="admin.jsp">Administrator Report</a></h2>

<h3 align="center">Shipment Tests</h3>
<p align="center"><a href="ship.jsp?orderId=1">Process order 1</a> |
    <a href="ship.jsp?orderId=3">Process order 3</a></p>
<p align="center"><small>Shipment processing changes inventory once implemented. Use the lab sample database for these tests.</small></p>
</body>
</html> -->
