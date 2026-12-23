<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div>
            <span class="eyebrow">Espace patient</span>
            <h1 class="page-title mb-1">Mes rendez-vous &amp; Historique par médecin</h1>
            <p class="muted mb-0">Filtrez vos consultations par praticien ou parcourez votre historique groupé par médecin.</p>
        </div>
        <a href="${pageContext.request.contextPath}/patient/${patientCourant.id}/demande" class="btn btn-success">+ Demander une consultation</a>
    </div>

    <!-- Filter by Doctor -->
    <div class="card p-4 mb-4">
        <form method="get" action="${pageContext.request.contextPath}/patient/${patientCourant.id}/rendezvous" class="row g-3 align-items-end">
            <div class="col-md-6">
                <label class="form-label small fw-semibold">Filtrer par médecin</label>
                <select name="medecinId" class="form-select">
                    <option value="">Tous les médecins</option>
                    <c:forEach var="m" items="${medecins}">
                        <option value="${m.id}" ${selectedMedecinId == m.id ? 'selected' : ''}>
                            Dr. ${m.prenom} ${m.nom} (${m.specialite})
                        </option>
                    </c:forEach>
                </select>
            </div>
            <div class="col-auto">
                <button type="submit" class="btn btn-primary">Filtrer</button>
                <a href="${pageContext.request.contextPath}/patient/${patientCourant.id}/rendezvous" class="btn btn-outline-secondary">Tout afficher</a>
            </div>
        </form>
    </div>

    <!-- Detailed Table -->
    <div class="card p-4 mb-4">
        <h5 class="fw-bold mb-3">Liste des consultations (${consultations.size()})</h5>
        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead>
                <tr>
                    <th>Date &amp; Heure</th>
                    <th>Médecin</th>
                    <th>Motif</th>
                    <th>Observations</th>
                    <th>Statut</th>
                    <th class="text-end">Action</th>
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
                            <c:if test="${c.medecin != null}">
                                <div class="fw-semibold">Dr. ${c.medecin.prenom} ${c.medecin.nom}</div>
                                <div class="small muted">${c.medecin.specialite}</div>
                            </c:if>
                            <c:if test="${c.medecin == null}"><span class="muted">Non assigné</span></c:if>
                        </td>
                        <td>${c.motif}</td>
                        <td class="small muted">${not empty c.observations ? c.observations : '—'}</td>
                        <td>
                            <c:choose>
                                <c:when test="${c.statut == 'DEMANDEE'}"><span class="badge text-bg-warning">Demandée</span></c:when>
                                <c:when test="${c.statut == 'PROGRAMMEE'}"><span class="badge text-bg-info">Programmée</span></c:when>
                                <c:when test="${c.statut == 'EFFECTUEE'}"><span class="badge text-bg-success">Effectuée</span></c:when>
                                <c:otherwise><span class="badge text-bg-secondary">Annulée</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end">
                            <c:if test="${c.statut == 'DEMANDEE'}">
                                <form method="post" class="d-inline"
                                      action="${pageContext.request.contextPath}/patient/${patientCourant.id}/annuler/${c.id}"
                                      onsubmit="return confirm('Annuler cette demande ?')">
                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                    <button type="submit" class="btn btn-sm btn-outline-danger">Annuler</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty consultations}">
                    <tr><td colspan="6" class="text-center muted py-4">Aucune consultation trouvée.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Grouped History By Doctor -->
    <c:if test="${selectedMedecinId == null and not empty historyByDoctor}">
        <h5 class="fw-bold mb-3">Historique classé par médecin</h5>
        <div class="row g-3">
            <c:forEach var="entry" items="${historyByDoctor}">
                <div class="col-md-6">
                    <div class="card p-4 h-100">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h6 class="fw-bold mb-0">${entry.key}</h6>
                            <span class="badge text-bg-light border">${entry.value.size()} visite(s)</span>
                        </div>
                        <div class="d-flex flex-column gap-2">
                            <c:forEach var="vc" items="${entry.value}">
                                <div class="border rounded-3 p-3">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="fw-semibold small">${vc.dateConsultation} à ${vc.heure}</span>
                                        <span class="badge ${vc.statut == 'EFFECTUEE' ? 'text-bg-success' : (vc.statut == 'PROGRAMMEE' ? 'text-bg-info' : (vc.statut == 'DEMANDEE' ? 'text-bg-warning' : 'text-bg-secondary'))}">
                                            ${vc.statut}
                                        </span>
                                    </div>
                                    <div class="small">${vc.motif}</div>
                                    <c:if test="${not empty vc.observations}">
                                        <div class="small muted mt-1">${vc.observations}</div>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:if>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
