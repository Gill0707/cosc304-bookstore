<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String email = request.getParameter("email");
String newPassword = request.getParameter("newPassword");
String message = null;

if (email != null && newPassword != null && !newPassword.isEmpty()) {
    // Save the new password
    try (Connection con = getConnection();
         PreparedStatement pstmt = con.prepareStatement(
             "UPDATE customer SET password = ? WHERE email = ?")) {
        pstmt.setString(1, newPassword);
        pstmt.setString(2, email);
        int rows = pstmt.executeUpdate();
        if (rows > 0) {
            message = "Password updated successfully. You can now log in.";
        } else {
            message = "Email not found.";
        }
    } catch (Exception e) {
        message = "Error: " + e.getMessage();
    }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Set New Password - PageHouse</title>
    <style>
        body { font-family: system-ui, sans-serif; background: #f1f8e9; margin: 0; }
        .box { max-width: 420px; margin: 4rem auto; background: white; padding: 2rem; border-radius: 12px; box-shadow: 0 3px 10px rgba(0,0,0,0.1); }
        input, button { width: 100%; padding: 0.7rem; margin: 0.4rem 0; border-radius: 6px; border: 1px solid #ccc; }
        button { background: #2e7d32; color: white; border: none; cursor: pointer; }
        .msg { padding: 0.8rem; background: #c8e6c9; border-radius: 6px; margin-bottom: 1rem; }
    </style>
</head>
<body>
<div class="box">
    <h2>Set New Password</h2>
    <% if (message != null) { %>
        <div class="msg"><%= escapeHtml(message) %></div>
        <p><a href="login.jsp">Go to Login</a></p>
    <% } else if (email != null) { %>
        <p>Resetting password for: <b><%= escapeHtml(email) %></b></p>
        <form method="post" action="resetPassword.jsp">
            <input type="hidden" name="email" value="<%= escapeHtml(email) %>">
            <input type="password" name="newPassword" required placeholder="New password">
            <button type="submit">Save New Password</button>
        </form>
    <% } else { %>
        <p>No email provided.</p>
        <p><a href="forgotPassword.jsp">Try again</a></p>
    <% } %>
</div>
</body>
</html>