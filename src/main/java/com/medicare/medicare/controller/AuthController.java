package com.medicare.medicare.controller;

import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.model.Role;
import com.medicare.medicare.model.UserAccount;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import java.util.Objects;

@Controller
public class AuthController {
    private final UserAccountRepository accounts;
    private final PatientRepository patients;
    private final PasswordEncoder encoder;
    public AuthController(UserAccountRepository accounts, PatientRepository patients, PasswordEncoder encoder) {
        this.accounts = accounts; this.patients = patients; this.encoder = encoder;
    }
    @GetMapping("/login") public String login() { return "auth/login"; }
    @GetMapping("/register") public String register(Model model) {
        if (!model.containsAttribute("form")) model.addAttribute("form", new RegisterForm());
        return "auth/register";
    }
    @PostMapping("/register") public String create(@Valid @ModelAttribute("form") RegisterForm form,
            BindingResult errors, Model model, RedirectAttributes ra) {
        if (form.getEmail() != null && accounts.existsByEmailIgnoreCase(form.getEmail())) errors.rejectValue("email", "duplicate", "Cette adresse e-mail est déjà utilisée.");
        if (form.getPassword() == null || form.getPassword().length() < 8) errors.rejectValue("password", "size", "Le mot de passe doit contenir au moins 8 caractères.");
        if (!Objects.equals(form.getPassword(), form.getConfirmPassword())) errors.rejectValue("confirmPassword", "match", "Les mots de passe ne correspondent pas.");
        if (errors.hasErrors()) { model.addAttribute("formErrors", errors.getAllErrors()); return "auth/register"; }
        String email = form.getEmail().trim().toLowerCase();
        Patient p = patients.findByEmailIgnoreCase(email).orElseGet(Patient::new);
        p.setNom(form.getNom().trim()); p.setPrenom(form.getPrenom().trim());
        p.setEmail(email); p.setTelephone(form.getTelephone()); p.setAdresse(form.getAdresse());
        patients.save(p);
        UserAccount account = new UserAccount(); account.setEmail(p.getEmail()); account.setPassword(encoder.encode(form.getPassword()));
        account.setRole(Role.PATIENT); account.setPatient(p); accounts.save(account);
        ra.addFlashAttribute("success", "Compte créé avec succès. Vous pouvez maintenant vous connecter.");
        return "redirect:/login";
    }
    public static class RegisterForm {
        @NotBlank private String nom; @NotBlank private String prenom;
        @Email @NotBlank private String email; private String telephone; private String adresse;
        @NotBlank private String password; @NotBlank private String confirmPassword;
        public String getNom(){return nom;} public void setNom(String v){nom=v;}
        public String getPrenom(){return prenom;} public void setPrenom(String v){prenom=v;}
        public String getEmail(){return email;} public void setEmail(String v){email=v;}
        public String getTelephone(){return telephone;} public void setTelephone(String v){telephone=v;}
        public String getAdresse(){return adresse;} public void setAdresse(String v){adresse=v;}
        public String getPassword(){return password;} public void setPassword(String v){password=v;}
        public String getConfirmPassword(){return confirmPassword;} public void setConfirmPassword(String v){confirmPassword=v;}
    }
}
