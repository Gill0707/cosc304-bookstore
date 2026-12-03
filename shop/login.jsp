<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="escape.jspf" %>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Log In</title>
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
            max-width: 480px;
            margin: 2.5rem auto;
            padding: 0 1.2rem;
        }
        .login-box {
            background: white;
            padding: 2rem 1.8rem;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.08);
        }
        .message {
            background: #ffebee;
            color: #c62828;
            padding: 0.8rem 1rem;
            border-radius: 8px;
            margin-bottom: 1.2rem;
            font-weight: 500;
        }
        .form-group {
            margin-bottom: 1.2rem;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.4rem;
            font-weight: 600;
            color: #2e7d32;
        }
        .form-group input[type="text"],
        .form-group input[type="password"] {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid #c8e6c9;
            border-radius: 8px;
            font-size: 1rem;
        }
        .form-group input:focus {
            outline: none;
            border-color: #43a047;
        }
        .submit-btn {
            width: 100%;
            padding: 0.9rem;
            background: #2e7d32;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            margin-top: 0.3rem;
        }
        .submit-btn:hover {
            background: #1b5e20;
        }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 1.5rem;
            color: #2e7d32;
            text-decoration: none;
            font-weight: 600;
        }
        .back-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <%@ include file="header.jsp" %>
    <header>
        <h1>Log In</h1>
    </header>

    <div class="container">
        <div class="login-box">
            <%
            String loginMessage = (String) session.getAttribute("loginMessage");
            session.removeAttribute("loginMessage");
            if (loginMessage != null) {
                out.println("<div class='message'>" + escapeHtml(loginMessage) + "</div>");
            }
            %>
            <form method="post" action="validateLogin.jsp">
                <div class="form-group">
                    <label for="username">User ID:</label>
                    <input id="username" name="username" type="text" maxlength="20" required>
                </div>
                <div class="form-group">
                    <label for="password">Password:</label>
                    <input id="password" name="password" type="password" maxlength="30" required>
                </div>
                <button type="submit" class="submit-btn">Log In</button>
            </form>
            
            <p style="text-align:center; margin-top:0.8rem;">
                <a href="forgotPassword.jsp" style="color:#2e7d32; font-weight:600;">Forgot password?</a>
            </p>
            
            <p style="text-align:center; margin-top:1rem;">
                <a href="register.jsp" style="color:#2e7d32; font-weight:600;">Create an account</a>
            </p>
            <a href="index.jsp" class="back-link">← Main Page</a>
        </div>
    </div>
</body>
</html>