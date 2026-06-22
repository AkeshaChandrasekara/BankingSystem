<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="com.bank.entity.Account"%>
<%@page import="com.bank.entity.User"%>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"ADMIN".equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
    Account account = (Account) request.getAttribute("account");
    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");
    boolean isAdmin = "ADMIN".equals(user.getRole());
%>
<!DOCTYPE html>
<html>
<head>
    <title>Account Details - Banking System</title>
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


        .account-details-container {
            background-color: var(--white);
            border-radius: 8px;
            box-shadow: var(--shadow-sm);
            padding: 32px;
            max-width: 800px;
            margin: 0 auto;
        }

        .detail-row {
            display: flex;
            margin-bottom: 16px;
            padding-bottom: 16px;
            border-bottom: 1px solid var(--border-light);
        }

        .detail-row:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }

        .detail-label {
            width: 200px;
            font-weight: 500;
            color: var(--text-medium);
        }

        .detail-value {
            flex: 1;
        }

        .action-buttons {
            display: flex;
            gap: 12px;
            margin-top: 32px;
        }

        .btn-sm {
            padding: 8px 16px;
            font-size: 13px;
            border-radius: 6px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s;
        }

        .btn-primary-sm {
            background-color: var(--primary);
            color: var(--white);
            border: none;
        }

        .btn-primary-sm:hover {
            background-color: var(--primary-light);
            box-shadow: var(--shadow-sm);
        }

        .btn-secondary-sm {
            background-color: var(--text-light);
            color: var(--white);
            border: none;
        }

        .btn-secondary-sm:hover {
            background-color: var(--text-medium);
            box-shadow: var(--shadow-sm);
        }

        .btn-icon-sm {
            width: 14px;
            height: 14px;
        }

        .type-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
        }

        .badge-savings {
            background-color: rgba(56, 161, 105, 0.1);
            color: var(--success);
        }

        .badge-current {
            background-color: rgba(26, 58, 110, 0.1);
            color: var(--primary);
        }

        .badge-fixed {
            background-color: rgba(221, 107, 32, 0.1);
            color: var(--warning);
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

        .balance {
            font-weight: 600;
            color: var(--primary);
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
            <a href="${pageContext.request.contextPath}/admin/accounts" class="active">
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
        <div class="page-header">
            <h1 class="page-title">Account Details</h1>
            <a href="${pageContext.request.contextPath}/admin/accounts" class="btn-sm btn-primary-sm">
                <svg class="btn-icon-sm" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                    <path d="M19 11H7.83l4.88-4.88c.39-.39.39-1.03 0-1.42-.39-.39-1.03-.39-1.42 0l-6.59 6.59c-.39.39-.39 1.02 0 1.41l6.59 6.59c.39.39 1.02.39 1.41 0 .39-.39.39-1.02 0-1.41L7.83 13H19c.55 0 1-.45 1-1s-.45-1-1-1z"/>
                </svg>
                Back to Accounts
            </a>
        </div>

        <% if (message != null) { %>
        <div class="alert alert-success">
            <svg class="alert-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
            </svg>
            <%= message %>
        </div>
        <% } %>

        <% if (error != null) { %>
        <div class="alert alert-error">
            <svg class="alert-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-2h2v2zm0-4h-2V7h2v6z"/>
            </svg>
            <%= error %>
        </div>
        <% } %>

        <div class="account-details-container">
            <div class="detail-row">
                <span class="detail-label">Account Number:</span>
                <span class="detail-value"><%= account.getAccountNumber() %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Account Type:</span>
                <span class="detail-value type-badge badge-<%= account.getAccountType().toLowerCase() %>">
                    <%= account.getAccountType() %>
                </span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Customer Name:</span>
                <span class="detail-value"><%= account.getCustomerName() %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">NIC Number:</span>
                <span class="detail-value"><%= account.getNicNumber() %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Balance:</span>
                <span class="detail-value balance">Rs. <%= String.format("%.2f", account.getBalance()) %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Address:</span>
                <span class="detail-value"><%= account.getAddress() != null ? account.getAddress() : "N/A" %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Phone Number:</span>
                <span class="detail-value"><%= account.getPhoneNumber() != null ? account.getPhoneNumber() : "N/A" %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Email:</span>
                <span class="detail-value"><%= account.getEmail() != null ? account.getEmail() : "N/A" %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Date of Birth:</span>
                <span class="detail-value"><%= account.getDateOfBirth() != null ? account.getDateOfBirth() : "N/A" %></span>
            </div>

            <div class="detail-row">
                <span class="detail-label">Account Created:</span>
                <span class="detail-value"><%= account.getCreatedAt() != null ? account.getCreatedAt() : "N/A" %></span>
            </div>

            <div class="action-buttons">
                <a href="${pageContext.request.contextPath}/admin/edit-account?accountNumber=<%= account.getAccountNumber() %>" class="btn-sm btn-primary-sm">
                    <svg class="btn-icon-sm" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                        <path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/>
                    </svg>
                    Edit Account
                </a>
                <a href="${pageContext.request.contextPath}/admin/transactions?accountNumber=<%= account.getAccountNumber() %>" class="btn-sm btn-secondary-sm">
                    <svg class="btn-icon-sm" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                        <path d="M20 4H4c-1.11 0-1.99.89-1.99 2L2 18c0 1.11.89 2 2 2h16c1.11 0 2-.89 2-2V6c0-1.11-.89-2-2-2zm0 14H4v-6h16v6zm0-10H4V6h16v2z"/>
                    </svg>
                    View Transactions
                </a>
            </div>
        </div>
    </div>
</div>
</body>
</html>