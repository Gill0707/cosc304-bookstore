<%@ include file="jdbc.jsp" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>PageHouse BookStore - Order List</title>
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
            max-width: 1000px;
            margin: 2rem auto;
            padding: 0 1.2rem;
        }
        table {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0;
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
        }
        th {
            background: #2e7d32;
            color: white;
            padding: 0.9rem 0.7rem;
            text-align: center;
            font-weight: 600;
        }
        td {
            padding: 0.75rem 0.7rem;
            text-align: center;
            border-bottom: 1px solid #e8f5e9;
        }
        /* Stronger separator after each order's product section */
        tr.order-row + tr td {
            border-bottom: 4px solid #a5d6a7;
            padding-bottom: 1.2rem;
        }
        tr.order-row td {
            background: #f8fdf8;
            font-weight: 500;
        }
        .nested-table {
            width: 100%;
            max-width: 380px;
            border-collapse: collapse;
            margin: 0.3rem 0;
        }
        .nested-table th {
            background: #43a047;
            color: white;
            padding: 0.5rem;
            font-size: 0.85rem;
        }
        .nested-table td {
            padding: 0.45rem;
            border-bottom: 1px solid #e0e0e0;
            background: #fafafa;
        }
        .amount {
            font-weight: 600;
            color: #2e7d32;
        }
        .error {
            background: white;
            color: #c62828;
            padding: 1.2rem;
            border-radius: 8px;
            text-align: center;
            font-weight: 600;
        }
    </style>
</head>
<body>
<%@ include file="header.jsp" %>
<header>
        <h1>Order List</h1>
</header>

<div class="container">

<%
NumberFormat currFormat = NumberFormat.getCurrencyInstance();

// Make connection
try {
	Connection con = getConnection();

	String orderQuery = 
		"SELECT O.orderId, O.orderDate, O.customerId, " +
		"C.firstName + ' ' + C.lastName AS customerName, " + 
		"O.totalAmount " + 
		"FROM ordersummary O " + 
		"JOIN customer C ON O.customerId = C.customerId " + 
		"ORDER BY O.orderId";
	
	Statement stmt = con.createStatement();
	ResultSet rst = stmt.executeQuery(orderQuery);

	String productQuery = 
		"SELECT productId, quantity, price " + 
		"FROM orderproduct " + 
		"WHERE orderId = ?";
	
	PreparedStatement pstmt = con.prepareStatement(productQuery);

	out.println("<table>");
    out.println("<tr>");
    out.println("<th>Order Id</th>");
    out.println("<th>Order Date</th>");
    out.println("<th>Customer Id</th>");
    out.println("<th>Customer Name</th>");
    out.println("<th>Total Amount</th>");
    out.println("</tr>");

	while(rst.next()) {
		int orderId = rst.getInt("orderId");

		out.println("<tr class='order-row'>");
        out.println("<td>" + orderId + "</td>");
        out.println("<td>" + rst.getTimestamp("orderDate") + "</td>");
        out.println("<td>" + rst.getInt("customerId") + "</td>");
        out.println("<td>" + rst.getString("customerName") + "</td>");
        out.println("<td class='amount'>" + currFormat.format(rst.getDouble("totalAmount")) + "</td>");
        out.println("</tr>");

		pstmt.setInt(1, orderId);
		ResultSet prodRs = pstmt.executeQuery();

		out.println("<tr>");
		out.println("<td colspan='5'>");

		out.println("<table class='nested-table'>");
        out.println("<tr>");
        out.println("<th>Product Id</th>");
        out.println("<th>Quantity</th>");
        out.println("<th>Price</th>");
        out.println("</tr>");

		while (prodRs.next()) {
            out.println("<tr>");
            out.println("<td>" + prodRs.getInt("productId") + "</td>");
            out.println("<td>" + prodRs.getInt("quantity") + "</td>");
            out.println("<td class='amount'>" + currFormat.format(prodRs.getDouble("price")) + "</td>");
            out.println("</tr>");
        }

		out.println("</table>");
		out.println("</td>");
		out.println("</tr>");

		prodRs.close();
	}
	out.println("</table>");

	pstmt.close();
	rst.close();
	stmt.close();
	con.close();

} catch (SQLException ex) {
	out.println("<div class='error'><b>SQLException:</b> " + ex.getMessage() + "</div>");
}
%>
</div>
</body>
</html>

