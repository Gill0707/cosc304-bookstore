<%@ page import="java.sql.*, java.text.NumberFormat, java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
if (userName == null) {
    response.sendRedirect("login.jsp");
    return;
}

String custIdParam   = request.getParameter("customerId");
String paymentType   = request.getParameter("paymentType");
String paymentNumber = request.getParameter("paymentNumber");
String paymentExpiry = request.getParameter("paymentExpiry");

int customerId;
try {
    customerId = Integer.parseInt(custIdParam);
} catch (Exception e) {
    out.println("<h2>Invalid customer.</h2>");
    return;
}

@SuppressWarnings("unchecked")
HashMap<String, ArrayList<Object>> productList =
    (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

if (productList == null || productList.isEmpty()) {
    out.println("<h2>Your shopping cart is empty.</h2>");
    return;
}

NumberFormat currFormat = NumberFormat.getCurrencyInstance();
double total = 0;
int orderId = 0;

try (Connection con = getConnection()) {
    con.setAutoCommit(false);

    try {
        // Save payment method
        String paySql = "INSERT INTO paymentmethod (paymentType, paymentNumber, paymentExpiryDate, customerId) "
                      + "VALUES (?, ?, ?, ?)";
        try (PreparedStatement payStmt = con.prepareStatement(paySql)) {
            payStmt.setString(1, paymentType);
            payStmt.setString(2, paymentNumber);
            payStmt.setDate(3, java.sql.Date.valueOf(paymentExpiry + "-01"));
            payStmt.setInt(4, customerId);
            payStmt.executeUpdate();
        }

        // Create order summary
        String orderSql = "INSERT INTO ordersummary (customerId, orderDate, totalAmount) "
                        + "VALUES (?, GETDATE(), 0)";
        try (PreparedStatement orderStmt = con.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
            orderStmt.setInt(1, customerId);
            orderStmt.executeUpdate();
            try (ResultSet keys = orderStmt.getGeneratedKeys()) {
                if (keys.next()) {
                    orderId = keys.getInt(1);
                }
            }
        }

        // Insert order products
        String prodSql = "INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
        try (PreparedStatement prodStmt = con.prepareStatement(prodSql)) {
            for (ArrayList<Object> product : productList.values()) {
                int productId = Integer.parseInt(product.get(0).toString());
                double price  = Double.parseDouble(product.get(2).toString());
                int qty       = Integer.parseInt(product.get(3).toString());

                prodStmt.setInt(1, orderId);
                prodStmt.setInt(2, productId);
                prodStmt.setInt(3, qty);
                prodStmt.setDouble(4, price);
                prodStmt.executeUpdate();

                total += price * qty;
            }
        }

        // Update total
        String updateSql = "UPDATE ordersummary SET totalAmount = ? WHERE orderId = ?";
        try (PreparedStatement updateStmt = con.prepareStatement(updateSql)) {
            updateStmt.setDouble(1, total);
            updateStmt.setInt(2, orderId);
            updateStmt.executeUpdate();
        }

        con.commit();
        session.removeAttribute("productList");

        // Success page
        %>
        <!DOCTYPE html>
        <html>
        <head>
            <title>Order Complete</title>
            <style>
                body {
                    font-family: system-ui, sans-serif;
                    background: #f1f8e9;
                    padding: 2rem;
                    text-align: center;
                }
                .box {
                    max-width: 480px;
                    margin: 2rem auto;
                    background: white;
                    padding: 2rem;
                    border-radius: 12px;
                }
            </style>
        </head>
        <body>
            <div class="box">
                <h2>Order completed successfully!</h2>
                <p>Order ID: <b><%= orderId %></b></p>
                <p>Total: <b><%= currFormat.format(total) %></b></p>
                <p>
                    <a href="listorder.jsp">View Orders</a> |
                    <a href="listprod.jsp">Continue Shopping</a>
                </p>
            </div>
        </body>
        </html>
        <%

    } catch (Exception e) {
        con.rollback();
        out.println("<h2>Order failed</h2>");
        out.println("<p>" + escapeHtml(e.getMessage()) + "</p>");
        out.println("<p><a href='showcart.jsp'>Return to Cart</a></p>");
    }
} catch (Exception e) {
    out.println("<h2>Database error</h2>");
    out.println("<p>" + escapeHtml(e.getMessage()) + "</p>");
}
%>