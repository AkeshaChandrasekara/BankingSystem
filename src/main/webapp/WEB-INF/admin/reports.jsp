<%--
  Created by IntelliJ IDEA.
  User: akesh
  Date: 7/8/2025
  Time: 8:49 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="java.io.File"%>
<%@page import="java.util.List"%>
<%@page import="com.bank.entity.User"%>
<%
  User user = (User) session.getAttribute("user");
  if (user == null || (!"ADMIN".equals(user.getRole()) && !"TELLER".equals(user.getRole()))) {
    response.sendRedirect(request.getContextPath() + "/auth/login");
    return;
  }

  boolean isAdmin = "ADMIN".equals(user.getRole());
  List<File> reports = (List<File>) request.getAttribute("reports");
%>
<!DOCTYPE html>
<html>
<head>
  <title>Reports - Banking System</title>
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
      --success: #38a169;
      --error: #e53e3e;
      --warning: #dd6b20;
      --info: #3182ce;
      --shadow-sm: 0 1px 3px rgba(0, 0, 0, 0.1);
      --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.1);
      --shadow-lg: 0 10px 25px rgba(0, 0, 0, 0.1);
    }

    body {
      font-family: 'Segoe UI', 'Roboto', system-ui, sans-serif;
      margin: 0;
      padding: 0;
      background-color: var(--white);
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

    .page-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 24px;
    }

    .page-title {
      color: var(--primary);
      margin: 0;
      font-size: 24px;
      font-weight: 600;
    }

    .report-card {
      background-color: var(--white);
      border-radius: 10px;
      box-shadow: var(--shadow-sm);
      padding: 24px;
      margin-bottom: 24px;
    }

    .report-card h2 {
      margin-top: 0;
      color: var(--primary);
      font-size: 20px;
    }

    .btn {
      padding: 12px 24px;
      border-radius: 6px;
      text-decoration: none;
      font-weight: 500;
      font-size: 14px;
      cursor: pointer;
      transition: all 0.2s;
      display: inline-flex;
      align-items: center;
      gap: 8px;
      border: none;
    }

    .btn-primary {
      background-color: var(--primary);
      color: var(--white);
    }

    .btn-primary:hover {
      background-color: var(--primary-light);
      box-shadow: var(--shadow-md);
    }

    .btn-success {
      background-color: var(--success);
      color: var(--white);
    }

    .btn-success:hover {
      background-color: #2f855a;
      box-shadow: var(--shadow-md);
    }

    .btn-icon {
      width: 16px;
      height: 16px;
    }


    .table-container {
      background-color: var(--white);
      border-radius: 8px;
      box-shadow: var(--shadow-sm);
      overflow: hidden;
    }

    table {
      width: 100%;
      border-collapse: collapse;
    }

    thead {
      background-color: var(--primary-lightest);
    }

    th {
      padding: 16px 24px;
      text-align: left;
      font-weight: 600;
      font-size: 14px;
      color: var(--text-medium);
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }

    td {
      padding: 16px 24px;
      border-bottom: 1px solid var(--border-light);
      font-size: 14px;
    }

    tr:last-child td {
      border-bottom: none;
    }

    tr:hover {
      background-color: var(--primary-lightest);
    }


    .file-badge {
      display: inline-block;
      padding: 4px 12px;
      border-radius: 12px;
      font-size: 12px;
      font-weight: 600;
      background-color: var(--primary-lightest);
      color: var(--primary);
    }


    .btn-action {
      padding: 8px 16px;
      border-radius: 6px;
      font-size: 13px;
      font-weight: 500;
      text-decoration: none;
      transition: all 0.2s;
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }

    .btn-download {
      background-color: rgba(56, 161, 105, 0.1);
      color: var(--success);
    }

    .btn-download:hover {
      background-color: rgba(56, 161, 105, 0.2);
    }

    .action-icon {
      width: 16px;
      height: 16px;
    }


    .alert {
      padding: 16px;
      border-radius: 6px;
      margin-bottom: 24px;
      font-size: 14px;
      display: flex;
      align-items: center;
      gap: 12px;
    }

    .alert-success {
      background-color: rgba(56, 161, 105, 0.1);
      color: var(--success);
      border-left: 4px solid var(--success);
    }

    .alert-error {
      background-color: rgba(229, 62, 62, 0.1);
      color: var(--error);
      border-left: 4px solid var(--error);
    }

    .alert-icon {
      width: 20px;
      height: 20px;
    }

    .empty-state {
      text-align: center;
      padding: 40px 20px;
      color: var(--text-light);
    }

    .empty-state-icon {
      width: 60px;
      height: 60px;
      margin-bottom: 16px;
      opacity: 0.5;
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
      <a href="${pageContext.request.contextPath}/admin/dashboard">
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
      <a href="${pageContext.request.contextPath}/admin/reports" class="active">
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
    <div class="page-header">
      <h1 class="page-title">Bank Reports</h1>
    </div>

    <% if (request.getAttribute("message") != null) { %>
    <div class="alert alert-success">
      <svg class="alert-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
        <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
      </svg>
      <%= request.getAttribute("message") %>
    </div>
    <% } %>

    <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-error">
      <svg class="alert-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
        <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/>
      </svg>
      <%= request.getAttribute("error") %>
    </div>
    <% } %>

    <div class="report-card">
      <h2>Generate Reports</h2>
      <div style="display: flex; gap: 16px; flex-wrap: wrap;">
        <form action="${pageContext.request.contextPath}/admin/generate-report" method="POST">
          <input type="hidden" name="reportType" value="daily">
          <button type="submit" class="btn btn-primary">
            <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/>
            </svg>
            Generate Daily Report
          </button>
        </form>

        <form action="${pageContext.request.contextPath}/admin/generate-report" method="POST">
          <input type="hidden" name="reportType" value="weekly">
          <button type="submit" class="btn btn-primary">
            <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/>
            </svg>
            Generate Weekly Report
          </button>
        </form>

        <form action="${pageContext.request.contextPath}/admin/generate-report" method="POST">
          <input type="hidden" name="reportType" value="monthly">
          <button type="submit" class="btn btn-primary">
            <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/>
            </svg>
            Generate Monthly Report
          </button>
        </form>

        <form action="${pageContext.request.contextPath}/admin/generate-report" method="POST">
          <input type="hidden" name="reportType" value="annual">
          <button type="submit" class="btn btn-primary">
            <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
              <path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/>
            </svg>
            Generate Annual Report
          </button>
        </form>
      </div>
    </div>

    <div class="report-card">
      <h2>Available Reports</h2>

      <% if (reports != null && !reports.isEmpty()) { %>
      <div class="table-container">
        <table>
          <thead>
          <tr>
            <th>Report Name</th>
            <th>Date Generated</th>
            <th>Size</th>
            <th>Actions</th>
          </tr>
          </thead>
          <tbody>
          <% for (File report : reports) { %>
          <tr>
            <td>
                <span class="file-badge">
                  <%= report.getName() %>
                </span>
            </td>
            <td><%= new java.util.Date(report.lastModified()).toString() %></td>
            <td><%= report.length() / 1024 %> KB</td>
            <td>
              <a href="${pageContext.request.contextPath}/admin/download-report?file=<%= report.getName() %>"
                 class="btn-action btn-download">
                <svg class="action-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                  <path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/>
                </svg>
                Download
              </a>
            </td>
          </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <% } else { %>
      <div class="empty-state">
        <svg class="empty-state-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
          <path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zM9 17H7v-7h2v7zm4 0h-2V7h2v10zm4 0h-2v-4h2v4z"/>
        </svg>
        <h3>No reports available</h3>
        <p>The system generates monthly reports automatically at the end of each month.</p>
      </div>
      <% } %>
    </div>
  </div>
</div>
</body>
</html>