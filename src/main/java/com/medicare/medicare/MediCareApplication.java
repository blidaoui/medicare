package com.medicare.medicare;

import com.medicare.medicare.dao.MedecinRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Role;
import com.medicare.medicare.model.UserAccount;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.security.crypto.password.PasswordEncoder;

@SpringBootApplication
public class MediCareApplication {
    public static void main(String[] args) { SpringApplication.run(MediCareApplication.class, args); }

    @Bean CommandLineRunner init(MedecinRepository doctors, UserAccountRepository accounts, PasswordEncoder encoder) {
        return args -> {
            Medecin doctor = doctors.findAll().stream().findFirst().orElseGet(() -> {
                Medecin m = new Medecin(); m.setNom("Ben Salah"); m.setPrenom("Karim");
                m.setSpecialite("Médecine générale"); m.setEmail("medecin@medicare.tn"); return doctors.save(m);
            });
            if (!accounts.existsByEmailIgnoreCase("admin@medicare.tn")) {
                UserAccount a = new UserAccount(); a.setEmail("admin@medicare.tn");
                a.setPassword(encoder.encode("Admin@123")); a.setRole(Role.ADMIN); accounts.save(a);
            }
            if (!accounts.existsByEmailIgnoreCase(doctor.getEmail())) {
                UserAccount d = new UserAccount(); d.setEmail(doctor.getEmail());
                d.setPassword(encoder.encode("Medecin@123")); d.setRole(Role.MEDECIN); d.setMedecin(doctor); accounts.save(d);
            }
        };
    }
}
