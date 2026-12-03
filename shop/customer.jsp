<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PageHouse - My Account</title>
    <style>
        * { box-sizing: border-box; }
        body { margin: 0; font-family: 'Segoe UI', system-ui, sans-serif; background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%); color: #1b5e20; }
        .container { max-width: 640px; margin: 2.5rem auto; padding: 0 1.2rem; }
        .box { background: white; padding: 1.8rem; border-radius: 12px; box-shadow: 0 3px 10px rgba(0,0,0,0.08); }
        .form-group { margin-bottom: 1rem; }
        label { display: block; font-weight: 600; margin-bottom: 0.3rem; }
        input[type="text"], input[type="email"] { width: 100%; padding: 0.65rem; border: 2px solid #c8e6c9; border-radius: 8px; }
        .btn { background: #2e7d32; color: white; padding: 0.7rem 1.4rem; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; }
        .success { color: #2e7d32; font-weight: 600; margin-bottom: 1rem; }
        .back-link { display: inline-block; margin-top: 1rem; color: #2e7d32; text-decoration: none; font-weight: 600; }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>
    <div class="container">
        <div class="box">
<%
// userName is already declared in header.jsp
String message = (String) session.getAttribute("accountMessage");
if (message != null) {
    out.println("<div class='success'>" + escapeHtml(message) + "</div>");
    session.removeAttribute("accountMessage");
}

if ("POST".equalsIgnoreCase(request.getMethod())) {
    // Handle update
    try (Connection con = getConnection()) {
        String sql = "UPDATE customer SET firstName=?, lastName=?, email=?, phonenum=?, address=?, city=?, state=?, postalCode=?, country=? WHERE userid=?";
        try (PreparedStatement pstmt = con.prepareStatement(sql)) {
            pstmt.setString(1, request.getParameter("firstName"));
            pstmt.setString(2, request.getParameter("lastName"));
            pstmt.setString(3, request.getParameter("email"));
            pstmt.setString(4, request.getParameter("phonenum"));
            pstmt.setString(5, request.getParameter("address"));
            pstmt.setString(6, request.getParameter("city"));
            pstmt.setString(7, request.getParameter("state"));
            pstmt.setString(8, request.getParameter("postalCode"));
            pstmt.setString(9, request.getParameter("country"));
            pstmt.setString(10, userName);
            pstmt.executeUpdate();
            session.setAttribute("accountMessage", "Account updated successfully.");
            response.sendRedirect("customer.jsp");
            return;
        }
    } catch (SQLException e) {
        out.println("<p style='color:red;'>Update failed: " + e.getMessage() + "</p>");
    }
}

try (Connection con = getConnection()) {
    String sql = "SELECT * FROM customer WHERE userid = ?";
    try (PreparedStatement pstmt = con.prepareStatement(sql)) {
        pstmt.setString(1, userName);
        try (ResultSet rst = pstmt.executeQuery()) {
            if (rst.next()) {
%>
            <form method="post" action="customer.jsp">
                <div class="form-group"><label>First Name</label><input type="text" name="firstName" value="<%= escapeHtml(rst.getString("firstName")) %>"></div>
                <div class="form-group"><label>Last Name</label><input type="text" name="lastName" value="<%= escapeHtml(rst.getString("lastName")) %>"></div>
                <div class="form-group"><label>Email</label><input type="email" name="email" value="<%= escapeHtml(rst.getString("email")) %>"></div>
                <div class="form-group"><label>Phone</label><input type="text" name="phonenum" value="<%= escapeHtml(rst.getString("phonenum")) %>"></div>
                <div class="form-group"><label>Address</label><input type="text" name="address" value="<%= escapeHtml(rst.getString("address")) %>"></div>
                <div class="form-group"><label>City</label><input type="text" name="city" value="<%= escapeHtml(rst.getString("city")) %>"></div>
                <div class="form-group"><label>State</label><input type="text" name="state" value="<%= escapeHtml(rst.getString("state")) %>"></div>
                <div class="form-group"><label>Postal Code</label><input type="text" name="postalCode" value="<%= escapeHtml(rst.getString("postalCode")) %>"></div>
                <div class="form-group"><label>Country</label><input type="text" name="country" value="<%= escapeHtml(rst.getString("country")) %>"></div>
                <button type="submit" class="btn">Save Changes</button>
            </form>
<%
            }
        }
    }
} catch (SQLException e) {
    out.println("<p style='color:red;'>" + e.getMessage() + "</p>");
}
%>
            <a href="index.jsp" class="back-link">← Main Page</a>
        </div>
    </div>
</body>
</html>