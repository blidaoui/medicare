package com.medicare.medicare.controller;

import com.medicare.medicare.dao.ConsultationRepository;
import com.medicare.medicare.dao.PatientRepository;
import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Medecin;
import com.medicare.medicare.model.Patient;
import com.medicare.medicare.model.Statut;
import com.medicare.medicare.service.AccountService;
import jakarta.validation.Valid;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

@Controller
@RequestMapping("/medecin/consultations")
public class ConsultationController {

    private final ConsultationRepository consRepo;
    private final PatientRepository patientRepo;
    private final AccountService accountService;

    public ConsultationController(ConsultationRepository consRepo,
                                  PatientRepository patientRepo,
                                  AccountService accountService) {
        this.consRepo = consRepo;
        this.patientRepo = patientRepo;
        this.accountService = accountService;
    }

    @GetMapping
    public String list(@RequestParam(required = false) Statut statut,
                       Authentication auth,
                       Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        model.addAttribute("consultations", statut == null
                ? consRepo.findByMedecinIdOrderByDateConsultationDescHeureDesc(medecin.getId())
                : consRepo.findByMedecinIdAndStatutOrderByDateConsultationAscHeureAsc(medecin.getId(), statut));
        model.addAttribute("statutActif", statut);
        return "medecin/consultations";
    }

    @GetMapping("/nouvelle")
    public String nouvelle(@RequestParam(required = false) Long patientId,
                           Authentication auth,
                           Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        Consultation c = new Consultation();
        Patient p = new Patient();
        if (patientId != null && patientRepo.isPatientAccessibleToDoctor(patientId, medecin.getId())) {
            p.setId(patientId);
        }
        c.setPatient(p);
        prepareForm(model, c, medecin.getId());
        return "medecin/consultation-form";
    }

    @GetMapping("/modifier/{id}")
    public String modifier(@PathVariable Long id, Authentication auth, Model model) {
        Medecin medecin = accountService.requireMedecin(auth);
        Consultation c = requireOwnConsultation(id, medecin.getId());
        prepareForm(model, c, medecin.getId());
        return "medecin/consultation-form";
    }

    @PostMapping("/save")
    public String save(@Valid @ModelAttribute("consultation") Consultation c,
                       BindingResult br,
                       Authentication auth,
                       Model model,
                       RedirectAttributes ra) {
        Medecin medecin = accountService.requireMedecin(auth);
        if (c.getId() != null) {
            requireOwnConsultation(c.getId(), medecin.getId());
        }
        if (c.getPatient() == null || c.getPatient().getId() == null) {
            br.rejectValue("patient.id", "patient.required", "Choisissez un patient");
        } else if (!patientRepo.isPatientAccessibleToDoctor(c.getPatient().getId(), medecin.getId())) {
            br.rejectValue("patient.id", "patient.forbidden", "Ce patient n'appartient pas à votre suivi.");
        }
        if (br.hasErrors()) {
            prepareForm(model, c, medecin.getId());
            return "medecin/consultation-form";
        }

        c.setPatient(patientRepo.findById(c.getPatient().getId()).orElseThrow());
        c.setMedecin(medecin);
        consRepo.save(c);
        ra.addFlashAttribute("message", "Consultation enregistrée");
        return "redirect:/medecin/consultations";
    }

    @PostMapping("/statut/{id}/{statut}")
    public String changerStatut(@PathVariable Long id,
                                @PathVariable Statut statut,
                                Authentication auth,
                                RedirectAttributes ra) {
        Medecin medecin = accountService.requireMedecin(auth);
        Consultation c = requireOwnConsultation(id, medecin.getId());
        c.setStatut(statut);
        consRepo.save(c);
        ra.addFlashAttribute("message", "Statut mis à jour : " + statut);
        return "redirect:/medecin/consultations";
    }

    @PostMapping("/supprimer/{id}")
    public String supprimer(@PathVariable Long id, Authentication auth, RedirectAttributes ra) {
        Medecin medecin = accountService.requireMedecin(auth);
        Consultation c = requireOwnConsultation(id, medecin.getId());
        consRepo.delete(c);
        ra.addFlashAttribute("message", "Consultation supprimée");
        return "redirect:/medecin/consultations";
    }

    private Consultation requireOwnConsultation(Long consultationId, Long medecinId) {
        Consultation c = consRepo.findById(consultationId)
                .orElseThrow(() -> new IllegalArgumentException("Consultation introuvable : " + consultationId));
        if (c.getMedecin() == null || !c.getMedecin().getId().equals(medecinId)) {
            throw new AccessDeniedException("Accès interdit à cette consultation");
        }
        return c;
    }

    private void prepareForm(Model model, Consultation c, Long medecinId) {
        model.addAttribute("consultation", c);
        model.addAttribute("patients", patientRepo.searchDoctorMedicalFolders(medecinId, null, null, null));
        model.addAttribute("statuts", Statut.values());
    }
}
