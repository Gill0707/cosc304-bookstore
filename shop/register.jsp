<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PageHouse - Register</title>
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
        header h1 { margin: 0; font-size: 1.9rem; }
        .container { max-width: 520px; margin: 2.5rem auto; padding: 0 1.2rem; }
        .box {
            background: white;
            padding: 2rem 1.8rem;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.08);
        }
        .form-group { margin-bottom: 1rem; }
        label { display: block; margin-bottom: 0.3rem; font-weight: 600; }
        input[type="text"], input[type="password"], input[type="email"] {
            width: 100%;
            padding: 0.7rem 1rem;
            border: 2px solid #c8e6c9;
            border-radius: 8px;
            font-size: 1rem;
        }
        input:focus { outline: none; border-color: #43a047; }
        .btn {
            width: 100%;
            padding: 0.9rem;
            background: #2e7d32;
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 1.05rem;
            font-weight: 600;
            cursor: pointer;
            margin-top: 0.5rem;
        }
        .btn:hover { background: #1b5e20; }
        .link { display: block; text-align: center; margin-top: 1rem; color: #2e7d32; text-decoration: none; font-weight: 600; }
        .error { color: #c62828; margin-bottom: 1rem; font-weight: 500; }
    </style>
</head>
<body>
    <header><h1>PageHouse</h1></header>
    <div class="container">
        <div class="box">
            <h2 style="margin-top:0;">Create an Account</h2>
            <%
            String msg = (String) session.getAttribute("registerMessage");
            if (msg != null) {
                out.println("<div class='error'>" + msg + "</div>");
                session.removeAttribute("registerMessage");
            }
            %>
            <form method="post" action="registerProcess.jsp">
                <div class="form-group">
                    <label>First Name</label>
                    <input type="text" name="firstName" required>
                </div>
                <div class="form-group">
                    <label>Last Name</label>
                    <input type="text" name="lastName" required>
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" name="email" required>
                </div>
                <div class="form-group">
                    <label>User ID</label>
                    <input type="text" name="userid" maxlength="20" required>
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <input type="password" name="password" maxlength="30" required>
                </div>
                <div class="form-group">
                    <label>Phone</label>
                    <input type="text" name="phonenum">
                </div>
                <div class="form-group">
                    <label>Address</label>
                    <input type="text" name="address">
                </div>
                <div class="form-group">
                    <label>City</label>
                    <input type="text" name="city">
                </div>
                <div class="form-group">
                    <label>State / Province</label>
                    <input type="text" name="state">
                </div>
                <div class="form-group">
                    <label>Postal Code</label>
                    <input type="text" name="postalCode">
                </div>
                <div class="form-group">
                    <label>Country</label>
                    <input type="text" name="country">
                </div>
                <button type="submit" class="btn">Register</button>
            </form>
            <a href="login.jsp" class="link">Already have an account? Log in</a>
        </div>
    </div>
</body>
</html>