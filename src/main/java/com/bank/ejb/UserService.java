package com.bank.ejb;

import com.bank.entity.User;
import com.bank.exception.BankingException;
import com.bank.util.EmailService;
import jakarta.ejb.EJB;
import jakarta.ejb.Stateless;
import jakarta.ejb.TransactionAttribute;
import jakarta.ejb.TransactionAttributeType;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import jakarta.persistence.TypedQuery;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@Stateless
public class UserService {
    private static final Logger logger = Logger.getLogger(UserService.class.getName());

    @PersistenceContext
    private EntityManager em;

    @Inject
    private EmailService emailService;

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public User createUser(User user) throws BankingException {
        try {

            if (user.getUsername() == null || user.getUsername().isEmpty() ||
                    user.getPassword() == null || user.getPassword().isEmpty() ||
                    user.getEmail() == null || user.getEmail().isEmpty()) {
                throw new BankingException("Username, password, and email are required");
            }

            if (findByUsername(user.getUsername()) != null) {
                throw new BankingException("Username already exists");
            }


            em.persist(user);
            em.flush();

          //  sendCredentialsEmail(user);

            logger.log(Level.INFO, "Created new user: {0}", user.getUsername());
            return user;
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to create user: " + e.getMessage(), e);
            throw new BankingException("Failed to create user", e);
        }
    }


    @TransactionAttribute(TransactionAttributeType.REQUIRES_NEW)
    private void sendCredentialsEmail(User user) {
        try {
            String subject = "Your Banking Account Credentials";
            String body = String.format(
                    "Dear %s,%n%n" +
                            "Your banking account has been created with the following credentials:%n" +
                            "Username: %s%n" +
                            "Password: %s%n%n" +
                            "Please login at [Bank URL] and change your password immediately.%n%n" +
                            "Best regards,%nThe Banking Team",
                    user.getName(), user.getUsername(), user.getPassword());

            emailService.sendEmail(user.getEmail(), subject, body);
            logger.log(Level.INFO, "Sent credentials email to: {0}", user.getEmail());
        } catch (Exception e) {
            logger.log(Level.WARNING, "Failed to send credentials email to " + user.getEmail(), e);

        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public User findByUsername(String username) {
        try {
            TypedQuery<User> query = em.createQuery(
                    "SELECT u FROM User u WHERE u.username = :username", User.class);
            query.setParameter("username", username);
            return query.getSingleResult();
        } catch (Exception e) {
            logger.log(Level.FINE, "User not found: {0}", username);
            return null;
        }
    }

    @TransactionAttribute(TransactionAttributeType.SUPPORTS)
    public List<User> getAllUsers() {
        try {
            TypedQuery<User> query = em.createQuery(
                    "SELECT u FROM User u ORDER BY u.name", User.class);
            return query.getResultList();
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to retrieve users", e);
            try {
                throw new BankingException("Failed to retrieve users", e);
            } catch (BankingException ex) {
                throw new RuntimeException(ex);
            }
        }
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void deleteUser(Long userId) throws BankingException {
        try {
            User user = em.find(User.class, userId);
            if (user != null) {
                em.remove(user);
                logger.log(Level.INFO, "Deleted user with ID: {0}", userId);
            }
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to delete user with ID: " + userId, e);
            throw new BankingException("Failed to delete user", e);
        }
    }

    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public User updateUser(User user) throws BankingException {
        try {
            if (user.getId() == null) {
                throw new BankingException("User ID is required for update");
            }

            User existing = em.find(User.class, user.getId());
            if (existing == null) {
                throw new BankingException("User not found");
            }


            existing.setName(user.getName());
            existing.setEmail(user.getEmail());
            existing.setMobile(user.getMobile());
            existing.setRole(user.getRole());

            return em.merge(existing);
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to update user: " + user.getId(), e);
            throw new BankingException("Failed to update user", e);
        }
    }


    @TransactionAttribute(TransactionAttributeType.REQUIRED)
    public void changePassword(Long userId, String newPassword) throws BankingException {
        try {
            User user = em.find(User.class, userId);
            if (user == null) {
                throw new BankingException("User not found");
            }

            user.setPassword(newPassword);
            em.merge(user);
            logger.log(Level.INFO, "Changed password for user ID: {0}", userId);
        } catch (Exception e) {
            logger.log(Level.SEVERE, "Failed to change password for user: " + userId, e);
            throw new BankingException("Failed to change password", e);
        }
    }
}