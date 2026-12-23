package com.medicare.medicare.controller;

import com.medicare.medicare.dao.*;
import com.medicare.medicare.model.Statut;
import com.medicare.medicare.model.UserAccount;
import org.springframework.security.core.Authentication;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class DashboardController {
    private final UserAccountRepository accounts; private final PatientRepository patients;
    private final MedecinRepository doctors; private final ConsultationRepository consultations;
    public DashboardController(UserAccountRepository a, PatientRepository p, MedecinRepository d, ConsultationRepository c) {
        accounts=a; patients=p; doctors=d; consultations=c;
    }
    @GetMapping("/dashboard") public String redirect(Authentication auth) {
        UserAccount u=accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        return switch(u.getRole()) { case ADMIN -> "redirect:/admin/dashboard"; case MEDECIN -> "redirect:/medecin/dashboard"; case PATIENT -> "redirect:/patient/dashboard"; };
    }
    @GetMapping("/patient/dashboard") public String patient(Authentication auth, Model m) {
        UserAccount u=accounts.findByEmailIgnoreCase(auth.getName()).orElseThrow();
        if (u.getPatient()==null) return "redirect:/access-denied";
        var all = consultations.findByPatientIdOrderByDateConsultationDescHeureDesc(u.getPatient().getId());
        m.addAttribute("patientCourant", u.getPatient());
        m.addAttribute("consultations", all);
        m.addAttribute("nbConsultations", all.size());
        m.addAttribute("nbDemandes", all.stream().filter(c -> c.getStatut()==Statut.DEMANDEE).count());
        m.addAttribute("nbProgrammees", all.stream().filter(c -> c.getStatut()==Statut.PROGRAMMEE).count());
        m.addAttribute("nbEffectuees", all.stream().filter(c -> c.getStatut()==Statut.EFFECTUEE).count());
        m.addAttribute("medecins", doctors.findAll());
        return "patient/dashboard";
    }
    @GetMapping("/access-denied") public String denied(){return "auth/access-denied";}
}
