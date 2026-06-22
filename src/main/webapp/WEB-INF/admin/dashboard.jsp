<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="com.bank.entity.User"%>
<%
  User user = (User) session.getAttribute("user");
  if (user == null || (!"ADMIN".equals(user.getRole()) && !"TELLER".equals(user.getRole()))) {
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
    :root {
      --primary: #1a3a6e;
      --primary-light: #2a4a7e;
      --primary-lightest: #e8f0fe;
      --text-dark: #1a2a3a;
      --text-medium: #4a5a6a;
      --text-light: #7a8a9a;
      --border-light: #e2e8f0;
      --bg-light: #f8fafd;
      --white: #ffffff;
      --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.1);
      --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.1);
      --shadow-lg: 0 10px 25px rgba(0, 0, 0, 0.1);
    }

    body {
      font-family: 'Segoe UI', 'Roboto', system-ui, sans-serif;
      margin: 0;
      padding: 0;
      background-color: white;
      color: var(--text-dark);
      display: flex;
      min-height: 100vh;
    }


    .sidebar {
      width: 260px;
      background-color: var(--white);
      box-shadow: var(--shadow-md);
      position: fixed;
      height: 100vh;
      overflow-y: auto;
      transition: all 0.3s;
      z-index: 100;
    }

    .sidebar-header {
      padding: 24px;
      border-bottom: 1px solid var(--border-light);
    }

    .logo {
      font-size: 20px;
      font-weight: 700;
      color: var(--primary);
      display: flex;
      align-items: center;
      gap: 10px;
    }

    .logo-icon {
      width: 30px;
      height: 30px;
      background-color: var(--primary);
      border-radius: 6px;
      display: flex;
      align-items: center;
      justify-content: center;
      color: var(--white);
    }

    .sidebar-menu {
      padding: 16px 0;
      list-style: none;
    }

    .sidebar-menu li {
      margin-bottom: 4px;
    }

    .sidebar-menu a {
      display: flex;
      align-items: center;
      padding: 12px 24px;
      color: var(--text-medium);
      text-decoration: none;
      transition: all 0.2s;
      font-size: 15px;
      font-weight: 500;
    }

    .sidebar-menu a:hover {
      background-color: var(--primary-lightest);
      color: var(--primary);
    }

    .sidebar-menu a.active {
      background-color: var(--primary-lightest);
      color: var(--primary);
      border-left: 4px solid var(--primary);
    }

    .sidebar-menu a.disabled {
      color: var(--text-light);
      cursor: not-allowed;
      pointer-events: none;
    }

    .menu-icon {
      margin-right: 12px;
      width: 20px;
      height: 20px;
    }

    .restricted-item {
      padding: 12px 24px;
      color: var(--text-light);
      font-size: 14px;
      display: flex;
      align-items: center;
    }

    .main-content {
      flex: 1;
      margin-left: 260px;
    }

    .header {
      background-color: var(--white);
      padding: 16px 32px;
      box-shadow: var(--shadow-sm);
      display: flex;
      justify-content: flex-end;
      align-items: center;
    }

    .user-info {
      display: flex;
      align-items: center;
      gap: 16px;
    }

    .user-details {
      text-align: right;
    }

    .user-name {
      font-weight: 600;
      font-size: 15px;
    }

    .user-role {
      font-size: 13px;
      color: var(--text-light);
    }

    .logout-btn {
      background-color: var(--primary);
      color: var(--white);
      border: none;
      padding: 8px 16px;
      border-radius: 6px;
      cursor: pointer;
      font-weight: 500;
      font-size: 14px;
      transition: all 0.2s;
    }

    .logout-btn:hover {
      background-color: var(--primary-light);
    }

    .content {
      padding: 32px;
    }

    .welcome-message {
      margin-bottom: 32px;
    }

    .welcome-message h2 {
      color: var(--primary);
      margin-bottom: 8px;
      font-size: 28px;
    }

    .welcome-message p {
      color: var(--text-medium);
      font-size: 16px;
    }

    .card-container {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
      gap: 24px;
    }

    .card {
      background-color: var(--white);
      border-radius: 10px;
      box-shadow: var(--shadow-sm);
      padding: 24px;
      transition: all 0.3s;
    }

    .card:hover {
      box-shadow: var(--shadow-md);
      transform: translateY(-2px);
    }

    .card-header {
      display: flex;
      align-items: center;
      margin-bottom: 16px;
    }

    .card-icon {
      width: 40px;
      height: 40px;
      border-radius: 8px;
      background-color: var(--primary-lightest);
      display: flex;
      align-items: center;
      justify-content: center;
      margin-right: 16px;
    }

    .card-icon svg {
      width: 20px;
      height: 20px;
      fill: var(--primary);
    }

    .card-title {
      font-size: 16px;
      font-weight: 600;
      color: var(--text-medium);
      margin: 0;
    }

    .card-value {
      font-size: 28px;
      font-weight: 700;
      color: var(--primary);
      margin: 0;
    }

    .card-description {
      font-size: 14px;
      color: var(--text-light);
      margin-top: 8px;
    }
  </style>
