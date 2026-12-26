package com.medicare.medicare.messaging;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.event.EventListener;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.security.authentication.event.AuthenticationSuccessEvent;
import org.springframework.stereotype.Component;

@Component
public class LoginEvents {

    private static final Logger log = LoggerFactory.getLogger(LoginEvents.class);
    private static final String TOPIC = "medicare-logins";

    private final KafkaTemplate<String, String> kafka;

    public LoginEvents(KafkaTemplate<String, String> kafka) {
        this.kafka = kafka;
    }

    @EventListener
    public void onLogin(AuthenticationSuccessEvent event) {
        try {
            kafka.send(TOPIC, event.getAuthentication().getName());
        } catch (RuntimeException e) {
            log.warn("Message Kafka non envoye", e);
        }
    }

    @KafkaListener(topics = TOPIC)
    public void receive(String email) {
        log.info("Notification Kafka : connexion de {}", email);
    }
}
