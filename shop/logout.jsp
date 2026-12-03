<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
// Remove authentication and clear the shopping cart on logout
session.removeAttribute("authenticatedUser");
session.removeAttribute("loginMessage");
session.removeAttribute("productList");

response.sendRedirect("index.jsp");
return;
%>