<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div class="d-flex align-items-center gap-3">
            <div class="avatar-circle">
                ${not empty patientCourant.prenom ? patientCourant.prenom.substring(0,1) : 'P'}${not empty patientCourant.nom ? patientCourant.nom.substring(0,1) : ''}
            </div>
            <div>
                <span class="eyebrow">Espace patient</span>
                <h1 class="page-title mb-1">Bonjour ${patientCourant.prenom} 👋</h1>
                <p class="muted mb-0">Suivez vos rendez-vous, votre historique par médecin et votre profil.</p>
            </div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/patient/profile">Mon profil</a>
            <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/patient/${patientCourant.id}/rendezvous">Historique par médecin</a>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/patient/${patientCourant.id}/demande">+ Demander une consultation</a>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">▤</div>
                <div class="muted mt-3">Total consultations</div>
                <div class="stat-value">${nbConsultations}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">◷</div>
                <div class="muted mt-3">En attente</div>
                <div class="stat-value">${nbDemandes}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">📅</div>
                <div class="muted mt-3">Programmées</div>
                <div class="stat-value">${nbProgrammees}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">✓</div>
                <div class="muted mt-3">Effectuées</div>
                <div class="stat-value">${nbEffectuees}</div>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-lg-8">
            <div class="card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Mes rendez-vous récents</h5>
                        <p class="muted small mb-0">Consultations et médecin associé</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/patient/${patientCourant.id}/rendezvous" class="small fw-semibold">Historique complet →</a>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead>
                        <tr>
                            <th>Date &amp; Heure</th>
                            <th>Médecin</th>
                            <th>Motif</th>
                            <th>Statut</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="c" items="${consultations}" varStatus="loop">
                            <c:if test="${loop.index < 6}">
                                <tr>
                                    <td class="text-nowrap">
                                        <div class="fw-semibold">${c.dateConsultation}</div>
                                        <div class="small muted">${c.heure}</div>
                                    </td>
                                    <td>
                                        <c:if test="${c.medecin != null}">
                                            <div class="fw-semibold">Dr. ${c.medecin.prenom} ${c.medecin.nom}</div>
                                            <div class="small muted">${c.medecin.specialite}</div>
                                        </c:if>
                                        <c:if test="${c.medecin == null}"><span class="muted">Non assigné</span></c:if>
                                    </td>
                                    <td>${c.motif}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${c.statut == 'DEMANDEE'}"><span class="badge text-bg-warning">Demandée</span></c:when>
                                            <c:when test="${c.statut == 'PROGRAMMEE'}"><span class="badge text-bg-info">Programmée</span></c:when>
                                            <c:when test="${c.statut == 'EFFECTUEE'}"><span class="badge text-bg-success">Effectuée</span></c:when>
                                            <c:otherwise><span class="badge text-bg-secondary">Annulée</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:if>
                        </c:forEach>
                        <c:if test="${empty consultations}">
                            <tr><td colspan="4" class="text-center muted py-4">Vous n'avez pas encore de rendez-vous.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="col-lg-4 d-flex flex-column gap-4">
            <div class="card p-4">
                <h5 class="fw-bold mb-2">Résumé du dossier médical</h5>
                <p class="muted small mb-3">Informations enregistrées par votre cabinet</p>
                <div class="small d-flex flex-column gap-2">
                    <div><span class="muted">Groupe sanguin :</span>
                        <strong>${not empty patientCourant.groupeSanguin ? patientCourant.groupeSanguin : 'Non renseigné'}</strong>
                    </div>
                    <div><span class="muted">Allergies :</span>
                        <span>${not empty patientCourant.allergies ? patientCourant.allergies : 'Aucune signalée'}</span>
                    </div>
                    <div><span class="muted">Traitements :</span>
                        <span>${not empty patientCourant.traitementsEnCours ? patientCourant.traitementsEnCours : 'Aucun'}</span>
                    </div>
                </div>
                <a class="btn btn-sm btn-outline-primary mt-3" href="${pageContext.request.contextPath}/patient/profile">Voir mon profil complet</a>
            </div>

            <div class="card p-4">
                <h5 class="fw-bold mb-2">Médecins disponibles</h5>
                <p class="muted small mb-3">Choisissez un praticien pour prendre rendez-vous</p>
                <div class="d-flex flex-column gap-2">
                    <c:forEach var="m" items="${medecins}">
                        <div class="d-flex justify-content-between align-items-center border rounded-3 p-2">
                            <div>
                                <div class="fw-semibold small">Dr. ${m.prenom} ${m.nom}</div>
                                <div class="muted" style="font-size:.78rem">${m.specialite}</div>
                            </div>
                            <a class="btn btn-sm btn-outline-success"
                               href="${pageContext.request.contextPath}/patient/${patientCourant.id}/demande?medecinId=${m.id}">Consulter</a>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
