<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="auth.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Administrator Report</title>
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
            max-width: 640px;
            margin: 2.5rem auto;
            padding: 0 1.2rem;
        }
        .report-box {
            background: white;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            overflow: hidden;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th {
            background: #2e7d32;
            color: white;
            padding: 0.9rem 1rem;
            text-align: left;
            font-weight: 600;
        }
        th.right {
            text-align: right;
        }
        td {
            padding: 0.8rem 1rem;
            border-bottom: 1px solid #e8f5e9;
        }
        tr:last-child td {
            border-bottom: none;
        }
        tr:hover td {
            background: #f1f8e9;
        }
        .sales {
            font-weight: 600;
            color: #2e7d32;
            text-align: right;
        }
        .error {
            background: white;
            color: #c62828;
            padding: 1.5rem;
            border-radius: 12px;
            text-align: center;
            font-weight: 600;
        }
        .back-link {
            display: inline-block;
            margin-top: 1.5rem;
            color: #2e7d32;
            text-decoration: none;
            font-weight: 600;
            font-size: 1.05rem;
        }
        .back-link:hover {
            text-decoration: underline;
        }
    </style></head>
<body>
 <header>
        <h1>Administrator Report</h1>
    </header>

<div class="container">
<%
// TODO: Use getConnection() and a SQL query to show total sales for each day.
//       Group orders by the date portion of orderDate and sum totalAmount.
//       Display the results in an HTML table.
//       Use try-with-resources for the connection, statement, and result set.

NumberFormat currencyFormat = NumberFormat.getCurrencyInstance(Locale.CANADA);

String sql = "SELECT CAST(orderDate AS DATE) AS OrderDay, "
  + "SUM(totalAmount) AS TotalSales "
  + "FROM ordersummary "
  + "GROUP BY CAST(orderDate AS DATE) "
  + "ORDER BY OrderDay";

try (Connection con = getConnection();
     PreparedStatement pstmt =
        con.prepareStatement(sql);
     ResultSet rst =
        pstmt.executeQuery())
{
    out.println("<div class='report-box'><table>");

     out.println("<tr>");
out.println("<th>Order Date</th>");
out.println("<th class='right'>Total Sales</th>");
out.println("</tr>");

    while (rst.next())
    {
        out.println("<tr>");

        out.println("<td>"
            + rst.getDate("OrderDay")
            + "</td>");

        out.println("<td class='sales'>"
            + currencyFormat.format(
                rst.getDouble("TotalSales"))
            + "</td>");

        out.println("</tr>");
    }
    out.println("</table></div>");
}
catch (SQLException e)
{
    out.println("<div class='error'>" + e.getMessage() + "</div>");
}
%>
        <p><a href="index.jsp" class="back-link">← Main Page</a></p>
    </div>
</body>
</html>
