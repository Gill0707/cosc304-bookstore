<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>G & A Grocery</title>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
    * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%);
            color: #1b5e20;
            min-height: 100vh;
        }
        header {
            background: #2e7d32;
            color: white;
            text-align: center;
            padding: 1.8rem 1rem;
            box-shadow: 0 4px 12px rgba(0,0,0,0.12);
        }
        header h1 {
            margin: 0;
            font-size: 1.9rem;
            font-weight: 600;
        }
        .container {
            max-width: 900px;
            margin: 2rem auto;
            padding: 0 1.2rem;
        }
        .search-box {
            background: white;
            padding: 1.4rem;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(46,125,50,0.1);
            margin-bottom: 2rem;
        }
        .search-box form {
            display: flex;
            flex-wrap: wrap;
            gap: 0.6rem;
            align-items: center;
        }
        .search-box input[type="text"] {
            flex: 1;
            min-width: 220px;
            padding: 0.7rem 1rem;
            border: 2px solid #c8e6c9;
            border-radius: 8px;
            font-size: 1rem;
        }
        .search-box input[type="text"]:focus {
            outline: none;
            border-color: #43a047;
        }
        .search-box input[type="submit"],
        .search-box input[type="reset"] {
            padding: 0.7rem 1.2rem;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            background: #2e7d32;
            color: white;
        }
        .search-box input[type="reset"] {
            background: #757575;
        }
        .search-box input[type="submit"]:hover,
        .search-box input[type="reset"]:hover {
            opacity: 0.9;
        }
        .hint {
            color: #666;
            font-size: 0.9rem;
            margin-left: 0.3rem;
        }
        h2 {
            margin: 1.5rem 0 1rem;
            color: #2e7d32;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
        }
        th {
            background: #2e7d32;
            color: white;
            padding: 0.9rem 1rem;
            text-align: left;
            font-weight: 600;
        }
        td {
            padding: 0.85rem 1rem;
            border-bottom: 1px solid #e8f5e9;
        }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: #f1f8e9; }
        .add-btn {
            display: inline-block;
            background: #43a047;
            color: white !important;
            text-decoration: none;
            padding: 0.45rem 0.9rem;
            border-radius: 6px;
            font-size: 0.9rem;
            font-weight: 600;
            white-space: nowrap;
        }
        .add-btn:hover {
            background: #2e7d32;
        }
        .product-link {
            color: #1b5e20;
            text-decoration: none;
            font-weight: 500;
        }
        .product-link:hover {
            text-decoration: underline;
            color: #2e7d32;
        }
        .price {
            font-weight: 600;
            color: #2e7d32;
            white-space: nowrap;
        }
</style>
</head>
<body>
    <header>
        <h1>Search for the products you want to buy:</h1>
    </header>

    <div class="container">
        <div class="search-box">
            <form method="get" action="listprod.jsp">
                <input type="text" name="productName" size="50"
                placeholder="Seach product name...">
                <input type="submit" value="Submit">
                <input type="reset" value="Reset"> 
                <span class="hint">(Leave blank for all products)</span>
           </form>
        </div>

<% // Get product name to search for
String name = request.getParameter("productName");
		
// Variable name now contains the search string the user entered
// Use it to build a query and print out the resultset.  Make sure to use PreparedStatement!

Connection con = null;
PreparedStatement pstmt = null;
ResultSet rst = null;

try {
    // Make the connection
    con = getConnection();

    String sql;
    
    if (name == null || name.trim().isEmpty()) {
        sql = "SELECT productId, productName, productPrice "
            + "FROM product";

        pstmt = con.prepareStatement(sql);
        out.println("<h2>All Products</h2>");
    } else {
        sql = "SELECT productId, productName, productPrice "
            + "FROM product "
            + "WHERE productName LIKE ?";
        
        pstmt = con.prepareStatement(sql);
        pstmt.setString(1, "%" + name + "%");

        out.println("<h2>Products matching '" + name + "'</h2>");
    }

    rst = pstmt.executeQuery();

    NumberFormat currFormat = NumberFormat.getCurrencyInstance();

    out.println("<table>");
    out.println("<tr>");
    out.println("<th></th>");
    out.println("<th>Product Name</th>");
    out.println("<th>Price</th>");
    out.println("</tr>");

    while(rst.next()) {
        int productId = rst.getInt("productId");
        String productName = rst.getString("productName");
        double productPrice = rst.getDouble("productPrice");

        String url = "addcart.jsp?id=" + productId + "&name=" +
            URLEncoder.encode(productName, "UTF-8") +
            "&price=" + productPrice;

        out.println("<tr>");
        
        out.println("<td>");
        out.println("<a href='" + url + "' class='add-btn'>");
        out.println("Add to Cart");
        out.println("</a>");
        out.println("</td>");

        out.println("<td>");
        out.println("<a href='product.jsp?id=" + productId + "' class='product-link'>");
        out.println(productName);
        out.println("</a>");
        out.println("</td>");

        out.println("<td class='price'>");
        out.println(currFormat.format(productPrice));
        out.println("</td>");

        out.println("</tr>");
    }

    out.println("</table>");

    rst.close();
    pstmt.close();
    con.close();
}
catch(Exception e) {
    out.println("<p style='color:red;'>" + e + "</p>");
}
%>
</div>
</body>
</html>