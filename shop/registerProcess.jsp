<%@ page import="java.sql.*, java.util.UUID" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%
String firstName   = request.getParameter("firstName");
String lastName    = request.getParameter("lastName");
String email       = request.getParameter("email");
String userid      = request.getParameter("userid");
String password    = request.getParameter("password");
String phonenum    = request.getParameter("phonenum");
String address     = request.getParameter("address");
String city        = request.getParameter("city");
String state       = request.getParameter("state");
String postalCode  = request.getParameter("postalCode");
String country     = request.getParameter("country");

if (userid == null || userid.trim().isEmpty() || password == null || password.isEmpty()) {
    session.setAttribute("registerMessage", "User ID and password are required.");
    response.sendRedirect("register.jsp");
    return;
}

String token = UUID.randomUUID().toString();

try (Connection con = getConnection()) {
    // Check if userid already exists
    String checkSql = "SELECT customerId FROM customer WHERE userid = ?";
    try (PreparedStatement check = con.prepareStatement(checkSql)) {
        check.setString(1, userid.trim());
        try (ResultSet rs = check.executeQuery()) {
            if (rs.next()) {
                session.setAttribute("registerMessage", "User ID already exists. Please choose another.");
                response.sendRedirect("register.jsp");
                return;
            }
        }
    }

    String insertSql = "INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password, emailVerified, verificationToken) " +
                       "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)";
    try (PreparedStatement pstmt = con.prepareStatement(insertSql)) {
        pstmt.setString(1, firstName);
        pstmt.setString(2, lastName);
        pstmt.setString(3, email);
        pstmt.setString(4, phonenum);
        pstmt.setString(5, address);
        pstmt.setString(6, city);
        pstmt.setString(7, state);
        pstmt.setString(8, postalCode);
        pstmt.setString(9, country);
        pstmt.setString(10, userid.trim());
        pstmt.setString(11, password);
        pstmt.setString(12, token);
        pstmt.executeUpdate();
    }

    // Build verification link (shown for the lab)
    String verifyLink = request.getRequestURL().toString()
                      .replace("registerProcess.jsp", "verify.jsp")
                      + "?token=" + token;

    session.setAttribute("registerMessage",
        "Account created! Click the link below to verify your email:<br><br>" +
        "<a href='" + verifyLink + "'>" + verifyLink + "</a>");
    response.sendRedirect("register.jsp");

} catch (SQLException e) {
    session.setAttribute("registerMessage", "Registration failed: " + e.getMessage());
    response.sendRedirect("register.jsp");
}
%>