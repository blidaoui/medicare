package com.medicare.medicare.controller;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.MedecinRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.model.Statut;
import com.medicare.medicare.model.UserAccount;
import com.medicare.medicare.service.AccountService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Controller
@RequestMapping("/patient")
public class EspacePatientController {

    private final PatientRepository patientRepo;
    private final ConsultationRepository consultationRepo;
    private final MedecinRepository medecinRepo;
    private final UserAccountRepository accounts;
    private final PasswordEncoder encoder;
    private final AccountService accountService;

    public EspacePatientController(PatientRepository patientRepo,
                                   ConsultationRepository consultationRepo,
                                   MedecinRepository medecinRepo,
                                   UserAccountRepository accounts,
                                   PasswordEncoder encoder,
                                   AccountService accountService) {
        this.patientRepo = patientRepo;
        this.consultationRepo = consultationRepo;
        this.medecinRepo = medecinRepo;
        this.accounts = accounts;
        this.encoder = encoder;
        this.accountService = accountService;
    }

    @GetMapping
    public String espace() {
        return "redirect:/patient/dashboard";
    }

    @GetMapping("/{id}/rendezvous")
    public String rendezvous(@PathVariable Long id,
                             @RequestParam(required = false) Long medecinId,
                             Authentication auth,
                             Model model) {
        Patient patient = ownPatient(id, auth);
        List<Consultation> all = consultationRepo.findByPatientIdOrderByDateConsultationDescHeureDesc(id);
        List<Consultation> filtered = (medecinId != null)
                ? consultationRepo.findByPatientIdAndMedecinIdOrderByDateConsultationDescHeureDesc(id, medecinId)
                : all;

        Map<String, List<Consultation>> historyByDoctor = new LinkedHashMap<>();
        for (Consultation c : all) {
            String key = formatDoctorLabel(c.getMedecin());
            historyByDoctor.computeIfAbsent(key, k -> new ArrayList<>()).add(c);
        }

        model.addAttribute("patientCourant", patient);
        model.addAttribute("consultations", filtered);
        model.addAttribute("historyByDoctor", historyByDoctor);
        model.addAttribute("medecins", medecinRepo.findAll());
        model.addAttribute("selectedMedecinId", medecinId);
        return "patient/rendezvous";
    }

    @GetMapping("/{id}/demande")
    public String formulaireDemande(@PathVariable Long id,
                                    @RequestParam(required = false) Long medecinId,
                                    Authentication auth,
                                    Model model) {
        Patient patient = ownPatient(id, auth);
        Consultation consultation = new Consultation();
        consultation.setPatient(patient);
        if (medecinId != null) {
            medecinRepo.findById(medecinId).ifPresent(consultation::setMedecin);
        }
        model.addAttribute("patientCourant", patient);
        model.addAttribute("consultation", consultation);
        model.addAttribute("medecins", medecinRepo.findAll());
        return "patient/demande";
    }

    @PostMapping("/{id}/demande")
    public String demander(@PathVariable Long id,
                           @RequestParam(required = false) Long medecinId,
                           Authentication auth,
                           @Valid @ModelAttribute("consultation") Consultation consultation,
                           BindingResult result,
                           Model model,
                           RedirectAttributes ra) {
        Patient patient = ownPatient(id, auth);
        if (result.hasErrors()) {
            model.addAttribute("patientCourant", patient);
            model.addAttribute("medecins", medecinRepo.findAll());
            return "patient/demande";
        }
        Long chosenDoctorId = medecinId != null
                ? medecinId
                : (consultation.getMedecin() != null ? consultation.getMedecin().getId() : null);

        Medecin chosenDoctor = (chosenDoctorId != null)
                ? medecinRepo.findById(chosenDoctorId).orElseGet(this::firstDoctorOrThrow)
                : firstDoctorOrThrow();

        consultation.setId(null);
        consultation.setPatient(patient);
        consultation.setMedecin(chosenDoctor);
        consultation.setStatut(Statut.DEMANDEE);
        consultationRepo.save(consultation);
        ra.addFlashAttribute("message", "Votre demande de consultation avec Dr. " + chosenDoctor.getNomComplet() + " a été envoyée.");
        return "redirect:/patient/" + id + "/rendezvous";
    }

    @PostMapping("/{patientId}/annuler/{consultationId}")
    public String annuler(@PathVariable Long patientId,
                          @PathVariable Long consultationId,
                          Authentication auth,
                          RedirectAttributes ra) {
        ownPatient(patientId, auth);
        Consultation consultation = consultationRepo.findById(consultationId)
                .orElseThrow(() -> new IllegalArgumentException("Consultation introuvable"));
        if (!consultation.getPatient().getId().equals(patientId)) {
            throw new IllegalArgumentException("Accès interdit");
        }
        if (consultation.getStatut() == Statut.DEMANDEE) {
            consultation.setStatut(Statut.ANNULEE);
            consultationRepo.save(consultation);
            ra.addFlashAttribute("message", "Votre demande a été annulée.");
        }
        return "redirect:/patient/" + patientId + "/rendezvous";
    }