</head>
<body>

<div class="sidebar">
  <div class="sidebar-header">
    <div class="logo">
      <div class="logo-icon">BS</div>
      <span>Banking System</span>
    </div>
  </div>

  <ul class="sidebar-menu">
    <li>
      <a href="${pageContext.request.contextPath}/admin/dashboard" class="active">
        <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8z"/>
        </svg>
        Dashboard
      </a>
    </li>

    <% if (isAdmin) { %>
    <li>
      <a href="${pageContext.request.contextPath}/admin/users">
        <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
        </svg>
        Manage Users
      </a>
    </li>
    <% } else { %>
    <li class="restricted-item">
      <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
        <path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/>
      </svg>
      Manage Users
    </li>
    <% } %>

    <% if (isAdmin) { %>
    <li>
      <a href="${pageContext.request.contextPath}/admin/accounts">
        <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M4 6H2v14c0 1.1.9 2 2 2h14v-2H4V6zm16-4H8c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-1 9h-4v4h-2v-4H9V9h4V5h2v4h4v2z"/>
        </svg>
        Manage Accounts
      </a>
    </li>
    <% } else { %>
    <li class="restricted-item">
      <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
        <path d="M4 6H2v14c0 1.1.9 2 2 2h14v-2H4V6zm16-4H8c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm-1 9h-4v4h-2v-4H9V9h4V5h2v4h4v2z"/>
      </svg>
      Manage Accounts
    </li>
    <% } %>



    <li>
      <a href="${pageContext.request.contextPath}/admin/transaction-management">
        <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M20 4H4c-1.11 0-1.99.89-1.99 2L2 18c0 1.11.89 2 2 2h16c1.11 0 2-.89 2-2V6c0-1.11-.89-2-2-2zm0 14H4v-6h16v6zm0-10H4V6h16v2z"/>
        </svg>
        Transaction Management
      </a>
    </li>

    <% if (isAdmin) { %>
    <li>
      <a href="${pageContext.request.contextPath}/admin/reports">
        <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zM9 17H7v-7h2v7zm4 0h-2V7h2v10zm4 0h-2v-4h2v4z"/>
        </svg>
        Reports
      </a>
    </li>
    <% } else { %>
    <li class="restricted-item">
      <svg class="menu-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
        <path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zM9 17H7v-7h2v7zm4 0h-2V7h2v10zm4 0h-2v-4h2v4z"/>
      </svg>
      Reports
    </li>
    <% } %>
  </ul>
</div>

<div class="main-content">
  <div class="header">
    <div class="user-info">
      <div class="user-details">
        <div class="user-name"><%= user.getName() %></div>
        <div class="user-role"><%= user.getRole() %></div>
      </div>
      <form action="${pageContext.request.contextPath}/auth/logout" method="POST">
        <button type="submit" class="logout-btn">Logout</button>
      </form>
    </div>
  </div>

  <div class="content">
    <div class="welcome-message">
      <h2><%= isAdmin ? "Admin" : "Teller" %> Dashboard</h2>
      <p>Welcome back! Here's what's happening with your bank today.</p>
    </div>

    <div class="card-container">
      <div class="card">
        <div class="card-header">
          <div class="card-icon">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
              <path d="M20 4H4c-1.11 0-1.99.89-1.99 2L2 18c0 1.11.89 2 2 2h16c1.11 0 2-.89 2-2V6c0-1.11-.89-2-2-2zm0 14H4v-6h16v6zm0-10H4V6h16v2z"/>
            </svg>
          </div>
          <h3 class="card-title">Total Accounts</h3>
        </div>
        <p class="card-value">${totalAccounts}</p>
        <p class="card-description">Active bank accounts</p>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-icon">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
              <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z"/>
            </svg>
          </div>
          <h3 class="card-title">Total Balance</h3>
        </div>
        <p class="card-value">Rs${String.format("%.2f", totalBalance)}</p>
        <p class="card-description">Across all accounts</p>
      </div>

      <div class="card">
        <div class="card-header">
          <div class="card-icon">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
              <path d="M13 7h-2v4H7v2h4v4h2v-4h4v-2h-4V7zm-1-5C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8z"/>
            </svg>
          </div>
          <h3 class="card-title">Today's Transactions</h3>
        </div>
        <p class="card-value">${todayTransactions}</p>
        <p class="card-description">Processed today</p>
      </div>
    </div>
  </div>
</div>
</body>
</html>