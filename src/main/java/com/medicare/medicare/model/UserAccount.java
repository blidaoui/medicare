package com.medicare.medicare.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "user_accounts")
@Getter @Setter @NoArgsConstructor
public class UserAccount {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, unique = true)
    private String email;
    @Column(nullable = false)
    private String password;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20)
    private Role role;
    private boolean enabled = true;
    @OneToOne
    @JoinColumn(name = "patient_id", unique = true)
    private Patient patient;
    @OneToOne
    @JoinColumn(name = "medecin_id", unique = true)
    private Medecin medecin;
}
