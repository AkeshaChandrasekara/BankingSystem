<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Bank System - Staff Login</title>
    <style>
        :root {
            --primary: #1a3a6e;
            --primary-light: #2a4a7e;
            --text-dark: #1a2a3a;
            --text-medium: #4a5a6a;
            --border-light: #e8eef8;
            --error: #e53e3e;
            --error-bg: #fff5f5;
            --success: #38a169;
            --shadow: 0 8px 24px rgba(0, 46, 109, 0.1);
        }

        body {
            font-family: 'Segoe UI', 'Roboto', system-ui, sans-serif;
            background-color: #f8fafd;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            color: var(--text-dark);
            line-height: 1.6;
        }

        .login-container {
            width: 100%;
            max-width: 440px;
            background: white;
            border-radius: 16px;
            box-shadow: var(--shadow);
            overflow: hidden;
        }

        .login-header {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-light) 100%);
            padding: 50px 0 40px;
            text-align: center;
        }

        .logo {
            width: 80px;
            height: 80px;
            background-color: white;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .logo svg {
            width: 60px;
            height: 60px;
            fill: var(--primary);
        }

        .login-content {
            padding: 40px 50px;
        }

        .login-title {
            margin: 0 0 8px;
            font-size: 24px;
            font-weight: 600;
            color: var(--text-dark);
            text-align: center;
        }

        .login-subtitle {
            color: var(--text-medium);
            margin-bottom: 32px;
            font-size: 15px;
            text-align: center;
        }

        .form-group {
            margin-bottom: 24px;
        }

        .form-label {
            display: block;
            margin-bottom: 8px;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-medium);
        }

        .form-input {
            width: 100%;
            padding: 14px 16px;
            border: 1px solid var(--border-light);
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.2s ease;
            box-sizing: border-box;
        }

        .form-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(26, 58, 110, 0.1);
        }

        .btn-primary {
            width: 100%;
            padding: 16px;
            background-color: var(--primary);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s ease;
            margin-top: 8px;
            box-shadow: 0 4px 12px rgba(26, 58, 110, 0.2);
        }

        .btn-primary:hover {
            background-color: var(--primary-light);
            box-shadow: 0 6px 16px rgba(26, 58, 110, 0.25);
        }

        .alert-error {
            color: var(--error);
            background-color: var(--error-bg);
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 24px;
            font-size: 14px;
            border: 1px solid #fed7d7;
            text-align: center;
        }

        .security-badge {
            margin-top: 32px;
            font-size: 13px;
            color: var(--text-medium);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .security-badge svg {
            width: 16px;
            height: 16px;
            fill: var(--success);
        }
        .login-title{
            font-size: 2rem;
            font-weight: 600;
            color: #1a365d;
            letter-spacing: -0.3px;
        }
    </style>
</head>
<body>
<div class="login-container">
    <div class="login-header">
        <div class="logo">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8zm.31-8.86c-1.77-.45-2.34-.94-2.34-1.67 0-.84.79-1.43 2.1-1.43 1.38 0 1.9.66 1.94 1.64h1.71c-.05-1.34-.87-2.57-2.49-2.97V5H10.9v1.69c-1.51.32-2.72 1.3-2.72 2.81 0 1.79 1.49 2.69 3.66 3.21 1.95.46 2.34 1.15 2.34 1.87 0 .53-.39 1.39-2.1 1.39-1.6 0-2.23-.72-2.32-1.64H8.04c.1 1.7 1.36 2.66 2.86 2.97V19h2.34v-1.67c1.52-.29 2.72-1.16 2.73-2.77-.01-2.2-1.9-2.96-3.66-3.42z"/>
            </svg>
        </div>
    </div>

    <div class="login-content">
        <h1 class="login-title">National Bank System</h1>
        <p class="login-subtitle">Secure access to banking operations</p>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error"><%= request.getAttribute("error") %></div>
        <% } %>

        <form action="${pageContext.request.contextPath}/auth/login" method="POST">
            <div class="form-group">
                <label for="username" class="form-label">Username</label>
                <input type="text" id="username" name="username" class="form-input" placeholder="Enter your username" required>
            </div>

            <div class="form-group">
                <label for="password" class="form-label">Password</label>
                <input type="password" id="password" name="password" class="form-input" placeholder="Enter your password" required>
            </div>

            <button type="submit" class="btn-primary">Sign In</button>
        </form>

        <div class="security-badge">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                <path d="M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4zm0 10.99h7c-.53 4.12-3.28 7.79-7 8.94V12H5V6.3l7-3.11V11.99z"/>
            </svg>
            <span>256-bit encrypted connection | FDIC insured</span>
        </div>
    </div>
</div>
</body>
</html>