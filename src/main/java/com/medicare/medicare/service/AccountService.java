package com.medicare.medicare.service;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.MedecinRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.model.Role;
import com.medicare.medicare.model.UserAccount;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * Shared account lifecycle operations (safe deletion, session synchronization, logout).
 */
@Service
public class AccountService {

    public static final String PRIMARY_ADMIN_EMAIL = "admin@medicare.tn";

    private final UserAccountRepository accounts;
    private final MedecinRepository doctors;
    private final PatientRepository patients;
    private final ConsultationRepository consultations;
    private final UserDetailsService userDetailsService;

    public AccountService(UserAccountRepository accounts,
                          MedecinRepository doctors,
                          PatientRepository patients,
                          ConsultationRepository consultations,
                          UserDetailsService userDetailsService) {
        this.accounts = accounts;
        this.doctors = doctors;
        this.patients = patients;
        this.consultations = consultations;
        this.userDetailsService = userDetailsService;
    }

    public Medecin requireMedecin(Authentication auth) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        if (account.getMedecin() == null) {
            throw new IllegalStateException("Aucun profil médecin associé à ce compte.");
        }
        return account.getMedecin();
    }

    public boolean isPrimaryAdmin(UserAccount account) {
        return account != null && PRIMARY_ADMIN_EMAIL.equalsIgnoreCase(account.getEmail());
    }

    /**
     * Deletes a UserAccount and safely unlinks or removes its associated profile entity.
     */
    @Transactional
    public void deleteAccountWithProfile(UserAccount account) {
        if (isPrimaryAdmin(account)) {
            throw new IllegalStateException("L'administrateur principal est protégé et ne peut pas être supprimé.");
        }
        if (account.getRole() == Role.MEDECIN && account.getMedecin() != null) {
            Medecin medecin = account.getMedecin();
            List<Consultation> linked = consultations.findByMedecinId(medecin.getId());
            for (Consultation c : linked) {
                c.setMedecin(null);
            }
            consultations.saveAll(linked);
            List<Patient> createdPatients = patients.findByCreatedByMedecinId(medecin.getId());
            for (Patient p : createdPatients) {
                p.setCreatedByMedecin(null);
            }
            patients.saveAll(createdPatients);
            account.setMedecin(null);
            accounts.delete(account);
            doctors.delete(medecin);
            return;
        }
        if (account.getRole() == Role.PATIENT && account.getPatient() != null) {
            Patient patient = account.getPatient();
            account.setPatient(null);
            accounts.delete(account);
            patients.delete(patient);
            return;
        }
        accounts.delete(account);
    }

    /**
     * Keeps the active Spring Security session aligned when the logged-in user edits their own email.
     */
    public void refreshAuthentication(String newEmail, HttpServletRequest request) {
        Authentication current = SecurityContextHolder.getContext().getAuthentication();
        if (current == null) {
            return;
        }
        UserDetails details = userDetailsService.loadUserByUsername(newEmail);
        UsernamePasswordAuthenticationToken updated = new UsernamePasswordAuthenticationToken(
                details, details.getPassword(), details.getAuthorities());
        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(updated);
        SecurityContextHolder.setContext(context);
        request.getSession(true).setAttribute(
                HttpSessionSecurityContextRepository.SPRING_SECURITY_CONTEXT_KEY, context);
    }

    public void logoutCurrentUser(HttpServletRequest request, HttpServletResponse response) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        new SecurityContextLogoutHandler().logout(request, response, auth);
    }
}
