<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
if (userName == null) {
    session.setAttribute("loginMessage", "Please log in to check out.");
    response.sendRedirect("login.jsp");
    return;
}

String firstName = "", lastName = "", address = "", city = "", state = "", postalCode = "", country = "";
int customerId = 0;

try (Connection con = getConnection();
     PreparedStatement pstmt = con.prepareStatement(
         "SELECT customerId, firstName, lastName, address, city, state, postalCode, country "
       + "FROM customer WHERE userid = ?")) {
    pstmt.setString(1, userName);
    try (ResultSet rs = pstmt.executeQuery()) {
        if (rs.next()) {
            customerId = rs.getInt("customerId");
            firstName = escapeHtml(rs.getString("firstName"));
            lastName = escapeHtml(rs.getString("lastName"));
            address = escapeHtml(rs.getString("address"));
            city = escapeHtml(rs.getString("city"));
            state = escapeHtml(rs.getString("state"));
            postalCode = escapeHtml(rs.getString("postalCode"));
            country = escapeHtml(rs.getString("country"));
        }
    }
} catch (Exception e) {
    out.println("Error loading customer: " + e.getMessage());
}
%>
<!DOCTYPE html>
<html>
<head>
<title>Checkout - PageHouse</title>
<style>
body { font-family: system-ui, sans-serif; background: #f1f8e9; padding: 2rem; }
.box { max-width: 560px; margin: 0 auto; background: white; padding: 2rem; border-radius: 12px; }
.section { margin-bottom: 1.5rem; }
label { display: block; margin: 0.4rem 0 0.2rem; font-weight: 600; }
input, select { width: 100%; padding: 0.6rem; border: 1px solid #c8e6c9; border-radius: 6px; }
.btn { width: 100%; padding: 0.9rem; background: #2e7d32; color: white; border: none; border-radius: 8px; font-weight: 600; cursor: pointer; margin-top: 1rem; }
</style>
</head>
<body>
<div class="box">
    <h2>Checkout</h2>
    <p>Signed in as: <b><%= userName %></b></p>

    <div class="section">
        <h3>Shipping Information</h3>
        <p><%= firstName %> <%= lastName %><br>
           <%= address %><br>
           <%= city %>, <%= state %> <%= postalCode %><br>
           <%= country %></p>
        <small>(From your account. Update in Customer Information if needed.)</small>
    </div>

    <form method="post" action="order.jsp">
        <input type="hidden" name="customerId" value="<%= customerId %>">

        <div class="section">
            <h3>Payment Information</h3>
            <label>Card Type</label>
            <select name="paymentType" required>
                <option value="Visa">Visa</option>
                <option value="Mastercard">Mastercard</option>
                <option value="Amex">Amex</option>
            </select>

            <label>Card Number</label>
            <input type="text" name="paymentNumber" maxlength="19" required placeholder="XXXX-XXXX-XXXX-XXXX">

            <label>Expiry Date</label>
            <input type="month" name="paymentExpiry" required>
        </div>

        <button type="submit" class="btn">Place Order</button>
    </form>

    <p style="margin-top:1.5rem;"><a href="showcart.jsp">← Return to Cart</a></p>
</div>
</body>
</html>