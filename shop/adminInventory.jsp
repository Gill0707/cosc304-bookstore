<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
String currentUser = (String) session.getAttribute("authenticatedUser");
if (currentUser == null || !currentUser.equalsIgnoreCase("arnold")) {
    response.sendRedirect("index.jsp");
    return;
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PageHouse - Manage Inventory</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; font-family: 'Segoe UI', system-ui, sans-serif; background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%); color: #1b5e20; }
        header { background: #2e7d32; color: white; text-align: center; padding: 1.8rem 1rem; }
        .container { max-width: 900px; margin: 2rem auto; padding: 0 1.2rem; }
        table { width: 100%; border-collapse: collapse; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
        th { background: #2e7d32; color: white; padding: 0.8rem; text-align: left; }
        td { padding: 0.7rem 0.8rem; border-bottom: 1px solid #e8f5e9; }
        input[type="number"] { width: 80px; padding: 0.4rem; border: 2px solid #c8e6c9; border-radius: 6px; }
        .btn { background: #2e7d32; color: white; border: none; padding: 0.4rem 0.8rem; border-radius: 6px; cursor: pointer; font-weight: 600; }
        .back-link { display: inline-block; margin-top: 1.5rem; color: #2e7d32; text-decoration: none; font-weight: 600; }
        .success { color: #2e7d32; font-weight: 600; margin-bottom: 1rem; }
    </style>
</head>
<body>
    <header><h1>Manage Inventory</h1></header>
    <div class="container">
        <%
        String msg = (String) session.getAttribute("invMessage");
        if (msg != null) {
            out.println("<div class='success'>" + msg + "</div>");
            session.removeAttribute("invMessage");
        }

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String productId = request.getParameter("productId");
            String newQty = request.getParameter("quantity");
            try (Connection con = getConnection()) {
                String sql = "UPDATE productinventory SET quantity = ? WHERE productId = ? AND warehouseId = 1";
                try (PreparedStatement pstmt = con.prepareStatement(sql)) {
                    pstmt.setInt(1, Integer.parseInt(newQty));
                    pstmt.setInt(2, Integer.parseInt(productId));
                    int rows = pstmt.executeUpdate();
                    if (rows == 0) {
                        // Insert if no inventory record exists
                        String insert = "INSERT INTO productinventory (productId, warehouseId, quantity, price) VALUES (?, 1, ?, 0)";
                        try (PreparedStatement ins = con.prepareStatement(insert)) {
                            ins.setInt(1, Integer.parseInt(productId));
                            ins.setInt(2, Integer.parseInt(newQty));
                            ins.executeUpdate();
                        }
                    }
                    session.setAttribute("invMessage", "Inventory updated successfully.");
                    response.sendRedirect("adminInventory.jsp");
                    return;
                }
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
            }
        }
        %>

        <table>
            <tr>
                <th>ID</th>
                <th>Title</th>
                <th>Current Stock</th>
                <th>Update Quantity</th>
            </tr>
            <%
            try (Connection con = getConnection();
                 Statement stmt = con.createStatement();
                 ResultSet rs = stmt.executeQuery(
                     "SELECT p.productId, p.productName, ISNULL(pi.quantity, 0) AS quantity " +
                     "FROM product p LEFT JOIN productinventory pi ON p.productId = pi.productId AND pi.warehouseId = 1 " +
                     "ORDER BY p.productId")) {
                while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("productId") %></td>
                <td><%= rs.getString("productName") %></td>
                <td><%= rs.getInt("quantity") %></td>
                <td>
                    <form method="post" style="display:flex; gap:0.5rem; align-items:center;">
                        <input type="hidden" name="productId" value="<%= rs.getInt("productId") %>">
                        <input type="number" name="quantity" value="<%= rs.getInt("quantity") %>" min="0" required>
                        <button type="submit" class="btn">Update</button>
                    </form>
                </td>
            </tr>
            <%
                }
            } catch (SQLException e) {
                out.println("<tr><td colspan='4'>Error loading inventory</td></tr>");
            }
            %>
        </table>
        <a href="index.jsp" class="back-link">← Main Page</a>
    </div>
</body>
</html>