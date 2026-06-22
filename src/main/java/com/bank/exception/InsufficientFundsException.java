package com.bank.exception;
import jakarta.ejb.ApplicationException;

@ApplicationException(rollback = true)
public class InsufficientFundsException extends BankingException {
    public InsufficientFundsException() { super("Insufficient funds"); }
    public InsufficientFundsException(String message) { super(message); }
}