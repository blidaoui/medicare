package com.medicare.medicare.controller;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.dao.UserAccountRepository;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.service.AccountService;
import jakarta.validation.Valid;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;

@Controller
@RequestMapping("/medecin/patients")
public class PatientController {

    private final PatientRepository repo;
    private final UserAccountRepository accounts;
    private final ConsultationRepository consultationRepo;
    private final AccountService accountService;

    public PatientController(PatientRepository repo,
                             UserAccountRepository accounts,
                             ConsultationRepository consultationRepo,
                             AccountService accountService) {
        this.repo = repo;
        this.accounts = accounts;
        this.consultationRepo = consultationRepo;
        this.accountService = accountService;
    }

    @GetMapping
    public String list(@RequestParam(required = false) String q,
                       @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateNaissance,
                       @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate dateRendezVous,
                       Authentication auth,
                       Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        String trimmed = (q == null || q.isBlank()) ? null : q.trim();
        model.addAttribute("patients", repo.searchDoctorMedicalFolders(medecin.getId(), trimmed, dateNaissance, dateRendezVous));
        model.addAttribute("q", q == null ? "" : q);
        model.addAttribute("dateNaissance", dateNaissance);
        model.addAttribute("dateRendezVous", dateRendezVous);
        return "medecin/patients";
    }

    @GetMapping("/nouveau")
    public String nouveau(Model model) {
        model.addAttribute("patient", new Patient());
        return "medecin/patient-form";
    }

    @PostMapping("/save")
    public String save(@Valid @ModelAttribute("patient") Patient patient,
                       BindingResult result,
                       Authentication auth,
                       RedirectAttributes ra) {
        if (result.hasErrors()) {
            return "medecin/patient-form";
        }
        Medecin medecin = accountService.requireMedecin(auth);
        if (patient.getId() != null) {
            Patient existing = requireAccessiblePatient(patient.getId(), medecin.getId());
            existing.setNom(patient.getNom());
            existing.setPrenom(patient.getPrenom());
            existing.setDateNaissance(patient.getDateNaissance());
            existing.setTelephone(patient.getTelephone());
            existing.setEmail(patient.getEmail());
            existing.setAdresse(patient.getAdresse());
            existing.setGroupeSanguin(patient.getGroupeSanguin());
            existing.setAllergies(patient.getAllergies());
            existing.setAntecedents(patient.getAntecedents());
            existing.setTraitementsEnCours(patient.getTraitementsEnCours());
            existing.setNotesMedicales(patient.getNotesMedicales());
            repo.save(existing);
        } else {
            patient.setCreatedByMedecin(medecin);
            repo.save(patient);
        }
        ra.addFlashAttribute("message", "Dossier patient enregistré avec succès.");
        return "redirect:/medecin/patients";
    }

    @GetMapping("/modifier/{id}")
    public String modifier(@PathVariable Long id, Authentication auth, Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        model.addAttribute("patient", requireAccessiblePatient(id, medecin.getId()));
        return "medecin/patient-form";
    }

    @GetMapping("/{id}/dossier")
    public String dossier(@PathVariable Long id, Authentication auth, Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        Patient patient = requireAccessiblePatient(id, medecin.getId());
        model.addAttribute("patient", patient);
        model.addAttribute("consultations",
                consultationRepo.findByPatientIdAndMedecinIdOrderByDateConsultationDescHeureDesc(id, medecin.getId()));
        return "medecin/patient-dossier";
    }

    @PostMapping("/{id}/dossier")
    public String updateDossier(@PathVariable Long id,
                                @ModelAttribute Patient form,
                                Authentication auth,
                                RedirectAttributes ra) {
        Medecin medecin = accountService.requireMedecin(auth);
        Patient existing = requireAccessiblePatient(id, medecin.getId());
        existing.setDateNaissance(form.getDateNaissance());
        existing.setTelephone(form.getTelephone());
        existing.setAdresse(form.getAdresse());
        existing.setGroupeSanguin(form.getGroupeSanguin());
        existing.setAllergies(form.getAllergies());
        existing.setAntecedents(form.getAntecedents());
        existing.setTraitementsEnCours(form.getTraitementsEnCours());
        existing.setNotesMedicales(form.getNotesMedicales());
        repo.save(existing);
        ra.addFlashAttribute("message", "Dossier médical mis à jour.");
        return "redirect:/medecin/patients/" + id + "/dossier";
    }

    @PostMapping("/supprimer/{id}")
    public String supprimer(@PathVariable Long id, Authentication auth, RedirectAttributes ra) {
        Medecin medecin = accountService.requireMedecin(auth);
        requireAccessiblePatient(id, medecin.getId());
        if (consultationRepo.existsByPatientIdAndMedecinIdNot(id, medecin.getId())) {
            ra.addFlashAttribute("errorMessage",
                    "Impossible de supprimer ce patient car il possède des consultations avec un autre médecin.");
            return "redirect:/medecin/patients";
        }
        accounts.findByPatient_Id(id).ifPresent(accounts::delete);
        repo.deleteById(id);
        ra.addFlashAttribute("message", "Patient supprimé.");
        return "redirect:/medecin/patients";
    }

    private Patient requireAccessiblePatient(Long patientId, Long medecinId) {
        if (!repo.isPatientAccessibleToDoctor(patientId, medecinId)) {
            throw new AccessDeniedException("Ce patient n'est pas suivi dans votre cabinet.");
        }
        return repo.findById(patientId)
                .orElseThrow(() -> new IllegalArgumentException("Patient introuvable : " + patientId));
    }
}
