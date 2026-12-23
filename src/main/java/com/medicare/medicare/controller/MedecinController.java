package com.medicare.medicare.controller;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.MedecinRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Statut;
import com.medicare.medicare.model.UserAccount;
import com.medicare.medicare.service.AccountService;
import com.medicare.medicare.service.AnalyticsService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.Locale;
import java.util.Map;

@Controller
@RequestMapping("/medecin")
public class MedecinController {

    private final PatientRepository patientRepo;
    private final ConsultationRepository consRepo;
    private final UserAccountRepository accounts;
    private final MedecinRepository medecinRepo;
    private final PasswordEncoder encoder;
    private final AnalyticsService analyticsService;
    private final AccountService accountService;

    public MedecinController(PatientRepository patientRepo,
                             ConsultationRepository consRepo,
                             UserAccountRepository accounts,
                             MedecinRepository medecinRepo,
                             PasswordEncoder encoder,
                             AnalyticsService analyticsService,
                             AccountService accountService) {
        this.patientRepo = patientRepo;
        this.consRepo = consRepo;
        this.accounts = accounts;
        this.medecinRepo = medecinRepo;
        this.encoder = encoder;
        this.analyticsService = analyticsService;
        this.accountService = accountService;
    }

    @GetMapping("/dashboard")
    public String dashboard(Authentication auth, Model model) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        Medecin medecin = account.getMedecin();
        Long medecinId = medecin != null ? medecin.getId() : null;

        model.addAttribute("medecinCourant", medecin);
        if (medecinId != null) {
            model.addAttribute("nbPatients", patientRepo.countDoctorPatients(medecinId));
            model.addAttribute("nbDemandes", consRepo.countByMedecinIdAndStatut(medecinId, Statut.DEMANDEE));
            model.addAttribute("nbProgrammees", consRepo.countByMedecinIdAndStatut(medecinId, Statut.PROGRAMMEE));
            model.addAttribute("nbEffectuees", consRepo.countByMedecinIdAndStatut(medecinId, Statut.EFFECTUEE));
            model.addAttribute("nbAnnulees", consRepo.countByMedecinIdAndStatut(medecinId, Statut.ANNULEE));
            List<Consultation> mine = consRepo.findByMedecinIdOrderByDateConsultationDescHeureDesc(medecinId);
            model.addAttribute("demandesRecentes", mine.stream().filter(c -> c.getStatut() == Statut.DEMANDEE).limit(5).toList());
            model.addAttribute("prochainesConsultations", mine.stream().filter(c -> c.getStatut() == Statut.PROGRAMMEE).limit(6).toList());
        } else {
            model.addAttribute("nbPatients", 0L);
            model.addAttribute("nbDemandes", 0L);
            model.addAttribute("nbProgrammees", 0L);
            model.addAttribute("nbEffectuees", 0L);
            model.addAttribute("nbAnnulees", 0L);
            model.addAttribute("demandesRecentes", List.of());
            model.addAttribute("prochainesConsultations", List.of());
        }

        Map<String, Object> curve = analyticsService.buildConsultationCurve(medecinId);
        model.addAttribute("curveLabelsJson", curve.get("labelsJson"));
        model.addAttribute("curveTotalJson", curve.get("totalJson"));
        model.addAttribute("curveDemandeeJson", curve.get("demandeeJson"));
        model.addAttribute("curveProgrammeeJson", curve.get("programmeeJson"));
        model.addAttribute("curveEffectueeJson", curve.get("effectueeJson"));
        return "medecin/dashboard";
    }

    @GetMapping("/profile")
    public String profile(Authentication auth, Model model) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        model.addAttribute("profile", DoctorProfileForm.from(account));
        return "medecin/profile";
    }

    @PostMapping("/profile")
    public String updateProfile(@Valid @ModelAttribute("profile") DoctorProfileForm form,
                                BindingResult errors,
                                Authentication auth,
                                HttpServletRequest request,
                                RedirectAttributes ra) {
        UserAccount account = accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        String newEmail = form.getEmail() != null ? form.getEmail().trim().toLowerCase(Locale.ROOT) : null;
        if (newEmail != null && accounts.existsByEmailIgnoreCaseAndIdNot(newEmail, account.getId())) {
            errors.rejectValue("email", "duplicate", "Cette adresse e-mail est déjà utilisée.");
        }
        if (form.getNewPassword() != null && !form.getNewPassword().isBlank() && form.getNewPassword().length() < 8) {
            errors.rejectValue("newPassword", "size", "Le mot de passe doit contenir au moins 8 caractères.");
        }
        if (errors.hasErrors()) {
            return "medecin/profile";
        }

        Medecin medecin = account.getMedecin() != null ? account.getMedecin() : new Medecin();
        medecin.setNom(form.getNom().trim());
        medecin.setPrenom(form.getPrenom().trim());
        medecin.setSpecialite(form.getSpecialite().trim());
        medecin.setEmail(newEmail);
        medecin.setTelephone(trimOrNull(form.getTelephone()));
        medecin.setAdresse(trimOrNull(form.getAdresse()));
        medecin.setBio(trimOrNull(form.getBio()));
        medecinRepo.save(medecin);

        account.setMedecin(medecin);
        account.setEmail(newEmail);
        if (form.getNewPassword() != null && !form.getNewPassword().isBlank()) {
            account.setPassword(encoder.encode(form.getNewPassword()));
        }
        accounts.save(account);
        accountService.refreshAuthentication(newEmail, request);

        ra.addFlashAttribute("message", "Votre profil médecin a été mis à jour.");
        return "redirect:/medecin/profile";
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

    private String trimOrNull(String v) {
        return (v == null || v.isBlank()) ? null : v.trim();
    }

    public static class DoctorProfileForm {
        @NotBlank(message = "Le nom est obligatoire")
        private String nom;
        @NotBlank(message = "Le prénom est obligatoire")
        private String prenom;
        @NotBlank(message = "La spécialité est obligatoire")
        private String specialite;
        @Email(message = "E-mail invalide")
        @NotBlank(message = "L'e-mail est obligatoire")
        private String email;
        private String telephone;
        private String adresse;
        private String bio;
        private String newPassword;

        public static DoctorProfileForm from(UserAccount account) {
            DoctorProfileForm f = new DoctorProfileForm();
            f.setEmail(account.getEmail());
            if (account.getMedecin() != null) {
                Medecin m = account.getMedecin();
                f.setNom(m.getNom());
                f.setPrenom(m.getPrenom());
                f.setSpecialite(m.getSpecialite());
                f.setTelephone(m.getTelephone());
                f.setAdresse(m.getAdresse());
                f.setBio(m.getBio());
            }
            return f;
        }

        public String getNom() { return nom; }
        public void setNom(String nom) { this.nom = nom; }
        public String getPrenom() { return prenom; }
        public void setPrenom(String prenom) { this.prenom = prenom; }
        public String getSpecialite() { return specialite; }
        public void setSpecialite(String specialite) { this.specialite = specialite; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getTelephone() { return telephone; }
        public void setTelephone(String telephone) { this.telephone = telephone; }
        public String getAdresse() { return adresse; }
        public void setAdresse(String adresse) { this.adresse = adresse; }
        public String getBio() { return bio; }
        public void setBio(String bio) { this.bio = bio; }
        public String getNewPassword() { return newPassword; }
        public void setNewPassword(String newPassword) { this.newPassword = newPassword; }
    }
}
