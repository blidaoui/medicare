package com.medicare.medicare.model;


import jakarta.persistence.*;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Past;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;
import java.util.List;

@Entity
@Getter
@Setter
@NoArgsConstructor
public class Patient {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank(message = "Le nom est obligatoire")
    private String nom;

    @NotBlank(message = "Le prénom est obligatoire")
    private String prenom;

    @Past(message = "La date doit être dans le passé")
    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate dateNaissance;

    private String telephone;
    private String adresse;

    @Email(message = "Email invalide")
    private String email;

    @Column(length = 10)
    private String groupeSanguin;

    @Column(length = 500)
    private String allergies;

    @Column(length = 1000)
    private String antecedents;

    @Column(length = 1000)
    private String traitementsEnCours;

    @Column(length = 1500)
    private String notesMedicales;

    @ManyToOne
    @JoinColumn(name = "created_by_medecin_id")
    private Medecin createdByMedecin;

    // Supprimer un patient supprime ses consultations
    @OneToMany(mappedBy = "patient", cascade = CascadeType.REMOVE)
    private List<Consultation> consultations;

    // Utilisé dans les JSP : ${p.nomComplet}
    public String getNomComplet() {
        return nom + " " + prenom;
    }
}
