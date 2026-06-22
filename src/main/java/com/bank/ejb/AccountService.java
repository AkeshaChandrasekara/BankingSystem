package com.bank.ejb;

import com.bank.entity.Account;
import com.bank.entity.Transaction;
import com.bank.exception.BankingException;
import com.bank.exception.InsufficientFundsException;
import jakarta.annotation.security.DeclareRoles;
import jakarta.annotation.security.PermitAll;
import jakarta.annotation.security.RolesAllowed;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.interceptor.Interceptors;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.util.Date;
import java.util.List;


@Stateless

@Interceptors(TransactionInterceptor.class)
public class AccountService {
    @PersistenceContext
    private EntityManager em;


    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Account createAccount(Account account) throws BankingException {
        try {

            if (account == null) {
                throw new BankingException("Account cannot be null");
            }
            if (account.getAccountNumber() == null || account.getAccountNumber().isEmpty()) {
                throw new BankingException("Account number is required");
            }
            if (account.getAccountType() == null || account.getAccountType().isEmpty()) {
                throw new BankingException("Account type is required");
            }
            if (account.getCustomerName() == null || account.getCustomerName().isEmpty()) {
                throw new BankingException("Customer name is required");
            }
            if (account.getNicNumber() == null || account.getNicNumber().isEmpty()) {
                throw new BankingException("NIC number is required");
            }


            if (findByAccountNumber(account.getAccountNumber()) != null) {
                throw new BankingException("Account number already exists");
            }

            if (findByNicNumber(account.getNicNumber()) != null) {
                throw new BankingException("NIC number already associated with another account");
            }

            account.setCreatedAt(new Date());

            if (account.getBalance() < 0) {
                account.setBalance(0.0);
            }

            em.persist(account);
            return account;
        } catch (BankingException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to create account", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public Account findByAccountNumber(String accountNumber) {
        try {
            return em.createQuery("SELECT a FROM Account a WHERE a.accountNumber = :accountNumber", Account.class)
                    .setParameter("accountNumber", accountNumber)
                    .getSingleResult();
        } catch (Exception e) {
            return null;
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public Account findByNicNumber(String nicNumber) {
        try {
            return em.createQuery("SELECT a FROM Account a WHERE a.nicNumber = :nicNumber", Account.class)
                    .setParameter("nicNumber", nicNumber)
                    .getSingleResult();
        } catch (Exception e) {
            return null;
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<Account> getAllAccounts() {
        return em.createQuery("SELECT a FROM Account a ORDER BY a.createdAt DESC", Account.class)
                .getResultList();
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public double getTotalBankBalance() {
        try {
            Double total = em.createQuery(
                            "SELECT SUM(a.balance) FROM Account a", Double.class)
                    .getSingleResult();
            return total != null ? total : 0.0;
        } catch (Exception e) {
            return 0.0;
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public int getTodayTransactionsCount() {
        try {
            Date today = new Date();
            Date startOfDay = new Date(today.getYear(), today.getMonth(), today.getDate());

            Long count = em.createQuery(
                            "SELECT COUNT(t) FROM Transaction t WHERE t.createdAt >= :startOfDay", Long.class)
                    .setParameter("startOfDay", startOfDay)
                    .getSingleResult();
            return count != null ? count.intValue() : 0;
        } catch (Exception e) {
            return 0;
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public Account findAccountById(Long accountId) {
        return em.find(Account.class, accountId);
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Account deposit(String accountNumber, double amount, String description) throws BankingException {
        if (amount <= 0) {
            throw new BankingException("Deposit amount must be positive");
        }

        try {
            Account account = findByAccountNumber(accountNumber);
            if (account == null) {
                throw new BankingException("Account not found");
            }

            account.setBalance(account.getBalance() + amount);

            Transaction transaction = new Transaction();
            transaction.setAmount(amount);
            transaction.setTransactionType("DEPOSIT");
            transaction.setToAccount(account);
            transaction.setDescription(description);
            transaction.setCreatedAt(new Date());
            em.persist(transaction);

            return account;
        } catch (Exception e) {
            throw new BankingException("Failed to deposit", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Account withdraw(String accountNumber, double amount, String description) throws BankingException, InsufficientFundsException {
        if (amount <= 0) {
            throw new BankingException("Withdrawal amount must be positive");
        }

        try {
            Account account = findByAccountNumber(accountNumber);
            if (account == null) {
                throw new BankingException("Account not found");
            }

            if (account.getBalance() < amount) {
                throw new InsufficientFundsException();
            }

            account.setBalance(account.getBalance() - amount);

            Transaction transaction = new Transaction();
            transaction.setAmount(amount);
            transaction.setTransactionType("WITHDRAWAL");
            transaction.setFromAccount(account);
            transaction.setDescription(description);
            transaction.setCreatedAt(new Date());
            em.persist(transaction);

            return account;
        } catch (InsufficientFundsException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to withdraw", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void transfer(String fromAccountNumber, String toAccountNumber, double amount, String description)
            throws BankingException, InsufficientFundsException {
        if (amount <= 0) {
            throw new BankingException("Transfer amount must be positive");
        }

        try {
            Account fromAccount = findByAccountNumber(fromAccountNumber);
            Account toAccount = findByAccountNumber(toAccountNumber);

            if (fromAccount == null || toAccount == null) {
                throw new BankingException("One or both accounts not found");
            }

            if (fromAccount.getBalance() < amount) {
                throw new InsufficientFundsException();
            }

            fromAccount.setBalance(fromAccount.getBalance() - amount);
            toAccount.setBalance(toAccount.getBalance() + amount);

            Transaction transaction = new Transaction();
            transaction.setAmount(amount);
            transaction.setTransactionType("TRANSFER");
            transaction.setFromAccount(fromAccount);
            transaction.setToAccount(toAccount);
            transaction.setDescription(description);
            transaction.setCreatedAt(new Date());
            em.persist(transaction);
        } catch (InsufficientFundsException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to transfer", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<Transaction> getAccountTransactions(String accountNumber) {
        return em.createQuery(
                        "SELECT t FROM Transaction t WHERE t.fromAccount.accountNumber = :accountNumber OR t.toAccount.accountNumber = :accountNumber ORDER BY t.createdAt DESC",
                        Transaction.class)
                .setParameter("accountNumber", accountNumber)
                .getResultList();
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public Account updateAccount(Account account) throws BankingException {
        try {
            if (account == null) {
                throw new BankingException("Account cannot be null");
            }

            Account existingAccount = findByAccountNumber(account.getAccountNumber());
            if (existingAccount == null) {
                throw new BankingException("Account not found");
            }

            if (!existingAccount.getNicNumber().equals(account.getNicNumber())) {
                Account accountWithNewNic = findByNicNumber(account.getNicNumber());
                if (accountWithNewNic != null) {
                    throw new BankingException("NIC number already associated with another account");
                }
            }


            return em.merge(account);
        } catch (BankingException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to update account", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public boolean deleteAccount(String accountNumber) throws BankingException {
        try {
            if (accountNumber == null || accountNumber.trim().isEmpty()) {
                throw new BankingException("Account number is required");
            }

            Account account = findByAccountNumber(accountNumber);
            if (account == null) {
                throw new BankingException("Account not found");
            }

            if (account.getBalance() > 0) {
                throw new BankingException("Cannot delete account with balance");
            }

            List<Transaction> transactions = getAccountTransactions(accountNumber);
            if (!transactions.isEmpty()) {
                throw new BankingException("Cannot delete account with transaction history");
            }


            em.remove(account);
            return true;
        } catch (BankingException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to delete account", e);
        }
    }
}