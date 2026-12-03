<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<!DOCTYPE html>
<html>
<head>
<title>Verify Email - PageHouse</title>
<style>
body { font-family: system-ui, sans-serif; background: #f1f8e9; padding: 2rem; text-align: center; }
.box { max-width: 480px; margin: 2rem auto; background: white; padding: 2rem; border-radius: 12px; }
a { color: #2e7d32; font-weight: 600; }
</style>
</head>
<body>
<div class="box">
<%
String token = request.getParameter("token");
if (token == null) {
    out.println("<p>Invalid verification link.</p>");
} else {
    try (Connection con = getConnection();
         PreparedStatement pstmt = con.prepareStatement(
             "UPDATE customer SET emailVerified = 1, verificationToken = NULL WHERE verificationToken = ?")) {
        pstmt.setString(1, token);
        int updated = pstmt.executeUpdate();

        if (updated > 0) {
            out.println("<h2>Email verified!</h2>");
            out.println("<p>Your account is now active.</p>");
            out.println("<p><a href='login.jsp'>Log In</a></p>");
        } else {
            out.println("<p>Invalid or already used verification link.</p>");
        }
    } catch (Exception e) {
        out.println("<p>Error: " + e.getMessage() + "</p>");
    }
}
%>
</div>
</body>
</html>