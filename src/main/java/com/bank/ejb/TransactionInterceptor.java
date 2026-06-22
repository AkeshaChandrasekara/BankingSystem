package com.bank.ejb;

import jakarta.interceptor.AroundInvoke;
import jakarta.interceptor.InvocationContext;
import java.util.logging.Logger;

public class TransactionInterceptor {
    private static final Logger logger = Logger.getLogger(TransactionInterceptor.class.getName());

    @AroundInvoke
    public Object monitorTransaction(InvocationContext context) throws Exception {
        String methodName = context.getMethod().getName();

        logger.info(() -> "START: " + methodName);

        try {
            Object result = context.proceed();
            logger.info(() -> "SUCCESS: " + methodName);
            return result;
        } catch (Exception e) {
            logger.severe(() -> "FAILED: " + methodName + " - " + e.toString());
            throw e;
        }
    }
}

