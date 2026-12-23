package com.medicare.medicare.model;



import jakarta.persistence.*;
import lombok.*;

import java.util.List;

@Entity
@Getter @Setter @NoArgsConstructor
public class Medecin {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String nom;
    private String prenom;
    private String specialite;
    private String email;
    private String telephone;
    private String adresse;

    @Column(length = 500)
    private String bio;

    @OneToMany(mappedBy = "medecin")
    private List<Consultation> consultations;

    public String getNomComplet() {
        String p = prenom != null ? prenom : "";
        String n = nom != null ? nom : "";
        return (p + " " + n).trim();
    }
}
