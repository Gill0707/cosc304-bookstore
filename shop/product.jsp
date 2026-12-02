<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page import="java.net.URLEncoder,java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>Product Details</title></head>
<body>
<%@ include file="header.jsp" %>
<h2>Product Details</h2>
<%
String productIdText = request.getParameter("id");

// TODO: Validate that "id" identifies a positive integer product ID.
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

// TODO: Use a PreparedStatement with getConnection() to retrieve productName,
//       productPrice, productDesc, productImageURL, and productImage by ID.
// TODO: Show an appropriate message for an invalid or unknown product ID.
// TODO: Display product details, escaping text inserted into HTML.
// TODO: If productImageURL is present, display it with <img src="...">.
// TODO: If a binary productImage exists, display it with an <img> tag whose
//       src is "displayImage.jsp?id=<productId>".
// TODO: Provide an Add to Cart link using the existing Lab 7 URL parameters:
//       addcart.jsp?id=<id>&name=<URL-encoded name>&price=<price>
//       URLEncoder.encode(name, StandardCharsets.UTF_8) is available above.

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
      out.println("<img src='"
            + escapeHtml(productImageURL)
            + "' width='300'><br><br>");
   }

   if (productImage != null)
    {
        out.println(
            "<img src='displayImage.jsp?id="
            + productId
            + "' width='300'><br><br>");
    }

    String addCartURL = "addcart.jsp?id="
        + productId + "&name="
        + URLEncoder.encode(productName, "UTF-8")
        + "&price=" + productPrice;

    out.println("<p>");
    out.println("<a href='" + addCartURL + "'>Add to Cart</a>");
    out.println("</p>");

    rst.close();
    pstmt.close();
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
