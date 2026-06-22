package com.bank.ejb;

import com.bank.entity.Account;
import com.bank.entity.Transaction;
import jakarta.ejb.Schedule;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
public class InterestCalculator {
    private static final Logger logger = Logger.getLogger(InterestCalculator.class.getName());

    @PersistenceContext
    private EntityManager em;

    private static final double DAILY_INTEREST_RATE = 0.0001;
    private static final double MONTHLY_INTEREST_RATE = 0.003;
    private static final double YEARLY_INTEREST_RATE = 0.0365;

    @Schedule(hour = "0", minute = "0", second = "0", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void calculateDailyInterest() {
        try {
            List<Account> savingsAccounts = getSavingsAccounts();

            for (Account account : savingsAccounts) {
                double interest = calculateCompoundInterest(account.getBalance(), DAILY_INTEREST_RATE, 1);
                applyInterest(account, interest, "DAILY");
            }

            logger.info("Daily interest calculation completed for " + savingsAccounts.size() + " accounts");
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to calculate daily interest", e);
        }
    }


    @Schedule(dayOfMonth = "1", hour = "12", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void calculateMonthlyInterest() {
        try {
            List<Account> savingsAccounts = getSavingsAccounts();

            for (Account account : savingsAccounts) {
                double interest = calculateCompoundInterest(account.getBalance(), MONTHLY_INTEREST_RATE, 1);
                applyInterest(account, interest, "MONTHLY");
            }

            logger.info("Monthly interest calculation completed for " + savingsAccounts.size() + " accounts");
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to calculate monthly interest", e);
        }
    }

    @Schedule(month = "1", dayOfMonth = "1", hour = "12", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void calculateYearlyInterest() {
        try {
            List<Account> savingsAccounts = getSavingsAccounts();

            for (Account account : savingsAccounts) {
                double interest = calculateCompoundInterest(account.getBalance(), YEARLY_INTEREST_RATE, 1);
                applyInterest(account, interest, "YEARLY");
            }

            logger.info("Yearly interest calculation completed for " + savingsAccounts.size() + " accounts");
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to calculate yearly interest", e);
        }
    }

    private List<Account> getSavingsAccounts() {
        return em.createQuery(
                        "SELECT a FROM Account a WHERE a.accountType = 'SAVINGS'", Account.class)
                .getResultList();
    }


    private double calculateCompoundInterest(double principal, double rate, int periods) {
        return principal * Math.pow(1 + rate, periods) - principal;
    }


    private void applyInterest(Account account, double interest, String interestType) {
        if (interest <= 0) {
            return;
        }

        account.setBalance(account.getBalance() + interest);

        Transaction transaction = new Transaction();
        transaction.setAmount(interest);
        transaction.setTransactionType("INTEREST");
        transaction.setToAccount(account);
        transaction.setDescription(interestType + " interest credit");
        em.persist(transaction);
    }
}