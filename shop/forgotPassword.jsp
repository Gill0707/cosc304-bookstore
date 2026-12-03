<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Forgot Password - PageHouse</title>
    <style>
        body { font-family: system-ui, sans-serif; background: #f1f8e9; margin: 0; }
        .box { max-width: 420px; margin: 4rem auto; background: white; padding: 2rem; border-radius: 12px; box-shadow: 0 3px 10px rgba(0,0,0,0.1); }
        input, button { width: 100%; padding: 0.7rem; margin: 0.4rem 0; border-radius: 6px; border: 1px solid #ccc; }
        button { background: #2e7d32; color: white; border: none; cursor: pointer; }
    </style>
</head>
<body>
<div class="box">
    <h2>Reset Password</h2>
    <p>Enter your email address:</p>
    <form method="post" action="resetPassword.jsp">
        <input type="email" name="email" required placeholder="Your email">
        <button type="submit">Continue</button>
    </form>
    <p><a href="login.jsp">Back to Login</a></p>
</div>
</body>
</html>