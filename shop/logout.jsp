

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
// Remove only the authentication state; preserve the shopping cart.
session.removeAttribute("authenticatedUser");
session.removeAttribute("loginMessage");

response.sendRedirect("index.jsp");
return;
%>