    @GetMapping("/profile")
    public String profile(Authentication auth, Model model) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        if (account.getPatient() == null) {
            return "redirect:/access-denied";
        }
        model.addAttribute("profile", PatientProfileForm.from(account));
        model.addAttribute("patientCourant", account.getPatient());
        return "patient/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(@Valid @ModelAttribute("profile") PatientProfileForm form,
                                BindingResult errors,
                                Authentication auth,
                                HttpServletRequest request,
                                Model model,
                                RedirectAttributes ra) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        Patient patient = account.getPatient();
        if (patient == null) {
            return "redirect:/access-denied";
        }

        String newEmail = form.getEmail() != null ? form.getEmail().trim().toLowerCase(Locale.ROOT) : null;
        if (newEmail != null && accounts.existsByEmailIgnoreCaseAndIdNot(newEmail, account.getId())) {
            errors.rejectValue("email", "duplicate", "Cette adresse e-mail est déjà utilisée.");
        }
        if (form.getNewPassword() != null && !form.getNewPassword().isBlank() && form.getNewPassword().length() < 8) {
            errors.rejectValue("newPassword", "size", "Le mot de passe doit contenir au moins 8 caractères.");
        }
        if (errors.hasErrors()) {
            model.addAttribute("patientCourant", patient);
            return "patient/profile";
        }

        patient.setNom(form.getNom().trim());
        patient.setPrenom(form.getPrenom().trim());
        patient.setDateNaissance(form.getDateNaissance());
        patient.setTelephone(trimOrNull(form.getTelephone()));
        patient.setAdresse(trimOrNull(form.getAdresse()));
        patient.setEmail(newEmail);
        patientRepo.save(patient);

        account.setEmail(newEmail);
        if (form.getNewPassword() != null && !form.getNewPassword().isBlank()) {
            account.setPassword(encoder.encode(form.getNewPassword()));
        }
        accounts.save(account);
        accountService.refreshAuthentication(newEmail, request);

        ra.addFlashAttribute("message", "Votre profil a été mis à jour avec succès.");
        return "redirect:/patient/profile";
    }

    @PostMapping("/profile/delete")
    public String deleteProfile(Authentication auth,
                                HttpServletRequest request,
                                HttpServletResponse response) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        accountService.deleteAccountWithProfile(account);
        accountService.logoutCurrentUser(request, response);
        return "redirect:/?deleted";
    }

    private Medecin firstDoctorOrThrow() {
        return medecinRepo.findAll().stream().findFirst()
                .orElseThrow(() -> new IllegalStateException("Aucun médecin n'est enregistré."));
    }

    private String formatDoctorLabel(Medecin m) {
        if (m == null) {
            return "Médecin non assigné";
        }
        String spec = (m.getSpecialite() != null && !m.getSpecialite().isBlank())
                ? " · " + m.getSpecialite() : "";
        return "Dr. " + m.getNomComplet() + spec;
    }

    private Patient ownPatient(Long id, Authentication auth) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        if (account.getPatient() == null || !account.getPatient().getId().equals(id)) {
            throw new org.springframework.security.access.AccessDeniedException("Accès interdit");
        }
        return patientRepo.findById(id).orElseThrow();
    }

    private String trimOrNull(String v) {
        return (v == null || v.isBlank()) ? null : v.trim();
    }

    public static class PatientProfileForm {
        @NotBlank(message = "Le nom est obligatoire")
        private String nom;
        @NotBlank(message = "Le prénom est obligatoire")
        private String prenom;
        @Past(message = "La date de naissance doit être dans le passé")
        @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
        private LocalDate dateNaissance;
        private String telephone;
        private String adresse;
        @Email(message = "E-mail invalide")
        @NotBlank(message = "L'e-mail est obligatoire")
        private String email;
        private String newPassword;

        public static PatientProfileForm from(UserAccount account) {
            PatientProfileForm f = new PatientProfileForm();
            f.setEmail(account.getEmail());
            if (account.getPatient() != null) {
                Patient p = account.getPatient();
                f.setNom(p.getNom());
                f.setPrenom(p.getPrenom());
                f.setDateNaissance(p.getDateNaissance());
                f.setTelephone(p.getTelephone());
                f.setAdresse(p.getAdresse());
            }
            return f;
        }

        public String getNom() { return nom; }
        public void setNom(String nom) { this.nom = nom; }
        public String getPrenom() { return prenom; }
        public void setPrenom(String prenom) { this.prenom = prenom; }
        public LocalDate getDateNaissance() { return dateNaissance; }
        public void setDateNaissance(LocalDate dateNaissance) { this.dateNaissance = dateNaissance; }
        public String getTelephone() { return telephone; }
        public void setTelephone(String telephone) { this.telephone = telephone; }
        public String getAdresse() { return adresse; }
        public void setAdresse(String adresse) { this.adresse = adresse; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getNewPassword() { return newPassword; }
        public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
    }
}
