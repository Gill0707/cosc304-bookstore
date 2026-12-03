<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PageHouse - Edit Product</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; font-family: 'Segoe UI', system-ui, sans-serif; background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%); color: #1b5e20; }
        header { background: #2e7d32; color: white; text-align: center; padding: 1.8rem 1rem; }
        .container { max-width: 560px; margin: 2.5rem auto; padding: 0 1.2rem; }
        .box { background: white; padding: 2rem; border-radius: 12px; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
        .form-group { margin-bottom: 1rem; }
        label { display: block; font-weight: 600; margin-bottom: 0.3rem; }
        input[type="text"], input[type="number"], select, textarea {
            width: 100%; padding: 0.7rem; border: 2px solid #c8e6c9; border-radius: 8px; font-size: 1rem;
        }
        textarea { height: 80px; }
        .btn { background: #2e7d32; color: white; padding: 0.8rem 1.5rem; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; }
        .back-link { display: inline-block; margin-top: 1rem; color: #2e7d32; text-decoration: none; }
    </style>
</head>
<body>
    <header><h1><%= request.getParameter("id") != null ? "Edit Book" : "Add New Book" %></h1></header>
    <div class="container">
        <div class="box">
<%
String id = request.getParameter("id");
String name = "", desc = "", price = "", categoryId = "";

if (id != null) {
    try (Connection con = getConnection();
         PreparedStatement pstmt = con.prepareStatement("SELECT * FROM product WHERE productId = ?")) {
        pstmt.setInt(1, Integer.parseInt(id));
        try (ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                name = rs.getString("productName");
                desc = rs.getString("productDesc");
                price = rs.getString("productPrice");
                categoryId = rs.getString("categoryId");
            }
        }
    } catch (Exception e) { /* ignore */ }
}

if ("POST".equalsIgnoreCase(request.getMethod())) {
    try (Connection con = getConnection()) {
        if (id == null || id.isEmpty()) {
            // Insert
            String sql = "INSERT INTO product (productName, productPrice, productDesc, categoryId) VALUES (?, ?, ?, ?)";
            try (PreparedStatement pstmt = con.prepareStatement(sql)) {
                pstmt.setString(1, request.getParameter("productName"));
                pstmt.setDouble(2, Double.parseDouble(request.getParameter("productPrice")));
                pstmt.setString(3, request.getParameter("productDesc"));
                pstmt.setInt(4, Integer.parseInt(request.getParameter("categoryId")));
                pstmt.executeUpdate();
            }
        } else {
            // Update
            String sql = "UPDATE product SET productName=?, productPrice=?, productDesc=?, categoryId=? WHERE productId=?";
            try (PreparedStatement pstmt = con.prepareStatement(sql)) {
                pstmt.setString(1, request.getParameter("productName"));
                pstmt.setDouble(2, Double.parseDouble(request.getParameter("productPrice")));
                pstmt.setString(3, request.getParameter("productDesc"));
                pstmt.setInt(4, Integer.parseInt(request.getParameter("categoryId")));
                pstmt.setInt(5, Integer.parseInt(id));
                pstmt.executeUpdate();
            }
        }
        response.sendRedirect("adminProducts.jsp");
        return;
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    }
}
%>
            <form method="post">
                <div class="form-group">
                    <label>Title</label>
                    <input type="text" name="productName" value="<%= name %>" required>
                </div>
                <div class="form-group">
                    <label>Price</label>
                    <input type="number" step="0.01" name="productPrice" value="<%= price %>" required>
                </div>
                <div class="form-group">
                    <label>Description</label>
                    <textarea name="productDesc"><%= desc %></textarea>
                </div>
                <div class="form-group">
                    <label>Category</label>
                    <select name="categoryId" required>
                        <%
                        try (Connection con = getConnection();
                             Statement stmt = con.createStatement();
                             ResultSet rs = stmt.executeQuery("SELECT categoryId, categoryName FROM category ORDER BY categoryName")) {
                            while (rs.next()) {
                                String cid = rs.getString("categoryId");
                                String selected = cid.equals(categoryId) ? "selected" : "";
                                out.println("<option value='" + cid + "' " + selected + ">" + rs.getString("categoryName") + "</option>");
                            }
                        } catch (Exception e) {}
                        %>
                    </select>
                </div>
                <button type="submit" class="btn">Save</button>
            </form>
            <a href="adminProducts.jsp" class="back-link">← Back to Products</a>
        </div>
    </div>
</body>
</html>