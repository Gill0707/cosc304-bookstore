<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ include file="jdbc.jsp" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>G & A Grocery - Order Summary</title>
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
            max-width: 860px;
            margin: 2rem auto;
            padding: 0 1.2rem;
        }
        .message-box {
            background: white;
            padding: 1.8rem;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            text-align: center;
            margin-bottom: 1.5rem;
        }
        .success {
            color: #2e7d32;
            font-size: 1.3rem;
            font-weight: 600;
            margin: 0.5rem 0;
        }
        .error {
            color: #c62828;
            font-size: 1.2rem;
            font-weight: 600;
        }
        .order-ref {
            font-size: 1.25rem;
            font-weight: 600;
            color: #2e7d32;
            margin: 0.8rem 0;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            margin: 1.2rem 0;
        }
        th {
            background: #2e7d32;
            color: white;
            padding: 0.9rem 0.7rem;
            text-align: center;
            font-weight: 600;
        }
        td {
            padding: 0.8rem 0.7rem;
            border-bottom: 1px solid #e8f5e9;
            text-align: center;
        }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: #f1f8e9; }
        .total-row td {
            background: #e8f5e9;
            font-weight: 700;
            font-size: 1.05rem;
        }
        .price, .subtotal {
            font-weight: 600;
            color: #2e7d32;
        }
        .actions {
            text-align: center;
            margin-top: 1.5rem;
        }
        .action-btn {
            display: inline-block;
            text-decoration: none;
            padding: 0.85rem 1.5rem;
            border-radius: 8px;
            font-weight: 600;
            background: #2e7d32;
            color: white;
            margin: 0 0.4rem;
        }
        .action-btn:hover {
            background: #1b5e20;
        }
    </style>
</head>
<body>
	<header>
		<h1>Order Summary</h1>
	</header>

	<div class="container">
<% 
// Get customer id
String custId = request.getParameter("customerId");
String password = request.getParameter("password");

@SuppressWarnings({"unchecked"})
HashMap<String, ArrayList<Object>> productList = (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

// Determine if valid customer id was entered
int customerId;

try {
	customerId = Integer.parseInt(custId);
} catch(Exception e) {
out.println("<div class='message-box'><div class='error'>Invalid customer id.</div></div>");	return;
}

// Determine if there are products in the shopping cart
if(productList == null || productList.isEmpty()) {
out.println("<div class='message-box'><div class='error'>Your shopping cart is empty.</div></div>");	return;
}

Connection con = null;

try {
	con = getConnection();

	String sql = "SELECT customerId FROM customer WHERE customerId = ? AND password = ?";
	PreparedStatement pstmt = con.prepareStatement(sql);
	pstmt.setInt(1, customerId);
	pstmt.setString(2, password);

	ResultSet rst = pstmt.executeQuery();

	if(!rst.next()) {
		out.println("<div class='message-box'><div class='error'>Invalid customer id or password.</div></div>");

		rst.close();
		pstmt.close();
		con.close();

		return;
	}

	rst.close();
	pstmt.close();

	sql = 
		"INSERT INTO ordersummary(customerId, orderDate, totalAmount) "
		+ "VALUES (?, GETDATE(), ?)";

	pstmt = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
	pstmt.setInt(1, customerId);
	pstmt.setDouble(2, 0);
	pstmt.executeUpdate();

	ResultSet keys = pstmt.getGeneratedKeys();
	keys.next();
	int orderId = keys.getInt(1);
	keys.close();
	pstmt.close();

	NumberFormat currFormat = NumberFormat.getCurrencyInstance();
	double total = 0;

	out.println("<div class='message-box'>");
    out.println("<div class='order-ref'>Order Reference Number: " + orderId + "</div>");
    out.println("<div class='success'>Order completed successfully.</div>");
    out.println("</div>");
	
	out.println("<table>");
	out.println("<tr>");
	out.println("<th>Product Id</th>");
	out.println("<th>Product Name</th>");
	out.println("<th>Quantity</th>");
	out.println("<th>Price</th>");
	out.println("<th>Subtotal</th>");
	out.println("</tr>");

	Iterator<Map.Entry<String, ArrayList<Object>>> iterator = productList.entrySet().iterator();

	while(iterator.hasNext()) {
		Map.Entry<String, ArrayList<Object>> entry = iterator.next();
		ArrayList<Object>product = (ArrayList<Object>) entry.getValue();
		String productId = (String) product.get(0);
		String productName = (String) product.get(1);
		String price = (String) product.get(2);
		double pr = Double.parseDouble(price);
		int qty = ((Integer) product.get(3)).intValue();
		double subtotal = pr * qty;
		total += subtotal;

		sql = "INSERT INTO orderproduct(orderId, productId, quantity, price) "
		+ "VALUES (?, ?, ?, ?)";

		PreparedStatement prodStmt = con.prepareStatement(sql);

		prodStmt.setInt(1, orderId);
		prodStmt.setInt(2, Integer.parseInt(productId));
		prodStmt.setInt(3, qty);
		prodStmt.setDouble(4, pr);

		prodStmt.executeUpdate();

		prodStmt.close();

		out.println("<tr>");
		out.println("<td>" + productId + "</td>");
		out.println("<td>" + productName + "</td>");
		out.println("<td>" + qty + "</td>");
		 out.println("<td class='price'>" + currFormat.format(pr) + "</td>");
        out.println("<td class='subtotal'>" + currFormat.format(subtotal) + "</td>");
        out.println("</tr>");
	}

	sql =
		"UPDATE ordersummary "
		+ "SET totalAmount = ? "
		+ "WHERE orderId = ?";
	
	pstmt = con.prepareStatement(sql);

	pstmt.setDouble(1, total);
	pstmt.setInt(2, orderId);

	pstmt.executeUpdate();
	pstmt.close();

	out.println("<tr class='total-row'>");
    out.println("<td colspan='4' align='right'><b>Total Amount</b></td>");
    out.println("<td class='subtotal'>" + currFormat.format(total) + "</td>");
    out.println("</tr>");
    out.println("</table>");

    session.removeAttribute("productList");
    con.close();

    out.println("<div class='actions'>");
    out.println("<a href='listprod.jsp' class='action-btn'>Continue Shopping</a>");
    out.println("<a href='listorder.jsp' class='action-btn'>View All Orders</a>");
    out.println("</div>");
} catch(Exception e) {
	out.println("<div class='message-box'><div class='error'>" + e.getMessage() + "</div></div>");}

%>
</BODY>
</HTML>

