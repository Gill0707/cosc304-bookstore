<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%
String userName = (String) session.getAttribute("authenticatedUser");
if (userName == null) {
    response.sendRedirect("login.jsp");
    return;
}

String message = "Inventory updated successfully.";

try (Connection con = getConnection()) {
    con.setAutoCommit(false);

    // Get all product IDs that have inventory
    try (Statement stmt = con.createStatement();
         ResultSet rs = stmt.executeQuery("SELECT productId FROM productinventory")) {

        while (rs.next()) {
            int productId = rs.getInt("productId");
            String paramName = "qty_" + productId;
            String newQtyStr = request.getParameter(paramName);

            if (newQtyStr != null && !newQtyStr.isEmpty()) {
                try {
                    int newQty = Integer.parseInt(newQtyStr);
                    if (newQty < 0) newQty = 0;

                    String sql = "UPDATE productinventory SET quantity = ? WHERE productId = ? AND warehouseId = 1";
                    try (PreparedStatement pstmt = con.prepareStatement(sql)) {
                        pstmt.setInt(1, newQty);
                        pstmt.setInt(2, productId);
                        pstmt.executeUpdate();
                    }
                } catch (NumberFormatException ignored) {}
            }
        }
    }
    con.commit();
} catch (Exception e) {
    message = "Error updating inventory: " + e.getMessage();
}

response.sendRedirect("inventory.jsp?msg=" + java.net.URLEncoder.encode(message, "UTF-8"));
%>