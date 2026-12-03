<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%
String token = request.getParameter("token");
String password = request.getParameter("password");

if (token == null || password == null || password.isEmpty()) {
    out.println("<p>Invalid request.</p>");
    return;
}

try (Connection con = getConnection();
     PreparedStatement pstmt = con.prepareStatement(
         "UPDATE customer SET password = ?, resetToken = NULL, resetTokenExpiry = NULL "
       + "WHERE resetToken = ? AND resetTokenExpiry > GETDATE()")) {
    pstmt.setString(1, password);
    pstmt.setString(2, token);
    int updated = pstmt.executeUpdate();

    if (updated > 0) {
        out.println("<!DOCTYPE html><html><body style='font-family:sans-serif;text-align:center;padding:2rem;'>");
        out.println("<h2>Password updated!</h2>");
        out.println("<p><a href='login.jsp'>Log In</a></p>");
        out.println("</body></html>");
    } else {
        out.println("<p>Invalid or expired reset link.</p>");
        out.println("<p><a href='forgotPassword.jsp'>Request a new link</a></p>");
    }
} catch (Exception e) {
    out.println("<p>Error: " + e.getMessage() + "</p>");
}
%>