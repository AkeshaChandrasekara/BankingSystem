package com.bank.util;

import jakarta.ejb.Stateless;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

@Stateless
public class EmailService {
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String USERNAME = "akeshanawanjali23@gmail.com";
    private static final String PASSWORD = "xfdg dsqp takk aign";


    public void sendEmail(String to, String subject, String body) {
        Properties props = new Properties();
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.ssl.trust", SMTP_HOST);



        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(USERNAME, PASSWORD);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(body);

            new Thread(() -> {
                try {
                    Transport.send(message);
                } catch (MessagingException e) {
                    System.err.println("Failed to send email to " + to + ": " + e.getMessage());
                }
            }).start();

        } catch (MessagingException e) {
            System.err.println("Failed to prepare email: " + e.getMessage());
            throw new RuntimeException("Failed to prepare email", e);
        }

    }
}