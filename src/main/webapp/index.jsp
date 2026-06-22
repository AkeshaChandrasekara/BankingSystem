<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Banking System </title>
    <style>
        body {
            font-family: 'Roboto', 'Helvetica Neue', Arial, sans-serif;
            background-color: #f8fafc;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            color: #1a365d;
        }
        .container {
            text-align: center;
            background-color: #ffffff;
            padding: 50px 60px;
            border-radius: 8px;
            box-shadow: 0 4px 20px rgba(0, 46, 109, 0.08);
            max-width: 500px;
            width: 90%;
            border-top: 4px solid #1e4e8c;
        }
        h1 {
            margin-bottom: 30px;
            font-size: 2rem;
            font-weight: 600;
            color: #1a365d;
            letter-spacing: -0.3px;
        }
        .logo {
            width: 70px;
            height: 70px;
            margin-bottom: 25px;
            background-color: #1e4e8c;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .logo img {
            width: 40px;
            height: 40px;
        }
        .btn {
            display: inline-block;
            background-color: #1e4e8c;
            color: #ffffff;
            padding: 14px 40px;
            margin: 25px 0 15px;
            border-radius: 6px;
            text-decoration: none;
            font-weight: 500;
            transition: all 0.25s ease;
            border: none;
            cursor: pointer;
            font-size: 1rem;
            letter-spacing: 0.3px;
            box-shadow: 0 2px 8px rgba(30, 78, 140, 0.2);
            width: 100%;
            max-width: 240px;
        }
        .btn:hover {
            background-color: #2a5a9c;
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(30, 78, 140, 0.3);
        }
        .btn:active {
            transform: translateY(0);
        }
        .tagline {
            color: #4a5568;
            margin-bottom: 30px;
            font-size: 1rem;
            line-height: 1.6;
            font-weight: 400;
        }
        .security-badge {
            margin-top: 30px;
            font-size: 0.85rem;
            color: #718096;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        .security-badge svg {
            width: 16px;
            height: 16px;
            fill: #38a169;
        }
    </style>
</head>
<body>
<div class="container">
    <div class="logo">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="white">
            <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8zm.31-8.86c-1.77-.45-2.34-.94-2.34-1.67 0-.84.79-1.43 2.1-1.43 1.38 0 1.9.66 1.94 1.64h1.71c-.05-1.34-.87-2.57-2.49-2.97V5H10.9v1.69c-1.51.32-2.72 1.3-2.72 2.81 0 1.79 1.49 2.69 3.66 3.21 1.95.46 2.34 1.15 2.34 1.87 0 .53-.39 1.39-2.1 1.39-1.6 0-2.23-.72-2.32-1.64H8.04c.1 1.7 1.36 2.66 2.86 2.97V19h2.34v-1.67c1.52-.29 2.72-1.16 2.73-2.77-.01-2.2-1.9-2.96-3.66-3.42z"/>
        </svg>
    </div>
    <h1>National Bank System</h1>
    <p class="tagline">Welcome to Banking System</p>

    <a href="${pageContext.request.contextPath}/auth/login" class="btn">Login</a>

    <div class="security-badge">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
            <path d="M12 1L3 5v6c0 5.55 3.84 10.74 9 12 5.16-1.26 9-6.45 9-12V5l-9-4zm0 10.99h7c-.53 4.12-3.28 7.79-7 8.94V12H5V6.3l7-3.11V11.99z"/>
        </svg>
        <span>256-bit SSL Encryption | FDIC Insured</span>
    </div>
</div>
</body>
</html>