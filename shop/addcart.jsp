<%@ page import="java.util.HashMap, java.util.ArrayList" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>
<%
    // For this lab, we accept the product name and price from the request.
    // In a real web store, the server should use the product ID to retrieve
    // and verify the name and price from the database, since users can modify URL parameters.
    // Get product information from request
    String id = request.getParameter("id");
    String name = request.getParameter("name");
    String price = request.getParameter("price");
    String action = request.getParameter("action");

    if (id == null || id.isBlank())
    {
        response.sendError(400, "Missing product information.");
        return;
    }

    // Get the current shopping cart from the session
    @SuppressWarnings("unchecked")
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

    if (productList == null)
        productList = new HashMap<>();
    
    // Remove item
    if ("remove".equals(action))
    {
        productList.remove(id);
        session.setAttribute("productList", productList);
        saveCartToDatabase(session, productList);
        response.sendRedirect("showcart.jsp");
        return;
    }

    // Increase quantity
    if ("increase".equals(action))
    {
        if (productList.containsKey(id))
        {
            ArrayList<Object> product = productList.get(id);
            int quantity = (Integer) product.get(3);
            product.set(3, quantity + 1);
        }
        session.setAttribute("productList", productList);
        saveCartToDatabase(session, productList);
        response.sendRedirect("showcart.jsp");
        return;
    }

    // Decrease quantity
    if ("decrease".equals(action))
    {
        if (productList.containsKey(id))
        {
            ArrayList<Object> product = productList.get(id);
            int quantity = (Integer) product.get(3);
            if (quantity <= 1)
                productList.remove(id);
            else
                product.set(3, quantity - 1);
        }
        session.setAttribute("productList", productList);
        saveCartToDatabase(session, productList);
        response.sendRedirect("showcart.jsp");
        return;
    }

    // Add item (or increase quantity)
    if (productList.containsKey(id))
    {
        ArrayList<Object> product = productList.get(id);
        int quantity = (Integer) product.get(3);
        product.set(3, quantity + 1);
    }
    else
    {
        ArrayList<Object> product = new ArrayList<>();
        product.add(id);
        product.add(name);
        product.add(price);
        product.add(1);
        productList.put(id, product);
    }

    session.setAttribute("productList", productList);
    saveCartToDatabase(session, productList);
    response.sendRedirect("showcart.jsp");
%>

<%!
// Helper method to save cart to database for logged-in users
private void saveCartToDatabase(HttpSession session, HashMap<String, ArrayList<Object>> productList) {
    String user = (String) session.getAttribute("authenticatedUser");
    if (user == null) return;

    try (Connection con = getConnection()) {
        int customerId = 0;
        try (PreparedStatement p = con.prepareStatement("SELECT customerId FROM customer WHERE userid = ?")) {
            p.setString(1, user);
            try (ResultSet rs = p.executeQuery()) {
                if (rs.next()) customerId = rs.getInt("customerId");
            }
        }
        if (customerId <= 0) return;

        // Clear old cart
        try (PreparedStatement del = con.prepareStatement("DELETE FROM incart WHERE orderId = ?")) {
            del.setInt(1, customerId);
            del.executeUpdate();
        }

        // Save current cart
        if (productList != null) {
            for (ArrayList<Object> product : productList.values()) {
                String insert = "INSERT INTO incart (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
                try (PreparedStatement ins = con.prepareStatement(insert)) {
                    ins.setInt(1, customerId);
                    ins.setInt(2, Integer.parseInt(product.get(0).toString()));
                    ins.setInt(3, Integer.parseInt(product.get(3).toString()));
                    ins.setDouble(4, Double.parseDouble(product.get(2).toString()));
                    ins.executeUpdate();
                }
            }
        }
    } catch (Exception e) {
        // Ignore errors so cart still works in session
    }
}
%>