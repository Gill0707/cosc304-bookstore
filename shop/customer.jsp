<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Information</title>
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
        .info-box {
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
            padding: 0.85rem 1rem;
            text-align: left;
            font-weight: 600;
            width: 38%;
        }
        td {
            padding: 0.85rem 1rem;
            border-bottom: 1px solid #e8f5e9;
            background: #fafafa;
        }
        tr:last-child td {
            border-bottom: none;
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
        <h1>Customer Information</h1>
</header>

<div class="container">
<%
String userName = (String) session.getAttribute("authenticatedUser");

try (Connection con = getConnection())
{
    String sql =
        "SELECT customerId, firstName, lastName, "
      + "email, phonenum, address, city, "
      + "state, postalCode, country "
      + "FROM customer "
      + "WHERE userid = ?";

    try (PreparedStatement pstmt =
            con.prepareStatement(sql))
    {
        pstmt.setString(1, userName);

        try (ResultSet rst =
                pstmt.executeQuery())
        {
            if (!rst.next())
            {
                out.println("<div class='error'>Customer information not found.</div>");
            }
            else
            {
                out.println("<div class='info-box'><table>");

                out.println("<tr><th>Customer ID</th><td>"
                    + rst.getInt("customerId")
                    + "</td></tr>");

                out.println("<tr><th>First Name</th><td>"
                    + escapeHtml(rst.getString("firstName"))
                    + "</td></tr>");

                out.println("<tr><th>Last Name</th><td>"
                    + escapeHtml(rst.getString("lastName"))
                    + "</td></tr>");

                out.println("<tr><th>Email</th><td>"
                    + escapeHtml(rst.getString("email"))
                    + "</td></tr>");

                out.println("<tr><th>Phone</th><td>"
                    + escapeHtml(rst.getString("phonenum"))
                    + "</td></tr>");

                out.println("<tr><th>Address</th><td>"
                    + escapeHtml(rst.getString("address"))
                    + "</td></tr>");

                out.println("<tr><th>City</th><td>"
                    + escapeHtml(rst.getString("city"))
                    + "</td></tr>");

                out.println("<tr><th>State</th><td>"
                    + escapeHtml(rst.getString("state"))
                    + "</td></tr>");

                out.println("<tr><th>Postal Code</th><td>"
                    + escapeHtml(rst.getString("postalCode"))
                    + "</td></tr>");

                out.println("<tr><th>Country</th><td>"
                    + escapeHtml(rst.getString("country"))
                    + "</td></tr>");

                out.println("</table></div>");
            }
        }
    }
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
