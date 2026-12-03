<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
// Escape values before displaying them in HTML. Cart values may come from URL parameters.
private String escapeHtml(Object value)
{
    if (value == null)
        return "";

    return value.toString()
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\"", "&quot;")
        .replace("'", "&#39;");
}
%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>PageHouse Shopping Cart</title>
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
            max-width: 960px;
            margin: 2rem auto;
            padding: 0 1.2rem;
        }
        .empty-cart {
            background: white;
            padding: 2.5rem;
            border-radius: 12px;
            text-align: center;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
        }
        .empty-cart h1 {
            margin: 0 0 1rem;
            color: #2e7d32;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            margin-bottom: 1.5rem;
        }
        th {
            background: #2e7d32;
            color: white;
            padding: 0.9rem 0.7rem;
            text-align: center;
            font-weight: 600;
            font-size: 0.95rem;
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
        .qty-controls a {
            display: inline-block;
            background: #43a047;
            color: white !important;
            text-decoration: none;
            width: 28px;
            height: 28px;
            line-height: 28px;
            border-radius: 6px;
            font-weight: bold;
            margin: 0 2px;
        }
        .qty-controls a:hover {
            background: #2e7d32;
        }
        .remove-btn {
            display: inline-block;
            background: #e53935;
            color: white !important;
            text-decoration: none;
            padding: 0.35rem 0.7rem;
            border-radius: 6px;
            font-size: 0.85rem;
            font-weight: 600;
        }
        .remove-btn:hover {
            background: #c62828;
        }
        .price, .subtotal {
            font-weight: 600;
            color: #2e7d32;
        }
        .actions {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
            margin-top: 1.5rem;
        }
        .action-btn {
            display: inline-block;
            text-decoration: none;
            padding: 0.9rem 1.6rem;
            border-radius: 10px;
            font-weight: 600;
            font-size: 1.05rem;
            text-align: center;
        }
        .checkout-btn {
            background: #2e7d32;
            color: white;
        }
        .checkout-btn:hover {
            background: #1b5e20;
        }
        .continue-btn {
            background: white;
            color: #2e7d32;
            border: 2px solid #2e7d32;
        }
        .continue-btn:hover {
            background: #f1f8e9;
        }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>
<header>
    <h1>Your shopping cart</h1>
</header>

<div class="container">
<%
// Get the current list of products
@SuppressWarnings({"unchecked"})
HashMap<String, ArrayList<Object>> productList = (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

if (productList == null || productList.isEmpty())
{
    out.println("<div class='empty-cart'><h1>Your shopping cart is empty!</h1></div>");
}
else
{
	NumberFormat currFormat = NumberFormat.getCurrencyInstance();

	out.print("<table border='1'><tr>");
	out.print("<th>Product Id</th>");
	out.print("<th>Product Name</th>");
	out.print("<th>Quantity</th>");
	out.print("<th>Update Qty</th>");
	out.print("<th>Remove</th>");
	out.print("<th>Price</th>");
	out.print("<th>Subtotal</th>");
	out.println("</tr>");

	double total = 0;
	Iterator<Map.Entry<String, ArrayList<Object>>> iterator = productList.entrySet().iterator();
	while (iterator.hasNext()) {
		Map.Entry<String, ArrayList<Object>> entry = iterator.next();
		ArrayList<Object> product = (ArrayList<Object>) entry.getValue();
		String productId = product.get(0).toString();
		if (product.size() < 4)
		{
			out.println("<tr><td colspan='7'>Expected product with four entries. Got: " + escapeHtml(product) + "</td></tr>");
			continue;
		}
		
		out.print("<tr><td>"+escapeHtml(product.get(0))+"</td>");
		out.print("<td>"+escapeHtml(product.get(1))+"</td>");

		out.print("<td>"
        + escapeHtml(product.get(3))
        + "</td>");

		out.print("<td class='qty-controls'>");

		out.print("<a href='addcart.jsp?id="
				+ productId
				+ "&action=decrease'>-</a>");

		out.print("<a href='addcart.jsp?id="
				+ productId
				+ "&action=increase'>+</a>");

		out.print("</td>");

		out.print("<td>");

		out.print("<a href='addcart.jsp?id="
				+ productId
				+ "&action=remove' class='remove-btn'>Remove</a>");

		out.print("</td>");
		Object price = product.get(2);
		Object itemqty = product.get(3);
		double pr = 0;
		int qty = 0;
		
		try
		{
			pr = Double.parseDouble(price.toString());
		}
		catch (Exception e)
		{
			out.println("<td colspan='2'>Invalid price for product: "+escapeHtml(product.get(0))+" price: "+escapeHtml(price) + "</td>");
			continue;
		}
		try
		{
			qty = Integer.parseInt(itemqty.toString());
		}
		catch (Exception e)
		{
			out.println("<td colspan='2'>Invalid quantity for product: " + escapeHtml(product.get(0)) + " quantity: " + escapeHtml(itemqty) + "</td>");
			continue;
		}		

		out.print("<td class='price'>"+currFormat.format(pr)+"</td>");
		out.print("<td class='subTotal'>"+currFormat.format(pr * qty) + "</td></tr>");		
		total = total + pr * qty;
	}

	out.println("<tr class='total-row'><td colspan=\"6\" align='right'><b>Order Total</b></td>"
			+"<td class='subTotal'>"+currFormat.format(total)+"</td></tr>");
	out.println("</table>");

	 out.println("<div class='actions'>");
    out.println("<a href='checkout.jsp' class='action-btn checkout-btn'>Check Out</a>");
    out.println("<a href='listprod.jsp' class='action-btn continue-btn'>Continue Shopping</a>");
    out.println("</div>");
}
%>
</div>
</body>
</html> 

