<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div>
            <span class="eyebrow">Espace médecin</span>
            <h1 class="page-title mb-1">Consultations</h1>
            <p class="muted mb-0">Suivi et mise à jour des rendez-vous médicaux.</p>
        </div>
        <a href="${pageContext.request.contextPath}/medecin/consultations/nouvelle" class="btn btn-primary">+ Programmer</a>
    </div>

    <div class="d-flex flex-wrap gap-2 mb-3">
        <a class="btn btn-sm ${statutActif == null ? 'btn-dark' : 'btn-outline-dark'}" href="?">Toutes</a>
        <a class="btn btn-sm ${statutActif == 'DEMANDEE' ? 'btn-warning' : 'btn-outline-warning'}" href="?statut=DEMANDEE">Demandes</a>
        <a class="btn btn-sm ${statutActif == 'PROGRAMMEE' ? 'btn-info text-white' : 'btn-outline-info'}" href="?statut=PROGRAMMEE">Programmées</a>
        <a class="btn btn-sm ${statutActif == 'EFFECTUEE' ? 'btn-success' : 'btn-outline-success'}" href="?statut=EFFECTUEE">Effectuées</a>
        <a class="btn btn-sm ${statutActif == 'ANNULEE' ? 'btn-secondary' : 'btn-outline-secondary'}" href="?statut=ANNULEE">Annulées</a>
    </div>

    <div class="card p-4">
        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead>
                <tr>
                    <th>Date &amp; Heure</th>
                    <th>Patient</th>
                    <th>Médecin</th>
                    <th>Motif</th>
                    <th>Observations</th>
                    <th>Statut</th>
                    <th class="text-end">Actions</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="c" items="${consultations}">
                    <tr>
                        <td class="text-nowrap">
                            <div class="fw-semibold">${c.dateConsultation}</div>
                            <div class="small muted">${c.heure}</div>
                        </td>
                        <td>
                            <a class="fw-semibold text-decoration-none"
                               href="${pageContext.request.contextPath}/medecin/patients/${c.patient.id}/dossier">
                                ${c.patient.nom} ${c.patient.prenom}
                            </a>
                        </td>
                        <td class="small">
                            <c:if test="${c.medecin != null}">Dr. ${c.medecin.prenom} ${c.medecin.nom}</c:if>
                            <c:if test="${c.medecin == null}"><span class="muted">—</span></c:if>
                        </td>
                        <td>${c.motif}</td>
                        <td class="small muted">${c.observations}</td>
                        <td>
                            <c:choose>
                                <c:when test="${c.statut == 'DEMANDEE'}"><span class="badge text-bg-warning">Demandée</span></c:when>
                                <c:when test="${c.statut == 'PROGRAMMEE'}"><span class="badge text-bg-info">Programmée</span></c:when>
                                <c:when test="${c.statut == 'EFFECTUEE'}"><span class="badge text-bg-success">Effectuée</span></c:when>
                                <c:otherwise><span class="badge text-bg-secondary">Annulée</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end text-nowrap">
                            <c:if test="${c.statut == 'DEMANDEE'}">
                                <form method="post" class="d-inline" action="${pageContext.request.contextPath}/medecin/consultations/statut/${c.id}/PROGRAMMEE">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button class="btn btn-sm btn-info text-white">Confirmer</button>
                                </form>
                            </c:if>
                            <c:if test="${c.statut == 'PROGRAMMEE'}">
                                <form method="post" class="d-inline" action="${pageContext.request.contextPath}/medecin/consultations/statut/${c.id}/EFFECTUEE">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button class="btn btn-sm btn-success">Effectuée</button>
                                </form>
                            </c:if>
                            <a class="btn btn-sm btn-outline-primary"
                               href="${pageContext.request.contextPath}/medecin/consultations/modifier/${c.id}">Modifier</a>
                            <form method="post" class="d-inline"
                                  action="${pageContext.request.contextPath}/medecin/consultations/supprimer/${c.id}"
                                  onsubmit="return confirm('Supprimer cette consultation ?')">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Supprimer</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty consultations}">
                    <tr><td colspan="7" class="text-center muted py-4">Aucune consultation trouvée.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
