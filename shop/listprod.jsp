<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PageHouse - Products</title>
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
        header h1 { margin: 0; font-size: 1.9rem; font-weight: 600; }
        .container { max-width: 1000px; margin: 2rem auto; padding: 0 1.2rem; }
        .search-box {
            background: white;
            padding: 1.4rem;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(46,125,50,0.1);
            margin-bottom: 2rem;
        }
        .filters {
            display: flex;
            flex-wrap: wrap;
            gap: 0.6rem;
            margin-top: 0.8rem;
            align-items: center;
        }
        .filters select {
            padding: 0.7rem 1rem;
            border: 2px solid #c8e6c9;
            border-radius: 8px;
            font-size: 1rem;
            min-width: 160px;
        }
        #liveSearch {
            width: 100%;
            padding: 0.7rem 1rem;
            border: 2px solid #c8e6c9;
            border-radius: 8px;
            font-size: 1rem;
        }
        .btn {
            padding: 0.7rem 1.2rem;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            background: #2e7d32;
            color: white;
        }
        .btn-reset {
            background: #757575;
            text-decoration: none;
            display: inline-block;
            font-size: 0.85rem;
        }
        .btn:hover, .btn-reset:hover { opacity: 0.9; }
        h2 { margin: 1.5rem 0 1rem; color: #2e7d32; }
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
        }
        .add-btn:hover { background: #2e7d32; }
        .product-link {
            color: #1b5e20;
            text-decoration: none;
            font-weight: 500;
        }
        .product-link:hover { text-decoration: underline; color: #2e7d32; }
        .price { font-weight: 600; color: #2e7d32; }
        #liveResults { margin-top: 1rem; }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>

    <div class="container">
        <div class="search-box">
            <!-- Live AJAX Search -->
            <input type="text" id="liveSearch" placeholder="Type to search books instantly...">

            <!-- Category + Sort Filters with Search / Reset -->
            <form method="get" action="listprod.jsp" class="filters">
                <select name="category">
                    <option value="">All Categories</option>
                    <%
                    try (Connection conCat = getConnection();
                         Statement stmtCat = conCat.createStatement();
                         ResultSet rsCat = stmtCat.executeQuery("SELECT categoryId, categoryName FROM category ORDER BY categoryName")) {
                        String selectedCat = request.getParameter("category");
                        while (rsCat.next()) {
                            String catId = rsCat.getString("categoryId");
                            String selected = (selectedCat != null && catId.equals(selectedCat)) ? "selected" : "";
                            out.println("<option value='" + catId + "' " + selected + ">" 
                                + rsCat.getString("categoryName") + "</option>");
                        }
                    } catch (Exception e) { /* ignore */ }
                    %>
                </select>

                <select name="sort">
                    <option value="">Sort by</option>
                    <option value="name" <%= "name".equals(request.getParameter("sort")) ? "selected" : "" %>>Name (A-Z)</option>
                    <option value="price_asc" <%= "price_asc".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: Low to High</option>
                    <option value="price_desc" <%= "price_desc".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: High to Low</option>
                </select>

                <button type="submit" class="btn">Search</button>
                <a href="listprod.jsp" class="btn btn-reset">Reset</a>
            </form>

            <div id="liveResults"></div>
        </div>

        <div id="fullResults">
<%
String name = request.getParameter("productName");
String category = request.getParameter("category");
String sort = request.getParameter("sort");

Connection con = null;
PreparedStatement pstmt = null;
ResultSet rst = null;

try {
    con = getConnection();

    StringBuilder sql = new StringBuilder(
        "SELECT p.productId, p.productName, p.productPrice, c.categoryName " +
        "FROM product p JOIN category c ON p.categoryId = c.categoryId WHERE 1=1"
    );

    if (name != null && !name.trim().isEmpty()) {
        sql.append(" AND p.productName LIKE ?");
    }
    if (category != null && !category.isEmpty()) {
        sql.append(" AND p.categoryId = ?");
    }

    if ("name".equals(sort)) {
        sql.append(" ORDER BY p.productName");
    } else if ("price_asc".equals(sort)) {
        sql.append(" ORDER BY p.productPrice ASC");
    } else if ("price_desc".equals(sort)) {
        sql.append(" ORDER BY p.productPrice DESC");
    } else {
        sql.append(" ORDER BY p.productId");
    }

    pstmt = con.prepareStatement(sql.toString());

    int paramIndex = 1;
    if (name != null && !name.trim().isEmpty()) {
        pstmt.setString(paramIndex++, "%" + name.trim() + "%");
    }
    if (category != null && !category.isEmpty()) {
        pstmt.setInt(paramIndex++, Integer.parseInt(category));
    }

    rst = pstmt.executeQuery();
    NumberFormat currFormat = NumberFormat.getCurrencyInstance();

    out.println("<h2>Books</h2>");
    out.println("<table>");
    out.println("<tr><th></th><th>Title</th><th>Category</th><th>Price</th></tr>");

    while (rst.next()) {
        int productId = rst.getInt("productId");
        String productName = rst.getString("productName");
        double productPrice = rst.getDouble("productPrice");
        String categoryName = rst.getString("categoryName");

        String url = "addcart.jsp?id=" + productId + "&name=" +
            URLEncoder.encode(productName, "UTF-8") + "&price=" + productPrice;

        out.println("<tr>");
        out.println("<td><a href='" + url + "' class='add-btn'>Add to Cart</a></td>");
        out.println("<td><a href='product.jsp?id=" + productId + "' class='product-link'>" + productName + "</a></td>");
        out.println("<td>" + categoryName + "</td>");
        out.println("<td class='price'>" + currFormat.format(productPrice) + "</td>");
        out.println("</tr>");
    }
    out.println("</table>");

} catch (Exception e) {
    out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
} finally {
    if (rst != null) try { rst.close(); } catch (Exception e) {}
    if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
    if (con != null) try { con.close(); } catch (Exception e) {}
}
%>
        </div>
    </div>

    <script>
    const liveSearch = document.getElementById("liveSearch");
    const liveResults = document.getElementById("liveResults");
    const fullResults = document.getElementById("fullResults");

    liveSearch.addEventListener("input", function() {
        const query = this.value.trim();
        if (query.length < 1) {
            liveResults.innerHTML = "";
            fullResults.style.display = "block";
            return;
        }
        fullResults.style.display = "none";
        fetch("searchAjax.jsp?q=" + encodeURIComponent(query))
            .then(r => r.text())
            .then(html => {
                liveResults.innerHTML = html || "<p style='color:#666;'>No matching books found.</p>";
            })
            .catch(() => {
                liveResults.innerHTML = "<p style='color:red;'>Search failed.</p>";
            });
    });
    </script>
</body>
</html>