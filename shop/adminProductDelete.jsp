<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%
String id = request.getParameter("id");
if (id != null) {
    try (Connection con = getConnection()) {
        con.setAutoCommit(false);

        try {
            int productId = Integer.parseInt(id);

            // Delete from related tables first
            try (PreparedStatement pstmt = con.prepareStatement(
                    "DELETE FROM orderproduct WHERE productId = ?")) {
                pstmt.setInt(1, productId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = con.prepareStatement(
                    "DELETE FROM productinventory WHERE productId = ?")) {
                pstmt.setInt(1, productId);
                pstmt.executeUpdate();
            }

            // Add more related tables here if needed (e.g. review, incart)
            // try (PreparedStatement pstmt = con.prepareStatement(
            //         "DELETE FROM review WHERE productId = ?")) {
            //     pstmt.setInt(1, productId);
            //     pstmt.executeUpdate();
            // }

            // Now delete the product
            try (PreparedStatement pstmt = con.prepareStatement(
                    "DELETE FROM product WHERE productId = ?")) {
                pstmt.setInt(1, productId);
                pstmt.executeUpdate();
            }

            con.commit();
        } catch (Exception e) {
            con.rollback();
            // Optional: you can log or show the error
            // out.println(e.getMessage());
        }
    }
}
response.sendRedirect("adminProducts.jsp");
%>