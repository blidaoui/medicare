package com.medicare.medicare.controller;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.MedecinRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.model.Role;
import com.medicare.medicare.model.Statut;
import com.medicare.medicare.model.UserAccount;
import com.medicare.medicare.service.AccountService;
import com.medicare.medicare.service.AnalyticsService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Controller
@RequestMapping("/admin")
public class AdminController {

    private final UserAccountRepository accounts;
    private final PatientRepository patients;
    private final MedecinRepository doctors;
    private final ConsultationRepository consultations;
    private final PasswordEncoder encoder;
    private final AnalyticsService analyticsService;
    private final AccountService accountService;

    public AdminController(UserAccountRepository accounts,
                           PatientRepository patients,
                           MedecinRepository doctors,
                           ConsultationRepository consultations,
                           PasswordEncoder encoder,
                           AnalyticsService analyticsService,
                           AccountService accountService) {
        this.accounts = accounts;
        this.patients = patients;
        this.doctors = doctors;
        this.consultations = consultations;
        this.encoder = encoder;
        this.analyticsService = analyticsService;
        this.accountService = accountService;
    }

    @GetMapping("/dashboard")
    public String dashboard(@RequestParam(required = false) String role,
                            @RequestParam(required = false) String q,
                            Authentication auth,
                            Model model) {
        model.addAttribute("nbPatients", patients.count());
        model.addAttribute("nbMedecins", doctors.count());
        model.addAttribute("nbAdmins", accounts.countByRole(Role.ADMIN));
        model.addAttribute("nbComptes", accounts.count());
        model.addAttribute("nbConsultations", consultations.count());
        model.addAttribute("nbDemandes", consultations.countByStatut(Statut.DEMANDEE));
        model.addAttribute("nbProgrammees", consultations.countByStatut(Statut.PROGRAMMEE));
        model.addAttribute("nbEffectuees", consultations.countByStatut(Statut.EFFECTUEE));
        model.addAttribute("nbAnnulees", consultations.countByStatut(Statut.ANNULEE));

        Map<String, Object> curve = analyticsService.buildConsultationCurve(null);
        model.addAttribute("curveLabelsJson", curve.get("labelsJson"));
        model.addAttribute("curveTotalJson", curve.get("totalJson"));
        model.addAttribute("curveDemandeeJson", curve.get("demandeeJson"));
        model.addAttribute("curveProgrammeeJson", curve.get("programmeeJson"));
        model.addAttribute("curveEffectueeJson", curve.get("effectueeJson"));

        List<UserAccount> filtered = filterUsers(role, q);
        model.addAttribute("comptes", filtered);
        model.addAttribute("selectedRole", role == null ? "ALL" : role.toUpperCase(Locale.ROOT));
        model.addAttribute("q", q == null ? "" : q);
        model.addAttribute("currentAdminEmail", auth.getName());
        model.addAttribute("primaryAdminEmail", AccountService.PRIMARY_ADMIN_EMAIL);
        return "admin/dashboard";
    }

    @GetMapping("/users/new")
    public String newUser(@RequestParam(required = false) Role role, Model model) {
        AdminUserForm form = new AdminUserForm();
        form.setRole(role != null ? role : Role.ADMIN);
        form.setEnabled(true);
        model.addAttribute("form", form);
        model.addAttribute("isEdit", false);
        model.addAttribute("roles", Role.values());
        return "admin/user-form";
    }

