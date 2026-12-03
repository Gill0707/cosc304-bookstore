<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
String productId = request.getParameter("productId");
String userName = (String) session.getAttribute("authenticatedUser");

if (productId == null || productId.isEmpty()) {
    response.sendRedirect("listprod.jsp");
    return;
}

String message = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String rating = request.getParameter("rating");
    String comment = request.getParameter("comment");

    try (Connection con = getConnection()) {
        // Get customerId from username
        int customerId = 0;
        try (PreparedStatement pstmt = con.prepareStatement("SELECT customerId FROM customer WHERE userid = ?")) {
            pstmt.setString(1, userName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) customerId = rs.getInt("customerId");
            }
        }

        String sql = "INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) VALUES (?, GETDATE(), ?, ?, ?)";
        try (PreparedStatement pstmt = con.prepareStatement(sql)) {
            pstmt.setInt(1, Integer.parseInt(rating));
            pstmt.setInt(2, customerId);
            pstmt.setInt(3, Integer.parseInt(productId));
            pstmt.setString(4, comment);
            pstmt.executeUpdate();
            message = "Review submitted successfully!";
        }
    } catch (Exception e) {
        message = "Error submitting review: " + e.getMessage();
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PageHouse - Write a Review</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; font-family: 'Segoe UI', system-ui, sans-serif; background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%); color: #1b5e20; }
        header { background: #2e7d32; color: white; text-align: center; padding: 1.8rem 1rem; }
        .container { max-width: 560px; margin: 2.5rem auto; padding: 0 1.2rem; }
        .box { background: white; padding: 2rem; border-radius: 12px; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
        .form-group { margin-bottom: 1.2rem; }
        label { display: block; font-weight: 600; margin-bottom: 0.4rem; }
        select, textarea { width: 100%; padding: 0.7rem; border: 2px solid #c8e6c9; border-radius: 8px; font-size: 1rem; }
        textarea { height: 100px; }
        .btn { background: #2e7d32; color: white; padding: 0.8rem 1.5rem; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; }
        .success { color: #2e7d32; font-weight: 600; margin-bottom: 1rem; }
        .error { color: #c62828; font-weight: 600; margin-bottom: 1rem; }
        .back-link { display: inline-block; margin-top: 1rem; color: #2e7d32; text-decoration: none; }
    </style>
</head>
<body>
    <header><h1>Write a Review</h1></header>
    <div class="container">
        <div class="box">
            <% if (!message.isEmpty()) { %>
                <div class="<%= message.contains("Error") ? "error" : "success" %>"><%= message %></div>
            <% } %>
            <form method="post">
                <input type="hidden" name="productId" value="<%= productId %>">
                <div class="form-group">
                    <label>Rating</label>
                    <select name="rating" required>
                        <option value="5">5 - Excellent</option>
                        <option value="4">4 - Good</option>
                        <option value="3">3 - Average</option>
                        <option value="2">2 - Poor</option>
                        <option value="1">1 - Terrible</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Comment</label>
                    <textarea name="comment" required placeholder="Share your thoughts about this book..."></textarea>
                </div>
                <button type="submit" class="btn">Submit Review</button>
            </form>
            <a href="product.jsp?id=<%= productId %>" class="back-link">← Back to Product</a>
        </div>
    </div>
</body>
</html>