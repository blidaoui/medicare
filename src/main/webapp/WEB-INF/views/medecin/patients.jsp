<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div>
            <span class="eyebrow">Espace médecin</span>
            <h1 class="page-title mb-1">Patients &amp; Dossiers médicaux</h1>
            <p class="muted mb-0">Recherchez un dossier par nom, e-mail, groupe sanguin, date de naissance ou date de rendez-vous.</p>
        </div>
        <a href="${pageContext.request.contextPath}/medecin/patients/nouveau" class="btn btn-primary">+ Nouveau patient</a>
    </div>

    <div class="card p-4 mb-4">
        <form class="row g-3 align-items-end" method="get" action="${pageContext.request.contextPath}/medecin/patients">
            <div class="col-md-4">
                <label class="form-label small fw-semibold">Nom, prénom, téléphone, groupe sanguin ou mot-clé</label>
                <input name="q" value="${q}" class="form-control" placeholder="Ex : Ben Ali, A+, diabète, +216...">
            </div>
            <div class="col-md-3">
                <label class="form-label small fw-semibold">Date de naissance</label>
                <input type="date" name="dateNaissance" value="${dateNaissance}" class="form-control">
            </div>
            <div class="col-md-3">
                <label class="form-label small fw-semibold">Date de rendez-vous</label>
                <input type="date" name="dateRendezVous" value="${dateRendezVous}" class="form-control">
            </div>
            <div class="col-md-2 d-flex gap-2">
                <button type="submit" class="btn btn-primary w-100">Rechercher</button>
                <a href="${pageContext.request.contextPath}/medecin/patients" class="btn btn-outline-secondary" title="Réinitialiser">↺</a>
            </div>
        </form>
    </div>

    <div class="card p-4">
        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead>
                <tr>
                    <th>Patient</th>
                    <th>Naissance</th>
                    <th>Groupe</th>
                    <th>Téléphone</th>
                    <th>E-mail</th>
                    <th class="text-end">Actions</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="p" items="${patients}">
                    <tr>
                        <td class="fw-semibold">${p.nom} ${p.prenom}</td>
                        <td>${p.dateNaissance != null ? p.dateNaissance : '—'}</td>
                        <td>
                            <c:if test="${not empty p.groupeSanguin}"><span class="badge text-bg-danger">${p.groupeSanguin}</span></c:if>
                            <c:if test="${empty p.groupeSanguin}"><span class="muted small">—</span></c:if>
                        </td>
                        <td>${not empty p.telephone ? p.telephone : '—'}</td>
                        <td>${not empty p.email ? p.email : '—'}</td>
                        <td class="text-end text-nowrap">
                            <a class="btn btn-sm btn-primary"
                               href="${pageContext.request.contextPath}/medecin/patients/${p.id}/dossier">Dossier médical</a>
                            <a class="btn btn-sm btn-outline-secondary"
                               href="${pageContext.request.contextPath}/medecin/patients/modifier/${p.id}">Modifier</a>
                            <form method="post" class="d-inline"
                                  action="${pageContext.request.contextPath}/medecin/patients/supprimer/${p.id}"
                                  onsubmit="return confirm('Supprimer ce patient et son dossier ?')">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Supprimer</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty patients}">
                    <tr><td colspan="6" class="text-center muted py-4">Aucun dossier patient ne correspond à ces critères.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
