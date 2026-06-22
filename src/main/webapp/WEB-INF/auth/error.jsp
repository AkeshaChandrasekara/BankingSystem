<%--
  Created by IntelliJ IDEA.
  User: akesh
  Date: 7/6/2025
  Time: 10:04 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <title>Error - Banking System</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="container">
  <header>
    <h1>Error</h1>
  </header>
  <main>
    <div class="error-message">
      <p>You don't have permission to access this page.</p>
      <a href="${pageContext.request.contextPath}/WEB-INF/auth/login.jsp" class="btn">Back to Login</a>
    </div>
  </main>
  <footer>
    <p>&copy; 2025 Banking System. All rights reserved.</p>
  </footer>
</div>
</body>
</html>