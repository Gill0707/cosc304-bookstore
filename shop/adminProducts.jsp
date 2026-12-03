<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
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
    <title>PageHouse - Manage Products</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; font-family: 'Segoe UI', system-ui, sans-serif; background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%); color: #1b5e20; }
        header { background: #2e7d32; color: white; text-align: center; padding: 1.8rem 1rem; }
        .container { max-width: 1100px; margin: 2rem auto; padding: 0 1.2rem; }
        .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; }
        .add-btn { background: #2e7d32; color: white; padding: 0.6rem 1.2rem; border-radius: 8px; text-decoration: none; font-weight: 600; }
        table { width: 100%; border-collapse: collapse; background: white; border-radius: 12px; overflow: hidden; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
        th { background: #2e7d32; color: white; padding: 0.8rem; text-align: left; }
        td { padding: 0.7rem 0.8rem; border-bottom: 1px solid #e8f5e9; }
        tr:hover td { background: #f1f8e9; }
        .action { color: #2e7d32; text-decoration: none; font-weight: 600; margin-right: 0.8rem; }
        .delete { color: #c62828; }
        .back-link { display: inline-block; margin-top: 1.5rem; color: #2e7d32; text-decoration: none; font-weight: 600; }
    </style>
</head>
<body>
    <header><h1>Manage Products</h1></header>
    <div class="container">
        <div class="top-bar">
            <h2 style="margin:0;">All Books</h2>
            <a href="adminProductEdit.jsp" class="add-btn">+ Add New Book</a>
        </div>

        <table>
            <tr>
                <th>ID</th>
                <th>Title</th>
                <th>Category</th>
                <th>Price</th>
                <th>Actions</th>
            </tr>
            <%
            NumberFormat curr = NumberFormat.getCurrencyInstance();
            try (Connection con = getConnection();
                 Statement stmt = con.createStatement();
                 ResultSet rs = stmt.executeQuery(
                     "SELECT p.productId, p.productName, p.productPrice, c.categoryName " +
                     "FROM product p JOIN category c ON p.categoryId = c.categoryId ORDER BY p.productId")) {
                while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getInt("productId") %></td>
                <td><%= rs.getString("productName") %></td>
                <td><%= rs.getString("categoryName") %></td>
                <td><%= curr.format(rs.getDouble("productPrice")) %></td>
                <td>
                    <a href="adminProductEdit.jsp?id=<%= rs.getInt("productId") %>" class="action">Edit</a>
                    <a href="adminProductDelete.jsp?id=<%= rs.getInt("productId") %>" class="action delete"
                       onclick="return confirm('Delete this book?');">Delete</a>
                </td>
            </tr>
            <%
                }
            } catch (SQLException e) {
                out.println("<tr><td colspan='5'>Error: " + e.getMessage() + "</td></tr>");
            }
            %>
        </table>
        <a href="index.jsp" class="back-link">← Main Page</a>
    </div>
</body>
</html>