<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="com.bank.entity.Account"%>
<%@page import="java.util.List"%>
<%@page import="com.bank.entity.User"%>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || (!"ADMIN".equals(user.getRole()) && !"TELLER".equals(user.getRole()))) {
        response.sendRedirect(request.getContextPath() + "/auth/login");
        return;
    }
    boolean isAdmin = "ADMIN".equals(user.getRole());
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Transaction Management - Banking System</title>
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
            margin-bottom: 24px;
        }

        .page-title {
            color: var(--primary);
            margin: 0;
            font-size: 24px;
            font-weight: 600;
        }


        .transaction-container {
            background-color: var(--white);
            border-radius: 8px;
            box-shadow: var(--shadow-sm);
            padding: 24px;
            max-width: 800px;
            margin: 0 auto;
        }

        .form-tabs {
            display: flex;
            border-bottom: 1px solid var(--border-light);
            margin-bottom: 24px;
        }

        .form-tab {
            padding: 12px 24px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 500;
            color: var(--text-medium);
            border-bottom: 3px solid transparent;
            transition: all 0.2s;
        }

        .form-tab:hover {
            color: var(--primary);
        }

        .form-tab.active {
            color: var(--primary);
            border-bottom: 3px solid var(--primary);
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .form-label {
            display: block;
            margin-bottom: 6px;
            font-size: 13px;
            font-weight: 600;
            color: var(--text-medium);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-input {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid var(--border-light);
            border-radius: 4px;
            font-size: 14px;
            transition: all 0.2s;
            box-sizing: border-box;
        }

        .form-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 2px rgba(26, 58, 110, 0.1);
        }

        .account-info {
            padding: 12px;
            background-color: var(--primary-lightest);
            border-radius: 4px;
            margin-bottom: 16px;
            font-size: 14px;
            display: none;
        }

        .btn-submit {
            background-color: var(--primary);
            color: var(--white);
            border: none;
            padding: 10px 20px;
            border-radius: 4px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.2s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-top: 8px;
        }

        .btn-submit:hover {
            background-color: var(--primary-light);
            box-shadow: var(--shadow-sm);
        }

        .btn-icon {
            width: 16px;
            height: 16px;
        }


        .alert {
            padding: 12px 16px;
            border-radius: 4px;
            margin-bottom: 20px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-success {
            background-color: rgba(56, 161, 105, 0.1);
            color: var(--success);
            border-left: 3px solid var(--success);
        }

        .alert-error {
            background-color: rgba(229, 62, 62, 0.1);
            color: var(--error);
            border-left: 3px solid var(--error);
        }

        .alert-icon {
            width: 18px;
            height: 18px;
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
            <a href="${pageContext.request.contextPath}/admin/transaction-management" class="active">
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
            <h1 class="page-title">Transaction Management</h1>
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

        <div class="transaction-container">
            <div class="form-tabs">
                <div class="form-tab active" onclick="showTab('deposit')">Deposit</div>
                <div class="form-tab" onclick="showTab('withdraw')">Withdraw</div>
                <div class="form-tab" onclick="showTab('transfer')">Transfer</div>
                <div class="form-tab" onclick="showTab('schedule')">Schedule Transfer</div>
            </div>

            <div id="deposit" class="tab-content active">
                <form id="depositForm" action="${pageContext.request.contextPath}/admin/admin-deposit" method="POST">
                    <div class="form-group">
                        <label for="depositAccount">Account Number</label>
                        <input type="text" id="depositAccount" name="accountNumber" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'depositAccountDetails')">
                    </div>
                    <div id="depositAccountDetails" class="account-info">
                        Account Holder: <span id="depositAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="depositAmount">Amount</label>
                        <input type="number" step="0.01" id="depositAmount" name="amount" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="depositDesc">Description</label>
                        <input type="text" id="depositDesc" name="description" class="form-input">
                    </div>
                    <button type="submit" class="btn-submit">
                        <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41L9 16.17z"/>
                        </svg>
                        Process Deposit
                    </button>
                </form>
            </div>

            <div id="withdraw" class="tab-content">
                <form id="withdrawForm" action="${pageContext.request.contextPath}/admin/admin-withdraw" method="POST">
                    <div class="form-group">
                        <label for="withdrawAccount">Account Number</label>
                        <input type="text" id="withdrawAccount" name="accountNumber" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'withdrawAccountDetails')">
                    </div>
                    <div id="withdrawAccountDetails" class="account-info">
                        Account Holder: <span id="withdrawAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="withdrawAmount">Amount</label>
                        <input type="number" step="0.01" id="withdrawAmount" name="amount" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="withdrawDesc">Description</label>
                        <input type="text" id="withdrawDesc" name="description" class="form-input">
                    </div>
                    <button type="submit" class="btn-submit">
                        <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41L9 16.17z"/>
                        </svg>
                        Process Withdrawal
                    </button>
                </form>
            </div>

            <div id="transfer" class="tab-content">
                <form id="transferForm" action="${pageContext.request.contextPath}/admin/admin-transfer" method="POST">
                    <div class="form-group">
                        <label for="fromAccount">From Account</label>
                        <input type="text" id="fromAccount" name="fromAccount" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'fromAccountDetails')">
                    </div>
                    <div id="fromAccountDetails" class="account-info">
                        Account Holder: <span id="fromAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="toAccount">To Account</label>
                        <input type="text" id="toAccount" name="toAccount" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'toAccountDetails')">
                    </div>
                    <div id="toAccountDetails" class="account-info">
                        Account Holder: <span id="toAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="transferAmount">Amount</label>
                        <input type="number" step="0.01" id="transferAmount" name="amount" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="transferDesc">Description</label>
                        <input type="text" id="transferDesc" name="description" class="form-input">
                    </div>
                    <button type="submit" class="btn-submit">
                        <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41L9 16.17z"/>
                        </svg>
                        Process Transfer
                    </button>
                </form>
            </div>

            <div id="schedule" class="tab-content">
                <form id="scheduleTransferForm" action="${pageContext.request.contextPath}/admin/admin-sechuldetransfer" method="POST">
                    <div class="form-group">
                        <label for="scheduleFromAccount">From Account</label>
                        <input type="text" id="scheduleFromAccount" name="fromAccount" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'scheduleFromAccountDetails')">
                    </div>
                    <div id="scheduleFromAccountDetails" class="account-info">
                        Account Holder: <span id="scheduleFromAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="scheduleToAccount">To Account</label>
                        <input type="text" id="scheduleToAccount" name="toAccount" class="form-input" required
                               onblur="fetchAccountDetails(this.value, 'scheduleToAccountDetails')">
                    </div>
                    <div id="scheduleToAccountDetails" class="account-info">
                        Account Holder: <span id="scheduleToAccountHolder"></span>
                    </div>
                    <div class="form-group">
                        <label for="scheduleAmount">Amount</label>
                        <input type="number" step="0.01" id="scheduleAmount" name="amount" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="transferDate">Transfer Date & Time</label>
                        <input type="datetime-local" id="transferDate" name="transferDate" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="description">Description</label>
                        <input type="text" id="description" name="description" class="form-input">
                    </div>
                    <button type="submit" class="btn-submit">
                        <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41L9 16.17z"/>
                        </svg>
                        Schedule Transfer
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    function showTab(tabId) {

        document.querySelectorAll('.tab-content').forEach(tab => {
            tab.classList.remove('active');
        });

        document.querySelectorAll('.form-tab').forEach(tab => {
            tab.classList.remove('active');
        });

        document.getElementById(tabId).classList.add('active');
        event.currentTarget.classList.add('active');
    }

    function fetchAccountDetails(accountNumber, containerId) {
        if (!accountNumber) return;

        fetch('${pageContext.request.contextPath}/admin/account-details?accountNumber=' + accountNumber)
            .then(response => response.json())
            .then(data => {
                const container = document.getElementById(containerId);
                const holderElement = document.getElementById(containerId.replace('Details', 'Holder'));

                if (data.customerName) {
                    container.style.display = 'block';
                    holderElement.textContent = data.customerName;
                } else {
                    container.style.display = 'none';
                    holderElement.textContent = '';
                    alert('Account not found');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById(containerId).style.display = 'none';
                document.getElementById(containerId.replace('Details', 'Holder')).textContent = '';
            });
    }

    document.addEventListener('DOMContentLoaded', function() {

        const scheduleForm = document.getElementById('scheduleTransferForm');
        if (scheduleForm) {
            scheduleForm.addEventListener('submit', function(e) {
                e.preventDefault();


                fetch(scheduleForm.action, {
                    method: 'POST',
                    body: new FormData(scheduleForm)
                })
                    .then(response => {
                        if (response.ok) {

                            window.location.href = '${pageContext.request.contextPath}/admin/transaction-management';
                        } else {
                            throw new Error('Failed to schedule transfer');
                        }
                    })
                    .catch(error => {
                        alert(error.message);
                    });
            });
        }
    });
</script>
</body>
</html>