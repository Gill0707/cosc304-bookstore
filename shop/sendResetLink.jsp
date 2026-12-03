<%@ page import="java.sql.*, java.util.UUID, java.sql.Timestamp" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%
String email = request.getParameter("email");
if (email == null || email.trim().isEmpty()) {
    response.sendRedirect("forgotPassword.jsp");
    return;
}

String token = UUID.randomUUID().toString();
Timestamp expiry = new Timestamp(System.currentTimeMillis() + 60 * 60 * 1000); // 1 hour

try (Connection con = getConnection();
     PreparedStatement pstmt = con.prepareStatement(
         "UPDATE customer SET resetToken = ?, resetTokenExpiry = ? WHERE email = ?")) {
    pstmt.setString(1, token);
    pstmt.setTimestamp(2, expiry);
    pstmt.setString(3, email.trim());
    int updated = pstmt.executeUpdate();

    if (updated > 0) {
        String resetLink = request.getRequestURL().toString()
                         .replace("sendResetLink.jsp", "resetPassword.jsp")
                         + "?token=" + token;
        out.println("<!DOCTYPE html><html><head><title>Reset Link</title></head><body style='font-family:sans-serif;text-align:center;padding:2rem;'>");
        out.println("<h2>Reset link generated</h2>");
        out.println("<p>(In a real system this would be emailed to you)</p>");
        out.println("<p><a href='" + resetLink + "'>" + resetLink + "</a></p>");
        out.println("<p><a href='login.jsp'>Back to Login</a></p>");
        out.println("</body></html>");
    } else {
        out.println("<p>No account found with that email.</p>");
        out.println("<p><a href='forgotPassword.jsp'>Try again</a></p>");
    }
} catch (Exception e) {
    out.println("<p>Error: " + e.getMessage() + "</p>");
}
%>