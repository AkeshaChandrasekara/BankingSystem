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
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Transaction Management - Banking System</title>
    <style>

        .transaction-section {
            margin-top: 20px;
            padding: 20px;
            border: 1px solid #e0e0e0;
            border-radius: 8px;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        .form-group input, .form-group select {
            width: 100%;
            padding: 8px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .form-tabs {
            display: flex;
            margin-bottom: 20px;
        }
        .form-tab {
            padding: 10px 20px;
            cursor: pointer;
            border: 1px solid #e0e0e0;
            border-bottom: none;
            border-radius: 4px 4px 0 0;
            margin-right: 5px;
        }
        .form-tab.active {
            background-color: #667eea;
            color: white;
        }
        .tab-content {
            display: none;
        }
        .tab-content.active {
            display: block;
        }
        .account-info {
            margin: 10px 0;
            padding: 10px;
            background-color: #f8f9fa;
            border-radius: 4px;
        }
        .btn {
            background-color: #667eea;
            color: white;
            padding: 10px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .btn:hover {
            background-color: #5a6fd1;
        }
    </style>
</head>
<body>


<div class="content">
    <div class="page-header">
        <h2 class="page-title">Transaction Management</h2>
    </div>

    <div class="transaction-section">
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
                    <input type="text" id="depositAccount" name="accountNumber" required
                           onblur="fetchAccountDetails(this.value, 'depositAccountDetails')">
                </div>
                <div id="depositAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="depositAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="depositAmount">Amount</label>
                    <input type="number" step="0.01" id="depositAmount" name="amount" required>
                </div>
                <div class="form-group">
                    <label for="depositDesc">Description</label>
                    <input type="text" id="depositDesc" name="description">
                </div>
                <button type="submit" class="btn">Process Deposit</button>
            </form>
        </div>

        <div id="withdraw" class="tab-content">
            <form id="withdrawForm" action="${pageContext.request.contextPath}/admin/admin-withdraw" method="POST">
                <div class="form-group">
                    <label for="withdrawAccount">Account Number</label>
                    <input type="text" id="withdrawAccount" name="accountNumber" required
                           onblur="fetchAccountDetails(this.value, 'withdrawAccountDetails')">
                </div>
                <div id="withdrawAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="withdrawAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="withdrawAmount">Amount</label>
                    <input type="number" step="0.01" id="withdrawAmount" name="amount" required>
                </div>
                <div class="form-group">
                    <label for="withdrawDesc">Description</label>
                    <input type="text" id="withdrawDesc" name="description">
                </div>
                <button type="submit" class="btn">Process Withdrawal</button>
            </form>
        </div>

        <div id="transfer" class="tab-content">
            <form id="transferForm" action="${pageContext.request.contextPath}/admin/admin-transfer" method="POST">
                <div class="form-group">
                    <label for="fromAccount">From Account</label>
                    <input type="text" id="fromAccount" name="fromAccount" required
                           onblur="fetchAccountDetails(this.value, 'fromAccountDetails')">
                </div>
                <div id="fromAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="fromAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="toAccount">To Account</label>
                    <input type="text" id="toAccount" name="toAccount" required
                           onblur="fetchAccountDetails(this.value, 'toAccountDetails')">
                </div>
                <div id="toAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="toAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="transferAmount">Amount</label>
                    <input type="number" step="0.01" id="transferAmount" name="amount" required>
                </div>
                <div class="form-group">
                    <label for="transferDesc">Description</label>
                    <input type="text" id="transferDesc" name="description">
                </div>
                <button type="submit" class="btn">Process Transfer</button>
            </form>
        </div>

        <div id="schedule" class="tab-content">
            <form id="scheduleTransferForm" action="${pageContext.request.contextPath}/admin/admin-sechuldetransfer" method="POST">
                <div class="form-group">
                    <label for="scheduleFromAccount">From Account</label>
                    <input type="text" id="scheduleFromAccount" name="fromAccount" required
                           onblur="fetchAccountDetails(this.value, 'scheduleFromAccountDetails')">
                </div>
                <div id="scheduleFromAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="scheduleFromAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="scheduleToAccount">To Account</label>
                    <input type="text" id="scheduleToAccount" name="toAccount" required
                           onblur="fetchAccountDetails(this.value, 'scheduleToAccountDetails')">
                </div>
                <div id="scheduleToAccountDetails" class="account-info" style="display:none;">
                    Account Holder: <span id="scheduleToAccountHolder"></span>
                </div>
                <div class="form-group">
                    <label for="scheduleAmount">Amount</label>
                    <input type="number" step="0.01" id="scheduleAmount" name="amount" required>
                </div>
                <div class="form-group">
                    <label for="transferDate">Transfer Date & Time</label>
                    <input type="datetime-local" id="transferDate" name="transferDate" required>
                </div>
                <div class="form-group">
                    <label for="description">Description</label>
                    <input type="text" id="description" name="description">
                </div>
                <button type="submit" class="btn">Schedule Transfer</button>
            </form>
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
</div>
</body>
</html>