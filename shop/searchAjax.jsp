<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%
String name = request.getParameter("q");
if (name == null) name = "";

try (Connection con = getConnection()) {
    String sql = "SELECT productId, productName, productPrice FROM product WHERE productName LIKE ? ORDER BY productName";
    try (PreparedStatement pstmt = con.prepareStatement(sql)) {
        pstmt.setString(1, "%" + name.trim() + "%");
        try (ResultSet rs = pstmt.executeQuery()) {
            NumberFormat curr = NumberFormat.getCurrencyInstance();
            while (rs.next()) {
                int id = rs.getInt("productId");
                String pname = rs.getString("productName");
                double price = rs.getDouble("productPrice");
                String url = "addcart.jsp?id=" + id + "&name=" + URLEncoder.encode(pname, "UTF-8") + "&price=" + price;
                out.println("<div style='padding:0.6rem 0; border-bottom:1px solid #e8f5e9; display:flex; justify-content:space-between; align-items:center;'>");
                out.println("<a href='product.jsp?id=" + id + "' style='color:#1b5e20; text-decoration:none; font-weight:500;'>" + pname + "</a>");
                out.println("<span style='color:#2e7d32; font-weight:600;'>" + curr.format(price) + "</span>");
                out.println("<a href='" + url + "' style='background:#43a047; color:white; padding:0.3rem 0.7rem; border-radius:6px; text-decoration:none; font-size:0.85rem;'>Add</a>");
                out.println("</div>");
            }
        }
    }
} catch (Exception e) {
    out.println("<p>Error searching.</p>");
}
%>