package com.medicare.medicare.dao;

import com.medicare.medicare.model.Consultation;
import com.medicare.medicare.model.Statut;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;

public interface ConsultationRepository extends JpaRepository<Consultation, Long> {

    List<Consultation> findAllByOrderByDateConsultationDescHeureDesc();

    List<Consultation> findByStatutOrderByDateConsultationAscHeureAsc(Statut statut);

    List<Consultation> findByPatientIdOrderByDateConsultationDescHeureDesc(Long patientId);

    List<Consultation> findByPatientIdAndMedecinIdOrderByDateConsultationDescHeureDesc(Long patientId, Long medecinId);

    List<Consultation> findByMedecinId(Long medecinId);

    List<Consultation> findByMedecinIdOrderByDateConsultationDescHeureDesc(Long medecinId);

    List<Consultation> findByMedecinIdAndStatutOrderByDateConsultationAscHeureAsc(Long medecinId, Statut statut);

    boolean existsByPatientIdAndMedecinIdNot(Long patientId, Long medecinId);

    List<Consultation> findByDateConsultationGreaterThanEqualOrderByDateConsultationAsc(LocalDate startDate);

    long countByStatut(Statut statut);

    long countByMedecinIdAndStatut(Long medecinId, Statut statut);
}