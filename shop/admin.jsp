<%@ page import="java.sql.*,java.math.BigDecimal,java.text.NumberFormat,java.util.Locale" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<%@ include file="auth.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Administrator Report</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
        .container { max-width: 800px; margin: 2.5rem auto; padding: 0 1.2rem; }
        .report-box {
            background: white;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            overflow: hidden;
            margin-bottom: 2rem;
            padding: 1.2rem;
        }
        table { width: 100%; border-collapse: collapse; }
        th { background: #2e7d32; color: white; padding: 0.9rem 1rem; text-align: left; font-weight: 600; }
        th.right { text-align: right; }
        td { padding: 0.8rem 1rem; border-bottom: 1px solid #e8f5e9; }
        tr:last-child td { border-bottom: none; }
        tr:hover td { background: #f1f8e9; }
        .sales { font-weight: 600; color: #2e7d32; text-align: right; }
        .error { background: white; color: #c62828; padding: 1.5rem; border-radius: 12px; text-align: center; font-weight: 600; }
        .back-link { display: inline-block; margin-top: 1.5rem; color: #2e7d32; text-decoration: none; font-weight: 600; font-size: 1.05rem; }
        canvas { max-height: 300px; }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>
    <header><h1>Administrator Report</h1></header>
    <div class="container">
        <div class="report-box">
            <h3 style="margin:0 0 1rem;">Daily Sales Chart</h3>
            <canvas id="salesChart"></canvas>
        </div>

<%
NumberFormat currencyFormat = NumberFormat.getCurrencyInstance(Locale.CANADA);
StringBuilder labels = new StringBuilder();
StringBuilder data = new StringBuilder();

String sql = "SELECT CAST(orderDate AS DATE) AS OrderDay, SUM(totalAmount) AS TotalSales " +
             "FROM ordersummary GROUP BY CAST(orderDate AS DATE) ORDER BY OrderDay";

try (Connection con = getConnection();
     PreparedStatement pstmt = con.prepareStatement(sql);
     ResultSet rst = pstmt.executeQuery())
{
    out.println("<div class='report-box'><table>");
    out.println("<tr><th>Order Date</th><th class='right'>Total Sales</th></tr>");

    boolean first = true;
    while (rst.next()) {
        if (!first) {
            labels.append(",");
            data.append(",");
        }
        labels.append("\"").append(rst.getDate("OrderDay")).append("\"");
        data.append(rst.getDouble("TotalSales"));
        first = false;

        out.println("<tr>");
        out.println("<td>" + rst.getDate("OrderDay") + "</td>");
        out.println("<td class='sales'>" + currencyFormat.format(rst.getDouble("TotalSales")) + "</td>");
        out.println("</tr>");
    }
    out.println("</table></div>");
}
catch (SQLException e) {
    out.println("<div class='error'>" + e.getMessage() + "</div>");
}

String labelList = labels.length() > 0 ? labels.toString() : "\"\"";
String dataList = data.length() > 0 ? data.toString() : "0";

out.println("<script>");
out.println("document.addEventListener('DOMContentLoaded', function() {");
out.println("  const ctx = document.getElementById('salesChart').getContext('2d');");
out.println("  new Chart(ctx, {");
out.println("    type: 'bar',");
out.println("    data: {");
out.println("      labels: [" + labelList + "],");
out.println("      datasets: [{");
out.println("        label: 'Total Sales ($)',");
out.println("        data: [" + dataList + "],");
out.println("        backgroundColor: '#2e7d32',");
out.println("        borderColor: '#1b5e20',");
out.println("        borderWidth: 1");
out.println("      }]");
out.println("    },");
out.println("    options: {");
out.println("      responsive: true,");
out.println("      scales: { y: { beginAtZero: true } }");
out.println("    }");
out.println("  });");
out.println("});");
out.println("</script>");
%>
        <p><a href="index.jsp" class="back-link">← Main Page</a></p>
    </div>
</body>
</html>