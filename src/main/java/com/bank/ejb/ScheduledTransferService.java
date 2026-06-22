package com.bank.ejb;

import com.bank.entity.Account;
import com.bank.entity.ScheduledTransfer;
import com.bank.entity.Transaction;
import com.bank.exception.BankingException;
import com.bank.exception.InsufficientFundsException;
import jakarta.ejb.EJB;
import jakarta.ejb.Schedule;
import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import java.util.Date;
import java.util.List;
import java.util.logging.Logger;

@Stateless
public class ScheduledTransferService {
    private static final Logger logger = Logger.getLogger(ScheduledTransferService.class.getName());

    @PersistenceContext
    private EntityManager em;

    @EJB
    private AccountService accountService;

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public ScheduledTransfer createScheduledTransfer(ScheduledTransfer transfer) throws BankingException {
        try {
            Account fromAccount = accountService.findByAccountNumber(transfer.getFromAccountNumber());
            Account toAccount = accountService.findByAccountNumber(transfer.getToAccountNumber());

            if (fromAccount == null || toAccount == null) {
                throw new BankingException("One or both accounts not found");
            }

            transfer.setCreatedAt(new Date());
            transfer.setStatus("SCHEDULED");
            em.persist(transfer);

            return transfer;
        } catch (Exception e) {
            throw new BankingException("Failed to schedule transfer", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<ScheduledTransfer> getAllScheduledTransfers() {
        return em.createQuery(
                        "SELECT t FROM ScheduledTransfer t ORDER BY t.transferDate ASC",
                        ScheduledTransfer.class)
                .getResultList();
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void cancelScheduledTransfer(Long transferId) throws BankingException {
        try {
            ScheduledTransfer transfer = em.find(ScheduledTransfer.class, transferId);
            if (transfer != null) {
                if ("SCHEDULED".equals(transfer.getStatus())) {
                    transfer.setStatus("CANCELLED");
                    em.merge(transfer);
                } else {
                    throw new BankingException("Only scheduled transfers can be cancelled");
                }
            } else {
                throw new BankingException("Scheduled transfer not found");
            }
        } catch (BankingException e) {
            throw e;
        } catch (Exception e) {
            throw new BankingException("Failed to cancel scheduled transfer", e);
        }
    }

    @Schedule(minute = "*/5", hour = "*", persistent = false)
    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    public void processScheduledTransfers() {
        Date now = new Date();
        List<ScheduledTransfer> transfers = em.createQuery(
                        "SELECT t FROM ScheduledTransfer t WHERE t.transferDate <= :now AND t.status = 'SCHEDULED'",
                        ScheduledTransfer.class)
                .setParameter("now", now)
                .getResultList();

        for (ScheduledTransfer transfer : transfers) {
            try {
                accountService.transfer(
                        transfer.getFromAccountNumber(),
                        transfer.getToAccountNumber(),
                        transfer.getAmount(),
                        transfer.getDescription());

                transfer.setStatus("COMPLETED");
                transfer.setProcessedAt(new Date());
                em.merge(transfer);

                logger.info("Processed scheduled transfer: " + transfer.getId());
            } catch (InsufficientFundsException e) {
                transfer.setStatus("FAILED");
                transfer.setFailureReason("Insufficient funds");
                em.merge(transfer);
                logger.warning("Failed scheduled transfer due to insufficient funds: " + transfer.getId());
            } catch (Exception e) {
                transfer.setStatus("FAILED");
                transfer.setFailureReason(e.getMessage());
                em.merge(transfer);
                logger.severe("Failed scheduled transfer: " + transfer.getId() + " - " + e.getMessage());
            }
        }
    }
}