    @PostMapping("/users/save")
    public String createUser(@Valid @ModelAttribute("form") AdminUserForm form,
                             BindingResult errors,
                             Model model,
                             RedirectAttributes ra) {
        String email = normalizeEmail(form.getEmail());
        if (email != null && accounts.existsByEmailIgnoreCase(email)) {
            errors.rejectValue("email", "duplicate", "Cette adresse e-mail est déjà utilisée.");
        }
        if (form.getPassword() == null || form.getPassword().length() < 8) {
            errors.rejectValue("password", "size", "Le mot de passe doit contenir au moins 8 caractères.");
        }
        validateRoleSpecificFields(form, errors);
        if (errors.hasErrors()) {
            model.addAttribute("isEdit", false);
            model.addAttribute("roles", Role.values());
            return "admin/user-form";
        }

        UserAccount account = new UserAccount();
        account.setEmail(email);
        account.setPassword(encoder.encode(form.getPassword()));
        account.setRole(form.getRole());
        account.setEnabled(form.isEnabled());

        if (form.getRole() == Role.MEDECIN) {
            Medecin m = new Medecin();
            applyDoctorFields(m, form, email);
            account.setMedecin(doctors.save(m));
        } else if (form.getRole() == Role.PATIENT) {
            Patient p = new Patient();
            applyPatientFields(p, form, email);
            account.setPatient(patients.save(p));
        }

        accounts.save(account);
        ra.addFlashAttribute("message", "Compte utilisateur créé avec succès.");
        return "redirect:/admin/dashboard";
    }

    @GetMapping("/users/{id}/edit")
    public String editUser(@PathVariable Long id, Model model, RedirectAttributes ra) {
        UserAccount account = accounts.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Compte introuvable : " + id));
        if (accountService.isPrimaryAdmin(account)) {
            ra.addFlashAttribute("errorMessage", "L'administrateur principal est protégé et ne peut pas être modifié.");
            return "redirect:/admin/dashboard";
        }
        AdminUserForm form = AdminUserForm.fromAccount(account);
        model.addAttribute("form", form);
        model.addAttribute("isEdit", true);
        model.addAttribute("roles", Role.values());
        return "admin/user-form";
    }

