<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Warehouse Inventory - PageHouse</title>
    <style>
        body { margin:0; font-family: system-ui, sans-serif; background:#f1f8e9; color:#1b5e20; }
        header { background:#2e7d32; color:white; text-align:center; padding:1.5rem; }
        .container { max-width:1000px; margin:2rem auto; padding:0 1rem; }
        table { width:100%; border-collapse:collapse; background:white; border-radius:10px; overflow:hidden; }
        th { background:#2e7d32; color:white; padding:0.8rem; }
        td { padding:0.7rem; border-bottom:1px solid #e8f5e9; text-align:center; }
        input[type="number"] { width:80px; padding:0.3rem; }
        .btn { background:#2e7d32; color:white; border:none; padding:0.4rem 0.8rem; border-radius:6px; cursor:pointer; }
        .msg { padding:1rem; margin-bottom:1rem; border-radius:8px; background:#c8e6c9; }
    </style>
</head>
<body>
<%@ include file="header.jsp" %>
<header><h1>Warehouse Inventory</h1></header>

<div class="container">
<%
String msg = request.getParameter("msg");
if (msg != null) {
    out.println("<div class='msg'>" + escapeHtml(msg) + "</div>");
}

try (Connection con = getConnection();
     Statement stmt = con.createStatement();
     ResultSet rs = stmt.executeQuery(
         "SELECT p.productId, p.productName, pi.quantity, pi.warehouseId " +
         "FROM product p " +
         "JOIN productinventory pi ON p.productId = pi.productId " +
         "ORDER BY p.productName")) {

    out.println("<form method='post' action='updateInventory.jsp'>");
    out.println("<table>");
    out.println("<tr><th>Product ID</th><th>Product Name</th><th>Warehouse</th><th>Current Qty</th><th>New Qty</th></tr>");

    while (rs.next()) {
        int pid = rs.getInt("productId");
        String name = escapeHtml(rs.getString("productName"));
        int qty = rs.getInt("quantity");
        int wid = rs.getInt("warehouseId");

        out.println("<tr>");
        out.println("<td>" + pid + "</td>");
        out.println("<td>" + name + "</td>");
        out.println("<td>" + wid + "</td>");
        out.println("<td>" + qty + "</td>");
        out.println("<td><input type='number' name='qty_" + pid + "' value='" + qty + "' min='0'></td>");
        out.println("</tr>");
    }
    out.println("</table>");
    out.println("<p style='text-align:right; margin-top:1rem;'><button type='submit' class='btn'>Update Inventory</button></p>");
    out.println("</form>");

} catch (Exception e) {
    out.println("<p style='color:red;'>Error: " + escapeHtml(e.getMessage()) + "</p>");
}
%>
<p><a href="index.jsp">← Main Page</a></p>
</div>
</body>
</html>