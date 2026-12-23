package com.medicare.medicare.dao;

import com.medicare.medicare.model.Role;
import com.medicare.medicare.model.UserAccount;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface UserAccountRepository extends JpaRepository<UserAccount, Long> {
    Optional<UserAccount> findByEmailIgnoreCase(String email);
    boolean existsByEmailIgnoreCase(String email);
    boolean existsByEmailIgnoreCaseAndIdNot(String email, Long id);
    Optional<UserAccount> findByPatient_Id(Long patientId);
    Optional<UserAccount> findByMedecin_Id(Long medecinId);
    long countByRole(Role role);
    long countByRoleAndEnabledTrue(Role role);
    List<UserAccount> findAllByOrderByIdDesc();
    List<UserAccount> findByRoleOrderByIdDesc(Role role);
}
