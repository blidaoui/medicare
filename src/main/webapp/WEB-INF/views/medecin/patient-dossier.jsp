<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div class="d-flex align-items-center gap-3">
            <div class="avatar-circle">
                ${not empty patient.prenom ? patient.prenom.substring(0,1) : 'P'}${not empty patient.nom ? patient.nom.substring(0,1) : ''}
            </div>
            <div>
                <span class="eyebrow">Dossier médical</span>
                <h1 class="page-title mb-1">${patient.prenom} ${patient.nom}</h1>
                <div class="muted small">
                    <c:if test="${patient.dateNaissance != null}">Né(e) le ${patient.dateNaissance} · </c:if>
                    ${not empty patient.email ? patient.email : 'Sans e-mail'}
                    <c:if test="${not empty patient.groupeSanguin}">
                        · <span class="badge text-bg-danger">${patient.groupeSanguin}</span>
                    </c:if>
                </div>
            </div>
        </div>
        <div class="d-flex gap-2">
            <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/medecin/patients">← Tous les dossiers</a>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/medecin/consultations/nouvelle?patientId=${patient.id}">+ Programmer consultation</a>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-lg-5">
            <div class="card p-4">
                <h5 class="fw-bold mb-3">Informations &amp; Suivi médical</h5>
                <form method="post" action="${pageContext.request.contextPath}/medecin/patients/${patient.id}/dossier">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Date de naissance</label>
                            <input type="date" name="dateNaissance" value="${patient.dateNaissance}" class="form-control">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Groupe sanguin</label>
                            <select name="groupeSanguin" class="form-select">
                                <option value="">-- Non renseigné --</option>
                                <option value="A+" ${patient.groupeSanguin == 'A+' ? 'selected' : ''}>A+</option>
                                <option value="A-" ${patient.groupeSanguin == 'A-' ? 'selected' : ''}>A-</option>
                                <option value="B+" ${patient.groupeSanguin == 'B+' ? 'selected' : ''}>B+</option>
                                <option value="B-" ${patient.groupeSanguin == 'B-' ? 'selected' : ''}>B-</option>
                                <option value="AB+" ${patient.groupeSanguin == 'AB+' ? 'selected' : ''}>AB+</option>
                                <option value="AB-" ${patient.groupeSanguin == 'AB-' ? 'selected' : ''}>AB-</option>
                                <option value="O+" ${patient.groupeSanguin == 'O+' ? 'selected' : ''}>O+</option>
                                <option value="O-" ${patient.groupeSanguin == 'O-' ? 'selected' : ''}>O-</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Téléphone</label>
                            <input type="text" name="telephone" value="${patient.telephone}" class="form-control">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Adresse</label>
                            <input type="text" name="adresse" value="${patient.adresse}" class="form-control">
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Allergies connues</label>
                            <textarea name="allergies" rows="2" class="form-control" placeholder="Aucune allergie signalée">${patient.allergies}</textarea>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Antécédents médicaux &amp; chirurgicaux</label>
                            <textarea name="antecedents" rows="3" class="form-control" placeholder="Antécédents familiaux, maladies chroniques...">${patient.antecedents}</textarea>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Traitements en cours</label>
                            <textarea name="traitementsEnCours" rows="2" class="form-control" placeholder="Ordonnances actives...">${patient.traitementsEnCours}</textarea>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Notes médicales du cabinet</label>
                            <textarea name="notesMedicales" rows="3" class="form-control" placeholder="Observations générales...">${patient.notesMedicales}</textarea>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-success w-100 mt-4">Enregistrer le dossier médical</button>
                </form>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="card p-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Historique des consultations (${consultations.size()})</h5>
                        <p class="muted small mb-0">Toutes les visites et observations associées à ce patient</p>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead>
                        <tr>
                            <th>Date</th>
                            <th>Médecin</th>
                            <th>Motif &amp; Observations</th>
                            <th>Statut</th>
                            <th></th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="c" items="${consultations}">
                            <tr>
                                <td class="text-nowrap">
                                    <div class="fw-semibold">${c.dateConsultation}</div>
                                    <div class="small muted">${c.heure}</div>
                                </td>
                                <td class="small">
                                    <c:if test="${c.medecin != null}">Dr. ${c.medecin.prenom} ${c.medecin.nom}</c:if>
                                    <c:if test="${c.medecin == null}"><span class="muted">—</span></c:if>
                                </td>
                                <td>
                                    <div class="fw-semibold">${c.motif}</div>
                                    <c:if test="${not empty c.observations}">
                                        <div class="small muted">${c.observations}</div>
                                    </c:if>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${c.statut == 'DEMANDEE'}"><span class="badge text-bg-warning">Demandée</span></c:when>
                                        <c:when test="${c.statut == 'PROGRAMMEE'}"><span class="badge text-bg-info">Programmée</span></c:when>
                                        <c:when test="${c.statut == 'EFFECTUEE'}"><span class="badge text-bg-success">Effectuée</span></c:when>
                                        <c:otherwise><span class="badge text-bg-secondary">Annulée</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="text-end">
                                    <a class="btn btn-sm btn-outline-primary"
                                       href="${pageContext.request.contextPath}/medecin/consultations/modifier/${c.id}">Modifier</a>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty consultations}">
                            <tr><td colspan="5" class="text-center muted py-4">Aucune consultation enregistrée pour ce patient.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
