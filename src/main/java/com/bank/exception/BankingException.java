

package com.bank.exception;
import jakarta.ejb.ApplicationException;

@ApplicationException(rollback = true)
public class BankingException extends Exception {
    public BankingException() { super(); }
    public BankingException(String message) { super(message); }
    public BankingException(String message, Throwable cause) { super(message, cause); }
}


