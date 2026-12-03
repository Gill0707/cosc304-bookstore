<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
%>

<style>
    .site-header {
        background: #2e7d32;
        color: white;
        padding: 1rem 1.5rem;
        box-shadow: 0 4px 12px rgba(0,0,0,0.12);
        margin: 0;
    }
    .header-inner {
        max-width: 1100px;
        margin: 0 auto;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 1rem;
    }
    .site-header h1 {
        margin: 0;
        font-size: 1.7rem;
        font-weight: 600;
    }
    .site-header h1 a {
        color: white;
        text-decoration: none;
    }
    .site-header h1 a:hover {
        opacity: 0.9;
    }
    .nav-links {
        display: flex;
        gap: 1.2rem;
        flex-wrap: wrap;
    }
    .nav-links a {
        color: white;
        text-decoration: none;
        font-weight: 500;
        padding: 0.3rem 0.5rem;
        border-radius: 4px;
    }
    .nav-links a:hover {
        background: rgba(255,255,255,0.15);
    }
    .header-line {
        border: none;
        border-top: 4px solid #43a047;
        margin: 0;
    }
</style>

<header class="site-header">
    <div class="header-inner">
        <h1><a href="index.jsp">PageHouse BookStore</a></h1>
        <nav class="nav-links">
            <a href="listprod.jsp">Shop</a>
            <a href="showcart.jsp">Cart</a>
            <a href="listorder.jsp">Orders</a>
            <% if (userName == null) { %>
                <a href="login.jsp">Log In</a>
            <% } else { %>
                <a href="customer.jsp">Account</a>
                <a href="logout.jsp">Log Out</a>
            <% } %>
        </nav>
    </div>
</header>
<hr class="header-line">