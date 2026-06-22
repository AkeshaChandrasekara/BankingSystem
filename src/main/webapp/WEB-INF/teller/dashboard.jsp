<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="com.bank.entity.User"%>
<%
  User user = (User) session.getAttribute("user");
  if (user == null || (!"ADMIN".equals(user.getRole()) && !"TELLER".equals(user.getRole())) {
  response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
  return;
}

  boolean isAdmin = "ADMIN".equals(user.getRole());
%>
<!DOCTYPE html>
<html>
<head>
  <title><%= isAdmin ? "Admin" : "Teller" %> Dashboard - Banking System</title>
  <style>
    body {
      font-family: 'Arial', sans-serif;
      margin: 0;
      padding: 0;
      background-color: #f5f7fa;
      color: #333;
    }
    .header {
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      color: white;
      padding: 20px 0;
      box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
    }
    .container {
      width: 90%;
      max-width: 1200px;
      margin: 0 auto;
    }
    .header-content {
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .logo {
      font-size: 24px;
      font-weight: bold;
    }
    .user-info {
      display: flex;
      align-items: center;
    }
    .user-info span {
      margin-right: 20px;
    }
    .logout-btn {
      background-color: white;
      color: #764ba2;
      border: none;
      padding: 8px 15px;
      border-radius: 4px;
      cursor: pointer;
      font-weight: bold;
    }
    .logout-btn:hover {
      background-color: #f0f0f0;
    }
    .main-content {
      display: flex;
      margin-top: 30px;
    }
    .sidebar {
      width: 250px;
      background-color: white;
      border-radius: 8px;
      box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
      padding: 20px;
      margin-right: 20px;
    }
    .sidebar-menu {
      list-style: none;
      padding: 0;
    }
    .sidebar-menu li {
      margin-bottom: 10px;
    }
    .sidebar-menu a {
      display: block;
      padding: 10px 15px;
      color: #333;
      text-decoration: none;
      border-radius: 4px;
      transition: all 0.3s ease;
    }
    .sidebar-menu a:hover, .sidebar-menu a.active {
      background-color: #667eea;
      color: white;
    }
    .sidebar-menu a.disabled {
      color: #999;
      cursor: not-allowed;
      pointer-events: none;
      background-color: #f5f5f5;
    }
    .content {
      flex: 1;
      background-color: white;
      border-radius: 8px;
      box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
      padding: 30px;
    }
    .card-container {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 20px;
      margin-top: 20px;
    }
    .card {
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      color: white;
      padding: 20px;
      border-radius: 8px;
      text-align: center;
      box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
      transition: transform 0.3s ease;
    }
    .card:hover {
      transform: translateY(-5px);
    }
    .card h3 {
      margin-top: 0;
      font-size: 18px;
    }
    .card p {
      font-size: 24px;
      font-weight: bold;
      margin: 10px 0 0;
    }
    .welcome-message {
      text-align: center;
      margin-bottom: 30px;
    }
    .welcome-message h2 {
      color: #764ba2;
      margin-bottom: 10px;
    }
  </style>
</head>
<body>
<div class="header">
  <div class="container header-content">
    <div class="logo">Banking System</div>
    <div class="user-info">
      <span>Welcome, <%= user.getName() %></span>
      <form action="${pageContext.request.contextPath}/auth/logout" method="POST">
        <button type="submit" class="logout-btn">Logout</button>
      </form>
    </div>
  </div>
</div>

<div class="container main-content">
  <div class="sidebar">
    <ul class="sidebar-menu">
      <li><a href="${pageContext.request.contextPath}/admin/dashboard" class="active">Dashboard</a></li>
      <% if (isAdmin) { %>
      <li><a href="${pageContext.request.contextPath}/admin/users">Manage Users</a></li>
      <% } %>
      <li><a href="${pageContext.request.contextPath}/admin/accounts">Manage Accounts</a></li>
      <% if (isAdmin) { %>
      <li><a href="${pageContext.request.contextPath}/admin/create-user">Create User</a></li>
      <% } %>
      <li><a href="${pageContext.request.contextPath}/admin/transaction-management">Transaction Management</a></li>
      <% if (isAdmin) { %>
      <li><a href="${pageContext.request.contextPath}/admin/reports">Reports</a></li>
      <% } else { %>
      <li><a class="disabled">Reports (Admin Only)</a></li>
      <% } %>
    </ul>
  </div>

  <div class="content">
    <div class="welcome-message">
      <h2><%= isAdmin ? "Admin" : "Teller" %> Dashboard</h2>
      <p>Manage accounts and transactions</p>
    </div>

    <div class="card-container">
      <div class="card">
        <h3>Total Users</h3>
        <p>125</p>
      </div>
      <div class="card">
        <h3>Active Accounts</h3>
        <p>342</p>
      </div>
      <div class="card">
        <h3>Today's Transactions</h3>
        <p>56</p>
      </div>
    </div>
  </div>
</div>
</body>
</html>