package com.bank.servlet;

import com.bank.ejb.*;
import com.bank.entity.Account;
import com.bank.entity.ScheduledTransfer;
import com.bank.entity.Transaction;
import com.bank.entity.User;
import com.bank.exception.BankingException;
import com.bank.exception.InsufficientFundsException;
import jakarta.annotation.Resource;
import jakarta.ejb.EJB;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.transaction.Status;
import jakarta.transaction.UserTransaction;

import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.io.File;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.Comparator;
import java.util.stream.Collectors;

@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {
    @EJB
    private AccountService accountService;

    @EJB
    private ScheduledTransferService scheduledTransferService;

    @EJB
    private ReportGenerator reportGenerator;




    @EJB
    private UserService userService;
    @PersistenceContext
    private EntityManager em;


    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getPathInfo();

        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        switch (action) {
            case "/dashboard":
                showDashboard(request, response);
                break;
            case "/accounts":
                showAccounts(request, response);
                break;
            case "/create-account":
                showCreateAccountForm(request, response);
                break;
            case "/transactions":
                showTransactionsForm(request, response);
                break;
            case "/view-transactions":
                viewTransactions(request, response);
                break;
            case "/view-scheduled":
                viewScheduledTransfers(request, response);
                break;

            case "/transaction-management":
                showTransactionManagement(request, response);
            case "/users":
                showManageUsers(request, response);
                break;
            case "/create-user":
                showCreateUserForm(request, response);
                break;

            case "/account-details":
                getAccountDetails(request, response);
                break;
            case "/reports":
                showReports(request, response);
                break;
            case "/download-report":
                downloadReport(request, response);
                break;
            case "/search-account":
                searchAccountByNic(request, response);
                break;
            case "/edit-account":
                showEditAccountForm(request, response);
                break;
            case "/view-account":
                viewAccountDetails(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getPathInfo();

        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        switch (action) {
            case "/create-account":
                createAccount(request, response);
                break;
            case "/deposit":
                processDeposit(request, response);
                break;
            case "/withdraw":
                processWithdrawal(request, response);
                break;
            case "/transfer":
                processTransfer(request, response);
                break;
            case "/schedule-transfer":
                scheduleTransfer(request, response);
                break;
            case "/cancel-scheduled":
                cancelScheduledTransfer(request, response);
                break;
            case "/admin-deposit":
                processAdminDeposit(request, response);
                break;
            case "/admin-withdraw":
                processAdminWithdraw(request, response);
                break;
            case "/admin-transfer":
                processAdminTransfer(request, response);
                break;
            case "/admin-sechuldetransfer":
                processAdminscheduleTransfer(request, response);
                break;
            case "/generate-report":
                generateReport(request, response);
                break;
            case "/create-user":
                createUser(request, response);
                break;
            case "/delete-user":
                deleteUser(request, response);
                break;
            case "/update-account":
                updateAccount(request, response);
                break;
            case "/delete-account":
                deleteAccount(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            User user = (User) request.getSession().getAttribute("user");
            if (user == null || (!"ADMIN".equals(user.getRole()) && !"TELLER".equals(user.getRole()))) {
                response.sendRedirect(request.getContextPath() + "/auth/login");
                return;
            }

            long totalAccounts = accountService.getAllAccounts().size();
            double totalBalance = accountService.getTotalBankBalance();
            int todayTransactions = accountService.getTodayTransactionsCount();

            request.setAttribute("totalAccounts", totalAccounts);
            request.setAttribute("totalBalance", totalBalance);
            request.setAttribute("todayTransactions", todayTransactions);

            request.getRequestDispatcher("/WEB-INF/admin/dashboard.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load dashboard: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void showAccounts(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("accounts", accountService.getAllAccounts());
            request.getRequestDispatcher("/WEB-INF/admin/manageAccounts.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load accounts: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/admin/dashboard.jsp").forward(request, response);
        }
    }

    private void showCreateAccountForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/admin/createAccount.jsp").forward(request, response);
    }

    private void showTransactionsForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accountNumber = request.getParameter("accountNumber");
        request.setAttribute("accountNumber", accountNumber);
        request.getRequestDispatcher("/WEB-INF/admin/transactions.jsp").forward(request, response);
    }

    private void viewTransactions(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            request.setAttribute("transactions", accountService.getAccountTransactions(accountNumber));
            request.getRequestDispatcher("/WEB-INF/admin/viewTransactions.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load transactions: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void viewScheduledTransfers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("scheduledTransfers", scheduledTransferService.getAllScheduledTransfers());
            request.getRequestDispatcher("/WEB-INF/admin/viewScheduledTransfers.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load scheduled transfers: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void createAccount(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Account account = new Account();
        account.setAccountNumber(request.getParameter("accountNumber"));
        account.setAccountType(request.getParameter("accountType"));
        account.setBalance(0.0);
        account.setCustomerName(request.getParameter("customerName"));
        account.setNicNumber(request.getParameter("nicNumber"));
        account.setAddress(request.getParameter("address"));
        account.setPhoneNumber(request.getParameter("phoneNumber"));
        account.setEmail(request.getParameter("email"));
        account.setDateOfBirth(request.getParameter("dateOfBirth"));

        try {
            accountService.createAccount(account);
            request.setAttribute("message", "Account created successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to create account: " + e.getMessage());
        }
        showCreateAccountForm(request, response);
    }

    private void processDeposit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.deposit(accountNumber, amount, description);
            request.setAttribute("message", "Deposit completed successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process deposit: " + e.getMessage());
        }
        showTransactionsForm(request, response);
    }

    private void processWithdrawal(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.withdraw(accountNumber, amount, description);
            request.setAttribute("message", "Withdrawal completed successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process withdrawal: " + e.getMessage());
        }
        showTransactionsForm(request, response);
    }

    private void processTransfer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String fromAccount = request.getParameter("fromAccount");
            String toAccount = request.getParameter("toAccount");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.transfer(fromAccount, toAccount, amount, description);
            request.setAttribute("message", "Transfer completed successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process transfer: " + e.getMessage());
        }
        showTransactionsForm(request, response);
    }

    private void scheduleTransfer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            ScheduledTransfer transfer = new ScheduledTransfer();
            transfer.setFromAccountNumber(request.getParameter("fromAccount"));
            transfer.setToAccountNumber(request.getParameter("toAccount"));
            transfer.setAmount(Double.parseDouble(request.getParameter("amount")));
            transfer.setDescription(request.getParameter("description"));

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            Date transferDate = sdf.parse(request.getParameter("transferDate"));
            transfer.setTransferDate(transferDate);

            scheduledTransferService.createScheduledTransfer(transfer);
            request.setAttribute("message", "Transfer scheduled successfully");
        } catch (ParseException e) {
            request.setAttribute("error", "Invalid date format");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to schedule transfer: " + e.getMessage());
        }
        showTransactionsForm(request, response);
        //showTransactionManagement(request, response);
    }

    private void cancelScheduledTransfer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Long transferId = Long.parseLong(request.getParameter("transferId"));
            scheduledTransferService.cancelScheduledTransfer(transferId);
            request.setAttribute("message", "Scheduled transfer cancelled successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to cancel scheduled transfer: " + e.getMessage());
        }
        viewScheduledTransfers(request, response);
    }


    private void showTransactionManagement(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("accounts", accountService.getAllAccounts());
            request.getRequestDispatcher("/WEB-INF/admin/transactionManagement.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load transaction management: " + e.getMessage());
            showDashboard(request, response);
        }
    }

    private void processAdminDeposit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.deposit(accountNumber, amount, description);
            request.setAttribute("message", "Deposit completed successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process deposit: " + e.getMessage());
        }
        showTransactionManagement(request, response);
    }

    private void processAdminWithdraw(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.withdraw(accountNumber, amount, description);
            request.setAttribute("message", "Withdrawal completed successfully");
        } catch (InsufficientFundsException e) {
            request.setAttribute("error", "Failed to process withdrawal: Insufficient funds");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process withdrawal: " + e.getMessage());
        }
        showTransactionManagement(request, response);
    }

    private void processAdminTransfer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String fromAccount = request.getParameter("fromAccount");
            String toAccount = request.getParameter("toAccount");
            double amount = Double.parseDouble(request.getParameter("amount"));
            String description = request.getParameter("description");

            accountService.transfer(fromAccount, toAccount, amount, description);
            request.setAttribute("message", "Transfer completed successfully");
        } catch (InsufficientFundsException e) {
            request.setAttribute("error", "Failed to process transfer: Insufficient funds");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to process transfer: " + e.getMessage());
        }
        showTransactionManagement(request, response);
    }

    private void processAdminscheduleTransfer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            ScheduledTransfer transfer = new ScheduledTransfer();
            transfer.setFromAccountNumber(request.getParameter("fromAccount"));
            transfer.setToAccountNumber(request.getParameter("toAccount"));
            transfer.setAmount(Double.parseDouble(request.getParameter("amount")));
            transfer.setDescription(request.getParameter("description"));

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            Date transferDate = sdf.parse(request.getParameter("transferDate"));
            transfer.setTransferDate(transferDate);

            scheduledTransferService.createScheduledTransfer(transfer);
            request.setAttribute("message", "Transfer scheduled successfully");
        } catch (ParseException e) {
            request.setAttribute("error", "Invalid date format");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to schedule transfer: " + e.getMessage());
        }
        //showTransactionsForm(request, response);
        showTransactionManagement(request, response);
    }

    private void getAccountDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            Account account = accountService.findByAccountNumber(accountNumber);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");

            if (account != null) {
                response.getWriter().write("{\"customerName\":\"" + account.getCustomerName() + "\"}");
            } else {
                response.getWriter().write("{}");
            }
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }

    private void showReports(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Path reportsPath = Paths.get("bank_reports");
            if (Files.exists(reportsPath)) {
                File[] reportFiles = reportsPath.toFile().listFiles();
                if (reportFiles != null) {
                    Arrays.sort(reportFiles, Comparator.comparingLong(File::lastModified).reversed());
                    request.setAttribute("reports", Arrays.asList(reportFiles));
                }
            }
            request.getRequestDispatcher("/WEB-INF/admin/reports.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load reports: " + e.getMessage());
            showDashboard(request, response);
        }
    }

    private void downloadReport(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String fileName = request.getParameter("file");
        if (fileName == null || fileName.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "File name is required");
            return;
        }

        Path filePath = Paths.get("bank_reports", fileName);
        if (!Files.exists(filePath)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Report not found");
            return;
        }

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        try (FileInputStream in = new FileInputStream(filePath.toFile());
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[4096];
            int length;
            while ((length = in.read(buffer)) > 0) {
                out.write(buffer, 0, length);
            }
        }
    }

    private void generateReportt(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {

            ReportGenerator reportGenerator = (ReportGenerator)
                    request.getServletContext().getAttribute("com.bank.ejb.ReportGenerator");


            if (reportGenerator == null) {
                try {
                    javax.naming.Context ctx = new javax.naming.InitialContext();
                    reportGenerator = (ReportGenerator)
                            ctx.lookup("java:module/ReportGenerator");
                } catch (Exception e) {
                    throw new ServletException("Failed to lookup ReportGenerator", e);
                }
            }

            reportGenerator.generateMonthlyReport();

            request.setAttribute("message", "Monthly report generated successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to generate report: " + e.getMessage());
        }
        showReports(request, response);
    }


    private void showCreateUserForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/admin/createUser.jsp").forward(request, response);
    }

    private void showManageUsers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<User> users = userService.getAllUsers();
            request.setAttribute("users", users);
            request.getRequestDispatcher("/WEB-INF/admin/manageUsers.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load users: " + e.getMessage());
            showDashboard(request, response);
        }
    }

    private void createUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = new User();
        user.setName(request.getParameter("name"));
        user.setMobile(request.getParameter("mobile"));
        user.setEmail(request.getParameter("email"));
        user.setUsername(request.getParameter("username"));
        user.setPassword(request.getParameter("password"));
        user.setRole(request.getParameter("role"));

        try {
            userService.createUser(user);
            request.setAttribute("message", "User created successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to create user: " + e.getMessage());
        }
        showCreateUserForm(request, response);
    }

    private void deleteUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Long userId = Long.parseLong(request.getParameter("userId"));
            userService.deleteUser(userId);
            request.setAttribute("message", "User deleted successfully");
        } catch (Exception e) {
            request.setAttribute("error", "Failed to delete user: " + e.getMessage());
        }
        showManageUsers(request, response);
    }


    private void generateReport(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String reportType = request.getParameter("reportType");

            switch (reportType) {
                case "daily":
                    reportGenerator.generateDailyReport();
                    request.setAttribute("message", "Daily report generated successfully");
                    break;
                case "weekly":
                    reportGenerator.generateWeeklyReport();
                    request.setAttribute("message", "Weekly report generated successfully");
                    break;
                case "monthly":
                    reportGenerator.generateMonthlyReport();
                    request.setAttribute("message", "Monthly report generated successfully");
                    break;
                case "annual":
                    reportGenerator.generateAnnualReport();
                    request.setAttribute("message", "Annual report generated successfully");
                    break;
                default:
                    request.setAttribute("error", "Invalid report type");
                    break;
            }
        } catch (Exception e) {
            request.setAttribute("error", "Failed to generate report: " + e.getMessage());
        }
        showReports(request, response);
    }

    private void searchAccountByNic(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String nic = request.getParameter("nic");
            if (nic == null || nic.trim().isEmpty()) {
                request.setAttribute("error", "NIC number is required for search");
                showAccounts(request, response);
                return;
            }

            Account account = accountService.findByNicNumber(nic);
            if (account != null) {
                request.setAttribute("accounts", List.of(account));
                request.getRequestDispatcher("/WEB-INF/admin/manageAccounts.jsp").forward(request, response);
            } else {
                request.setAttribute("message", "No account found with NIC: " + nic);
                showAccounts(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Failed to search account: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void showEditAccountForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            if (accountNumber == null || accountNumber.trim().isEmpty()) {
                request.setAttribute("error", "Account number is required");
                showAccounts(request, response);
                return;
            }

            Account account = accountService.findByAccountNumber(accountNumber);
            if (account == null) {
                request.setAttribute("error", "Account not found");
                showAccounts(request, response);
                return;
            }

            request.setAttribute("account", account);
            request.getRequestDispatcher("/WEB-INF/admin/editAccount.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load account for editing: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void viewAccountDetails(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            if (accountNumber == null || accountNumber.trim().isEmpty()) {
                request.setAttribute("error", "Account number is required");
                showAccounts(request, response);
                return;
            }

            Account account = accountService.findByAccountNumber(accountNumber);
            if (account == null) {
                request.setAttribute("error", "Account not found");
                showAccounts(request, response);
                return;
            }

            request.setAttribute("account", account);
            request.getRequestDispatcher("/WEB-INF/admin/viewAccount.jsp").forward(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to load account details: " + e.getMessage());
            showAccounts(request, response);
        }
    }

    private void updateAccount(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            if (accountNumber == null || accountNumber.trim().isEmpty()) {
                request.setAttribute("error", "Account number is required");
                showEditAccountForm(request, response);
                return;
            }

            Account account = accountService.findByAccountNumber(accountNumber);
            if (account == null) {
                request.setAttribute("error", "Account not found");
                showAccounts(request, response);
                return;
            }

            String accountType = request.getParameter("accountType");
            String customerName = request.getParameter("customerName");
            String nicNumber = request.getParameter("nicNumber");

            if (accountType == null || accountType.trim().isEmpty() ||
                    customerName == null || customerName.trim().isEmpty() ||
                    nicNumber == null || nicNumber.trim().isEmpty()) {
                request.setAttribute("error", "Required fields are missing");
                request.setAttribute("account", account);
                showEditAccountForm(request, response);
                return;
            }

            account.setAccountType(accountType);
            account.setCustomerName(customerName);
            account.setNicNumber(nicNumber);
            account.setAddress(request.getParameter("address"));
            account.setPhoneNumber(request.getParameter("phoneNumber"));
            account.setEmail(request.getParameter("email"));
            account.setDateOfBirth(request.getParameter("dateOfBirth"));

            account = accountService.updateAccount(account);

            request.setAttribute("message", "Account updated successfully");
            request.setAttribute("account", account);
            showEditAccountForm(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to update account: " + (e.getMessage() != null ? e.getMessage() : "Unknown error"));
            showAccounts(request, response);
        }
    }

    private void deleteAccount(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String accountNumber = request.getParameter("accountNumber");
            if (accountNumber == null || accountNumber.trim().isEmpty()) {
                request.setAttribute("error", "Account number is required");
                showAccounts(request, response);
                return;
            }

            boolean deleted = accountService.deleteAccount(accountNumber);

            if (deleted) {
                request.setAttribute("message", "Account deleted successfully");
            } else {
                request.setAttribute("error", "Failed to delete account");
            }

            showAccounts(request, response);
        } catch (BankingException e) {
            request.setAttribute("error", "Failed to delete account: " + e.getMessage());
            showAccounts(request, response);
        } catch (Exception e) {
            request.setAttribute("error", "Failed to delete account: " + e.getMessage());
            showAccounts(request, response);
        }
    }
}




