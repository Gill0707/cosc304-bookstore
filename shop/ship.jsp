<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="jdbc.jsp" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PageHouse BookStore - Process Shipment</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(160deg, #f1f8e9 0%, #e8f5e9 40%, #f9fbe7 100%);
            color: #1b5e20;
            min-height: 100vh;
        }
        .container {
            max-width: 720px;
            margin: 2.5rem auto;
            padding: 0 1.2rem;
        }
        .message-box {
            background: white;
            padding: 1.8rem;
            border-radius: 12px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            margin-bottom: 1.5rem;
        }
        .success {
            color: #2e7d32;
            font-weight: 600;
            font-size: 1.15rem;
            margin: 0.5rem 0;
        }
        .error {
            color: #c62828;
            font-weight: 600;
            font-size: 1.15rem;
            margin: 0.5rem 0;
        }
        .detail {
            margin: 0.4rem 0;
            color: #333;
            line-height: 1.5;
        }
        .ref {
            font-size: 1.1rem;
            font-weight: 600;
            color: #2e7d32;
            margin: 0.6rem 0;
        }
        .back-link {
            display: inline-block;
            margin-top: 1rem;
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
<%@ include file="header.jsp" %>
<div class="container">
    <h2 style="margin-top:0; color:#2e7d32;">Process Shipment</h2>

    <div class="message-box">
<%
String orderIdText = request.getParameter("orderId");

// TODO: Validate orderId and check that the order exists.
int orderId;
try {
    orderId = Integer.parseInt(orderIdText);
    if (orderId <= 0)
        throw new Exception();
} catch (Exception e) {
    out.println("<div class='error'>Invalid order ID.</div>");
    out.println("</div><a href='index.jsp' class='back-link'>← Main Page</a></div></body></html>");
    return;
}

try (Connection con = getConnection()) {
    con.setAutoCommit(false);
    
    try {
        String orderCheck = "SELECT orderId FROM ordersummary WHERE orderId = ?";

        try (PreparedStatement pstmt = con.prepareStatement(orderCheck)) {
            pstmt.setInt(1, orderId);

            try (ResultSet rst = pstmt.executeQuery()) {
                if (!rst.next()) {
                    out.println("<div class='error'>Order not found.</div>");
                    con.rollback();
                    out.println("</div><a href='index.jsp' class='back-link'>← Main Page</a></div></body></html>");
                    return;
                }
            }
        }

        String shipmentSql = "INSERT INTO shipment(shipmentDate, warehouseId) VALUES (GETDATE(), 1)";
        int shipmentId;

        try (PreparedStatement pstmt = con.prepareStatement(shipmentSql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.executeUpdate();

            try (ResultSet keys = pstmt.getGeneratedKeys()) {
                keys.next();
                shipmentId = keys.getInt(1);
            }
        }

        out.println("<div class='ref'>Shipment Reference Number: " + shipmentId + "</div>");

        String orderProductsSql = "SELECT productId, quantity FROM orderproduct WHERE orderId = ?";

        try (PreparedStatement orderStmt = con.prepareStatement(orderProductsSql)) {
            orderStmt.setInt(1, orderId);

            try (ResultSet products = orderStmt.executeQuery()) {
                while (products.next()) {
                    int productId = products.getInt("productId");
                    int orderedQty = products.getInt("quantity");

                    String inventorySql = "SELECT quantity FROM productinventory WHERE warehouseId = 1 AND productId = ?";
                    int inventoryQty;

                    try (PreparedStatement invStmt = con.prepareStatement(inventorySql)) {
                        invStmt.setInt(1, productId);

                        try (ResultSet inv = invStmt.executeQuery()) {
                            if (!inv.next()) {
                                throw new Exception("Inventory record not found for product " + productId);
                            }
                            inventoryQty = inv.getInt("quantity");
                        }
                    }

                    if (inventoryQty < orderedQty) {
                        throw new Exception("Insufficient inventory for product " + productId + ". Available: " + inventoryQty + ", Required: " + orderedQty);
                    }

                    int newQty = inventoryQty - orderedQty;

                    String updateSql = "UPDATE productinventory SET quantity = ? WHERE warehouseId = 1 AND productId = ?";

                    try (PreparedStatement updateStmt = con.prepareStatement(updateSql)) {
                        updateStmt.setInt(1, newQty);
                        updateStmt.setInt(2, productId);
                        updateStmt.executeUpdate();
                    }

                    out.println("<p class='detail'>Ordered Product: " + productId 
                        + " &nbsp; Qty: " + orderedQty
                        + " &nbsp; Previous Inventory: " + inventoryQty
                        + " &nbsp; New Inventory: " + newQty + "</p>");
                }
            }
        }

        con.commit();
        out.println("<div class='success'>Shipment processed successfully.</div>");
    }
    catch (Exception e) {
        con.rollback();
        out.println("<div class='error'>Shipment failed.</div>");
        out.println("<p class='detail'>" + escapeHtml(e.getMessage()) + "</p>");
    }
}
catch (Exception e) {
    out.println("<div class='error'>" + escapeHtml(e.getMessage()) + "</div>");
}
%>
    </div>
    <a href="index.jsp" class="back-link">← Main Page</a>
</div>
</body>
</html>