package com.medicare.medicare.dao;

import com.medicare.medicare.model.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface PatientRepository extends JpaRepository<Patient, Long> {

    Optional<Patient> findByEmailIgnoreCase(String email);

    // Recherche par nom ou prénom (insensible à la casse)
    List<Patient> findByNomContainingIgnoreCaseOrPrenomContainingIgnoreCase(String nom, String prenom);

    @Query("""
        SELECT DISTINCT p FROM Patient p
        LEFT JOIN p.consultations c
        WHERE (c.medecin.id = :medecinId OR p.createdByMedecin.id = :medecinId)
          AND (:q IS NULL OR :q = '' OR
               LOWER(COALESCE(p.nom, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.prenom, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.email, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.telephone, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.groupeSanguin, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.allergies, '')) LIKE LOWER(CONCAT('%', :q, '%')) OR
               LOWER(COALESCE(p.antecedents, '')) LIKE LOWER(CONCAT('%', :q, '%')))
          AND (:dateNaissance IS NULL OR p.dateNaissance = :dateNaissance)
          AND (:dateRendezVous IS NULL OR (c.medecin.id = :medecinId AND c.dateConsultation = :dateRendezVous))
        ORDER BY p.nom ASC, p.prenom ASC
        """)
    List<Patient> searchDoctorMedicalFolders(@Param("medecinId") Long medecinId,
                                             @Param("q") String q,
                                             @Param("dateNaissance") LocalDate dateNaissance,
                                             @Param("dateRendezVous") LocalDate dateRendezVous);

    @Query("""
        SELECT COUNT(DISTINCT p) FROM Patient p
        LEFT JOIN p.consultations c
        WHERE c.medecin.id = :medecinId OR p.createdByMedecin.id = :medecinId
        """)
    long countDoctorPatients(@Param("medecinId") Long medecinId);

    @Query("""
        SELECT COUNT(p) > 0 FROM Patient p
        LEFT JOIN p.consultations c
        WHERE p.id = :patientId
          AND (c.medecin.id = :medecinId OR p.createdByMedecin.id = :medecinId)
        """)
    boolean isPatientAccessibleToDoctor(@Param("patientId") Long patientId,
                                        @Param("medecinId") Long medecinId);

    List<Patient> findByCreatedByMedecinId(Long medecinId);
}