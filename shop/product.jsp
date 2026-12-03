<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page import="java.net.URLEncoder,java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Product Details</title>
    <style>
        body { font-family: 'Segoe UI', system-ui, sans-serif; margin: 20px; color: #1b5e20; }
        h2, h3 { color: #2e7d32; }
        .review-box {
            background: #f9fbe7;
            border: 1px solid #c8e6c9;
            border-radius: 8px;
            padding: 1rem;
            margin: 0.6rem 0;
        }
        .review-rating { font-weight: bold; color: #2e7d32; }
        .write-review {
            display: inline-block;
            margin-top: 1rem;
            background: #2e7d32;
            color: white;
            padding: 0.6rem 1.2rem;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
        }
        .write-review:hover { background: #1b5e20; }
    </style>
</head>
<body>
<%@ include file="header.jsp" %>
<h2>Product Details</h2>
<%
String productIdText = request.getParameter("id");

int productId = 0;
try {
   productId = Integer.parseInt(productIdText);
   if (productId <= 0) {
      throw new Exception();
   }
} catch (Exception e) {
   out.println("<p>Invalid product ID.</p>");
   return;
}

try {
   Connection con = getConnection();

   String sql = "SELECT productId, productName, productPrice, productDesc, productImageURL, productImage FROM product WHERE productId = ?";

   PreparedStatement pstmt = con.prepareStatement(sql);
   pstmt.setInt(1, productId);
   ResultSet rst = pstmt.executeQuery();

   if(!rst.next()) {
      out.println("<p>Product not found.</p>");
      rst.close();
      pstmt.close();
      con.close();
      return;
   }

   String productName = rst.getString("productName");
   BigDecimal productPrice = rst.getBigDecimal("productPrice");
   String productDesc = rst.getString("productDesc");
   String productImageURL = rst.getString("productImageURL");
   byte[] productImage = rst.getBytes("productImage");
   NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(Locale.CANADA);

   out.println("<h3>" + escapeHtml(productName) + "</h3>");
   out.println("<p><b>Price:</b> " + currencyFormatter.format(productPrice) + "</p>");
   out.println("<p><b>Description:</b><br>" + escapeHtml(productDesc) + "</p>");

   if(productImageURL != null && !productImageURL.trim().isEmpty()) {
      out.println("<img src='" + escapeHtml(productImageURL) + "' width='300'><br><br>");
   }

   if (productImage != null) {
        out.println("<img src='displayImage.jsp?id=" + productId + "' width='300'><br><br>");
   }

    String addCartURL = "addcart.jsp?id=" + productId + "&name=" +
        URLEncoder.encode(productName, "UTF-8") + "&price=" + productPrice;

    out.println("<p><a href='" + addCartURL + "'>Add to Cart</a></p>");

    rst.close();
    pstmt.close();

        // ========== REVIEWS SECTION ==========
    out.println("<h3>Customer Reviews</h3>");

    String reviewSql = "SELECT r.reviewRating, r.reviewComment, r.reviewDate, c.firstName, c.lastName " +
                       "FROM review r JOIN customer c ON r.customerId = c.customerId " +
                       "WHERE r.productId = ? ORDER BY r.reviewDate DESC";

    try (PreparedStatement reviewStmt = con.prepareStatement(reviewSql)) {
        reviewStmt.setInt(1, productId);
        try (ResultSet reviewRs = reviewStmt.executeQuery()) {
            boolean hasReviews = false;
            while (reviewRs.next()) {
                hasReviews = true;
                out.println("<div class='review-box'>");
                out.println("<span class='review-rating'>" + reviewRs.getInt("reviewRating") + "/5</span> ");
                out.println("by " + escapeHtml(reviewRs.getString("firstName")) + " " + escapeHtml(reviewRs.getString("lastName")));
                out.println("<small> (" + reviewRs.getTimestamp("reviewDate") + ")</small>");
                out.println("<p>" + escapeHtml(reviewRs.getString("reviewComment")) + "</p>");
                out.println("</div>");
            }
            if (!hasReviews) {
                out.println("<p>No reviews yet. Be the first to review this book!</p>");
            }
        }
    }

    if (session.getAttribute("authenticatedUser") != null) {
        out.println("<a href='review.jsp?productId=" + productId + "' class='write-review'>Write a Review</a>");
    } else {
        out.println("<p><a href='login.jsp'>Log in</a> to write a review.</p>");
    }

    // ========== RECOMMENDATIONS SECTION ==========
    out.println("<h3>You Might Also Like</h3>");
    out.println("<div style='display:flex; flex-wrap:wrap; gap:1rem; margin:1rem 0;'>");

    String recSql = "SELECT TOP 4 p.productId, p.productName, p.productPrice, p.productImageURL " +
                    "FROM product p " +
                    "WHERE p.categoryId = (SELECT categoryId FROM product WHERE productId = ?) " +
                    "AND p.productId != ? " +
                    "ORDER BY NEWID()";

    try (PreparedStatement recStmt = con.prepareStatement(recSql)) {
        recStmt.setInt(1, productId);
        recStmt.setInt(2, productId);
        try (ResultSet recRs = recStmt.executeQuery()) {
            boolean hasRecs = false;
            while (recRs.next()) {
                hasRecs = true;
                String recName = recRs.getString("productName");
                String recImg = recRs.getString("productImageURL");
                double recPrice = recRs.getDouble("productPrice");
                int recId = recRs.getInt("productId");

                out.println("<div style='width:160px; background:white; border-radius:8px; padding:0.8rem; box-shadow:0 2px 6px rgba(0,0,0,0.08); text-align:center;'>");
                if (recImg != null && !recImg.isEmpty()) {
                    out.println("<img src='" + escapeHtml(recImg) + "' width='120' style='border-radius:4px;'><br>");
                }
                out.println("<a href='product.jsp?id=" + recId + "' style='color:#1b5e20; font-weight:600; text-decoration:none;'>" + escapeHtml(recName) + "</a><br>");
                out.println("<span style='color:#2e7d32; font-weight:600;'>" + NumberFormat.getCurrencyInstance().format(recPrice) + "</span>");
                out.println("</div>");
            }
            if (!hasRecs) {
                out.println("<p>No other recommendations in this category yet.</p>");
            }
        }
    }
    out.println("</div>");

    con.close();
}
catch (Exception e)
{
    out.println(e);
}
%>
<p><a href="listprod.jsp">Continue Shopping</a> |
   <a href="index.jsp">Main Page</a></p>
</body>
</html>