<%--
  Created by IntelliJ IDEA.
  User: akesh
  Date: 7/5/2025
  Time: 10:52 AM
  To change this template use File | Settings | File Templates.
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%@page import="com.bank.entity.User"%>
<%
  User user = (User) session.getAttribute("user");
  if (user == null || !"TELLER".equals(user.getRole())) {
    response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
    return;
  }
%>
<!DOCTYPE html>
<html>
<head>

  <title>Transactions - Banking System</title>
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
    .content {
      flex: 1;
      background-color: white;
      border-radius: 8px;
      box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
      padding: 30px;
    }
    .page-header {
      margin-bottom: 30px;
    }
    .page-title {
      color: #764ba2;
      margin: 0;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 20px;
    }
    th, td {
      padding: 12px 15px;
      text-align: left;
      border-bottom: 1px solid #e0e0e0;
    }
    th {
      background-color: #f8f9fa;
      font-weight: bold;
      color: #495057;
    }
    tr:hover {
      background-color: #f8f9fa;
    }
    .deposit {
      color: #28a745;
    }
    .withdrawal {
      color: #dc3545;
    }
    .transfer {
      color: #007bff;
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
      <li><a href="${pageContext.request.contextPath}/WEB-INF/customer/dashboard.jsp">Dashboard</a></li>
      <li><a href="${pageContext.request.contextPath}/WEB-INF/customer/transfer.jsp">Transfer Money</a></li>
      <li><a href="${pageContext.request.contextPath}/WEB-INF/customer/transactions.jsp" class="active">Transactions</a></li>
    </ul>
  </div>

  <div class="content">
    <div class="page-header">
      <h2 class="page-title">Transaction History</h2>
    </div>

    <table>
      <thead>
      <tr>
        <th>Date</th>
        <th>Type</th>
        <th>Amount</th>
        <th>Description</th>
      </tr>
      </thead>
      <tbody>

      <tr>
        <td>2023-06-15 14:30:22</td>
        <td class="deposit">DEPOSIT</td>
        <td>$500.00</td>
        <td>Initial deposit</td>
      </tr>
      <tr>
        <td>2023-06-18 09:15:10</td>
        <td class="withdrawal">WITHDRAWAL</td>
        <td>$100.00</td>
        <td>ATM withdrawal</td>
      </tr>
      <tr>
        <td>2023-06-20 11:45:33</td>
        <td class="transfer">TRANSFER</td>
        <td>$200.00</td>
        <td>Transfer to account 987654321</td>
      </tr>
      </tbody>
    </table>
  </div>
</div>
</body>
</html>