<%@ page import="java.sql.*" %>
<%@ page import="java.util.HashMap, java.util.ArrayList" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="jdbc.jsp" %>
<%
request.setCharacterEncoding("UTF-8");
String username = request.getParameter("username");
String password = request.getParameter("password");
boolean validLogin = false;  // Invalid until the database confirms credentials.

if (username != null && !username.trim().isEmpty() &&
    password != null && !password.isEmpty())
{
    username = username.trim();
    try (Connection con = getConnection())
    {
        String sql = "SELECT userId FROM customer WHERE userId = ? AND password = ?";

        try (PreparedStatement pstmt = con.prepareStatement(sql))
        {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            try (ResultSet rst = pstmt.executeQuery())
            {
                if (rst.next())
                {
                    validLogin = true;
                }
            }
        }
    }
    catch (SQLException ex)
    {
        log("Unable to validate login", ex);
    }
}

if (validLogin)
{
    session.setAttribute("authenticatedUser", username);
    session.removeAttribute("loginMessage");

    // Load saved cart from database
    try (Connection con = getConnection()) {
        int customerId = 0;
        try (PreparedStatement p = con.prepareStatement("SELECT customerId FROM customer WHERE userid = ?")) {
            p.setString(1, username);
            try (ResultSet rs = p.executeQuery()) {
                if (rs.next()) customerId = rs.getInt("customerId");
            }
        }

        if (customerId > 0) {
            HashMap<String, ArrayList<Object>> productList = new HashMap<>();
            String cartSql = "SELECT i.productId, p.productName, i.price, i.quantity " +
                             "FROM incart i JOIN product p ON i.productId = p.productId WHERE i.orderId = ?";
            try (PreparedStatement pstmt = con.prepareStatement(cartSql)) {
                pstmt.setInt(1, customerId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        ArrayList<Object> product = new ArrayList<>();
                        product.add(rs.getString("productId"));
                        product.add(rs.getString("productName"));
                        product.add(rs.getString("price"));
                        product.add(rs.getInt("quantity"));
                        productList.put(rs.getString("productId"), product);
                    }
                }
            }
            if (!productList.isEmpty()) {
                session.setAttribute("productList", productList);
            }
        }
    } catch (Exception e) { /* ignore cart load errors */ }

    response.sendRedirect("index.jsp");
}
else
{
    session.removeAttribute("authenticatedUser");
    session.setAttribute("loginMessage", "Invalid user ID or password.");
    response.sendRedirect("login.jsp");
}
return;
%>