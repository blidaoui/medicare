<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div class="d-flex align-items-center gap-3">
            <div class="avatar-circle">
                ${not empty profile.prenom ? profile.prenom.substring(0,1) : 'P'}${not empty profile.nom ? profile.nom.substring(0,1) : ''}
            </div>
            <div>
                <span class="eyebrow">Espace patient</span>
                <h1 class="page-title mb-0">Mon profil &amp; Dossier</h1>
            </div>
        </div>
        <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/patient/dashboard">← Dashboard</a>
    </div>

    <div class="row g-4">
        <div class="col-lg-7">
            <div class="card p-4 mb-4">
                <h5 class="fw-bold mb-3">Informations personnelles</h5>
                <form:form method="post" modelAttribute="profile" action="${pageContext.request.contextPath}/patient/profile">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Nom</label>
                            <form:input path="nom" cssClass="form-control"/>
                            <form:errors path="nom" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Prénom</label>
                            <form:input path="prenom" cssClass="form-control"/>
                            <form:errors path="prenom" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Date de naissance</label>
                            <form:input path="dateNaissance" type="date" cssClass="form-control"/>
                            <form:errors path="dateNaissance" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Téléphone</label>
                            <form:input path="telephone" cssClass="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Adresse e-mail</label>
                            <form:input path="email" type="email" cssClass="form-control"/>
                            <form:errors path="email" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Adresse</label>
                            <form:input path="adresse" cssClass="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Nouveau mot de passe (optionnel)</label>
                            <form:password path="newPassword" cssClass="form-control" placeholder="Laisser vide pour conserver"/>
                            <form:errors path="newPassword" cssClass="text-danger small"/>
                        </div>
                    </div>
                    <div class="d-flex justify-content-end mt-4">
                        <button type="submit" class="btn btn-primary">Mettre à jour mon profil</button>
                    </div>
                </form:form>
            </div>

            <div class="card p-4 danger-zone">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
                    <div>
                        <h6 class="fw-bold text-danger mb-1">Supprimer mon compte</h6>
                        <p class="muted small mb-0">Supprime définitivement votre compte et votre historique de rendez-vous.</p>
                    </div>
                    <form method="post" action="${pageContext.request.contextPath}/patient/profile/delete"
                          onsubmit="return confirm('Confirmer la suppression définitive de votre compte ?')">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <button type="submit" class="btn btn-danger">Supprimer mon compte</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="card p-4">
                <h5 class="fw-bold mb-1">Mon dossier médical</h5>
                <p class="muted small mb-3">Données renseignées par votre médecin</p>
                <div class="d-flex flex-column gap-3">
                    <div class="p-3 rounded-3 bg-light">
                        <div class="small muted">Groupe sanguin</div>
                        <div class="fw-bold mt-1">
                            ${not empty patientCourant.groupeSanguin ? patientCourant.groupeSanguin : 'Non renseigné'}
                        </div>
                    </div>
                    <div class="p-3 rounded-3 bg-light">
                        <div class="small muted">Allergies</div>
                        <div class="mt-1">${not empty patientCourant.allergies ? patientCourant.allergies : 'Aucune allergie enregistrée'}</div>
                    </div>
                    <div class="p-3 rounded-3 bg-light">
                        <div class="small muted">Antécédents médicaux</div>
                        <div class="mt-1">${not empty patientCourant.antecedents ? patientCourant.antecedents : 'Aucun antécédent enregistré'}</div>
                    </div>
                    <div class="p-3 rounded-3 bg-light">
                        <div class="small muted">Traitements en cours</div>
                        <div class="mt-1">${not empty patientCourant.traitementsEnCours ? patientCourant.traitementsEnCours : 'Aucun traitement en cours'}</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