    @PostMapping("/users/{id}/update")
    public String updateUser(@PathVariable Long id,
                             @Valid @ModelAttribute("form") AdminUserForm form,
                             BindingResult errors,
                             Authentication auth,
                             HttpServletRequest request,
                             Model model,
                             RedirectAttributes ra) {
        UserAccount account = accounts.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Compte introuvable : " + id));
        if (accountService.isPrimaryAdmin(account)) {
            ra.addFlashAttribute("errorMessage", "L'administrateur principal est protégé et ne peut pas être modifié.");
            return "redirect:/admin/dashboard";
        }
        form.setId(id);
        form.setRole(account.getRole());

        String email = normalizeEmail(form.getEmail());
        if (email != null && accounts.existsByEmailIgnoreCaseAndIdNot(email, id)) {
            errors.rejectValue("email", "duplicate", "Cette adresse e-mail est déjà utilisée par un autre compte.");
        }
        if (form.getPassword() != null && !form.getPassword().isBlank() && form.getPassword().length() < 8) {
            errors.rejectValue("password", "size", "Le nouveau mot de passe doit contenir au moins 8 caractères.");
        }
        validateRoleSpecificFields(form, errors);
        if (errors.hasErrors()) {
            model.addAttribute("isEdit", true);
            model.addAttribute("roles", Role.values());
            return "admin/user-form";
        }

        boolean editingSelf = account.getEmail().equalsIgnoreCase(auth.getName());
        account.setEmail(email);
        if (!editingSelf) {
            account.setEnabled(form.isEnabled());
        }
        if (form.getPassword() != null && !form.getPassword().isBlank()) {
            account.setPassword(encoder.encode(form.getPassword()));
        }

        if (account.getRole() == Role.MEDECIN) {
            Medecin m = account.getMedecin() != null ? account.getMedecin() : new Medecin();
            applyDoctorFields(m, form, email);
            account.setMedecin(doctors.save(m));
        } else if (account.getRole() == Role.PATIENT) {
            Patient p = account.getPatient() != null ? account.getPatient() : new Patient();
            applyPatientFields(p, form, email);
            account.setPatient(patients.save(p));
        }

        accounts.save(account);
        if (editingSelf) {
            accountService.refreshAuthentication(account.getEmail(), request);
        }
        ra.addFlashAttribute("message", "Compte mis à jour avec succès.");
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/users/{id}/toggle")
    public String toggleUser(@PathVariable Long id, Authentication auth, RedirectAttributes ra) {
        UserAccount account = accounts.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Compte introuvable : " + id));
        if (accountService.isPrimaryAdmin(account)) {
            ra.addFlashAttribute("errorMessage", "L'administrateur principal est protégé et ne peut pas être désactivé.");
            return "redirect:/admin/dashboard";
        }
        if (account.getEmail().equalsIgnoreCase(auth.getName())) {
            ra.addFlashAttribute("errorMessage", "Vous ne pouvez pas désactiver votre propre compte.");
            return "redirect:/admin/dashboard";
        }
        account.setEnabled(!account.isEnabled());
        accounts.save(account);
        ra.addFlashAttribute("message", account.isEnabled() ? "Compte activé." : "Compte désactivé.");
        return "redirect:/admin/dashboard";
    }

    @PostMapping("/users/{id}/delete")
    public String deleteUser(@PathVariable Long id, Authentication auth, RedirectAttributes ra) {
        UserAccount account = accounts.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Compte introuvable : " + id));
        if (accountService.isPrimaryAdmin(account)) {
            ra.addFlashAttribute("errorMessage", "L'administrateur principal est protégé et ne peut pas être supprimé.");
            return "redirect:/admin/dashboard";
        }
        if (account.getEmail().equalsIgnoreCase(auth.getName())) {
            ra.addFlashAttribute("errorMessage", "Vous ne pouvez pas supprimer votre propre compte connecté.");
            return "redirect:/admin/dashboard";
        }
        if (account.getRole() == Role.ADMIN && accounts.countByRole(Role.ADMIN) <= 1) {
            ra.addFlashAttribute("errorMessage", "Impossible de supprimer le dernier administrateur.");
            return "redirect:/admin/dashboard";
        }
        accountService.deleteAccountWithProfile(account);
        ra.addFlashAttribute("message", "Utilisateur supprimé avec succès.");
        return "redirect:/admin/dashboard";
    }

    private List<UserAccount> filterUsers(String roleParam, String q) {
        List<UserAccount> base;
        if (roleParam != null && !roleParam.isBlank() && !"ALL".equalsIgnoreCase(roleParam)) {
            try {
                base = accounts.findByRoleOrderByIdDesc(Role.valueOf(roleParam.toUpperCase(Locale.ROOT)));
            } catch (IllegalArgumentException ex) {
                base = accounts.findAllByOrderByIdDesc();
            }
        } else {
            base = accounts.findAllByOrderByIdDesc();
        }
        if (q == null || q.isBlank()) {
            return base;
        }
        String needle = q.trim().toLowerCase(Locale.ROOT);
        return base.stream().filter(u -> matchesQuery(u, needle)).toList();
    }

    private boolean matchesQuery(UserAccount u, String needle) {
        if (u.getEmail() != null && u.getEmail().toLowerCase(Locale.ROOT).contains(needle)) {
            return true;
        }
        if (u.getMedecin() != null) {
            String full = (safe(u.getMedecin().getPrenom()) + " " + safe(u.getMedecin().getNom()) + " " + safe(u.getMedecin().getSpecialite())).toLowerCase(Locale.ROOT);
            if (full.contains(needle)) return true;
        }
        if (u.getPatient() != null) {
            String full = (safe(u.getPatient().getPrenom()) + " " + safe(u.getPatient().getNom()) + " " + safe(u.getPatient().getTelephone())).toLowerCase(Locale.ROOT);
            if (full.contains(needle)) return true;
        }
        return false;
    }

    private void validateRoleSpecificFields(AdminUserForm form, BindingResult errors) {
        if (form.getRole() == Role.MEDECIN || form.getRole() == Role.PATIENT) {
            if (form.getNom() == null || form.getNom().isBlank()) {
                errors.rejectValue("nom", "required", "Le nom est obligatoire pour ce rôle.");
            }
            if (form.getPrenom() == null || form.getPrenom().isBlank()) {
                errors.rejectValue("prenom", "required", "Le prénom est obligatoire pour ce rôle.");
            }
        }
    }

    private void applyDoctorFields(Medecin m, AdminUserForm form, String email) {
        m.setNom(form.getNom().trim());
        m.setPrenom(form.getPrenom().trim());
        m.setSpecialite(form.getSpecialite() != null && !form.getSpecialite().isBlank()
                ? form.getSpecialite().trim() : "Médecine générale");
        m.setTelephone(trimOrNull(form.getTelephone()));
        m.setAdresse(trimOrNull(form.getAdresse()));
        m.setEmail(email);
    }

    private void applyPatientFields(Patient p, AdminUserForm form, String email) {
        p.setNom(form.getNom().trim());
        p.setPrenom(form.getPrenom().trim());
        p.setDateNaissance(form.getDateNaissance());
        p.setTelephone(trimOrNull(form.getTelephone()));
        p.setAdresse(trimOrNull(form.getAdresse()));
        p.setGroupeSanguin(trimOrNull(form.getGroupeSanguin()));
        p.setEmail(email);
    }

    private String normalizeEmail(String email) {
        return email == null ? null : email.trim().toLowerCase(Locale.ROOT);
    }

    private String trimOrNull(String val) {
        return (val == null || val.isBlank()) ? null : val.trim();
    }

    private String safe(String s) {
        return s == null ? "" : s;
    }

    public static class AdminUserForm {
        private Long id;
        @NotNull(message = "Le rôle est obligatoire")
        private Role role = Role.ADMIN;
        @Email(message = "E-mail invalide")
        @NotBlank(message = "L'e-mail est obligatoire")
        private String email;
        private String password;
        private boolean enabled = true;

        private String nom;
        private String prenom;
        private String specialite;
        private String telephone;
        private String adresse;
        @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
        private LocalDate dateNaissance;
        private String groupeSanguin;

        public static AdminUserForm fromAccount(UserAccount account) {
            AdminUserForm f = new AdminUserForm();
            f.setId(account.getId());
            f.setRole(account.getRole());
            f.setEmail(account.getEmail());
            f.setEnabled(account.isEnabled());
            if (account.getMedecin() != null) {
                Medecin m = account.getMedecin();
                f.setNom(m.getNom());
                f.setPrenom(m.getPrenom());
                f.setSpecialite(m.getSpecialite());
                f.setTelephone(m.getTelephone());
                f.setAdresse(m.getAdresse());
            } else if (account.getPatient() != null) {
                Patient p = account.getPatient();
                f.setNom(p.getNom());
                f.setPrenom(p.getPrenom());
                f.setTelephone(p.getTelephone());
                f.setAdresse(p.getAdresse());
                f.setDateNaissance(p.getDateNaissance());
                f.setGroupeSanguin(p.getGroupeSanguin());
            }
            return f;
        }

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }
        public Role getRole() { return role; }
        public void setRole(Role role) { this.role = role; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }
        public boolean isEnabled() { return enabled; }
        public void setEnabled(boolean enabled) { this.enabled = enabled; }
        public String getNom() { return nom; }
        public void setNom(String nom) { this.nom = nom; }
        public String getPrenom() { return prenom; }
        public void setPrenom(String prenom) { this.prenom = prenom; }
        public String getSpecialite() { return specialite; }
        public void setSpecialite(String specialite) { this.specialite = specialite; }
        public String getTelephone() { return telephone; }
        public void setTelephone(String telephone) { this.telephone = telephone; }
        public String getAdresse() { return adresse; }
        public void setAdresse(String adresse) { this.adresse = adresse; }
        public LocalDate getDateNaissance() { return dateNaissance; }
        public void setDateNaissance(LocalDate dateNaissance) { this.dateNaissance = dateNaissance; }
        public String getGroupeSanguin() { return groupeSanguin; }
        public void setGroupeSanguin(String groupeSanguin) { this.groupeSanguin = groupeSanguin; }
    }
}
