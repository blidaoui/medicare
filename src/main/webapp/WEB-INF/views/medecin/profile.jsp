<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <span class="eyebrow">Espace médecin</span>
                    <h1 class="page-title mb-0">Mon profil médecin</h1>
                </div>
                <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/medecin/dashboard">← Dashboard</a>
            </div>

            <div class="card p-4 mb-4">
                <div class="d-flex align-items-center gap-3 pb-3 mb-4 border-bottom">
                    <div class="avatar-circle">
                        ${not empty profile.prenom ? profile.prenom.substring(0,1) : 'D'}${not empty profile.nom ? profile.nom.substring(0,1) : 'R'}
                    </div>
                    <div>
                        <h5 class="fw-bold mb-0">Dr. ${profile.prenom} ${profile.nom}</h5>
                        <div class="muted small">${profile.specialite} · ${profile.email}</div>
                    </div>
                </div>

                <form:form method="post" modelAttribute="profile" action="${pageContext.request.contextPath}/medecin/profile">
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
                            <label class="form-label fw-semibold">Spécialité</label>
                            <form:input path="specialite" cssClass="form-control"/>
                            <form:errors path="specialite" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Adresse e-mail</label>
                            <form:input path="email" type="email" cssClass="form-control"/>
                            <form:errors path="email" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Téléphone</label>
                            <form:input path="telephone" cssClass="form-control" placeholder="+216 ..."/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Adresse du cabinet</label>
                            <form:input path="adresse" cssClass="form-control"/>
                        </div>
                        <div class="col-12">
                            <label class="form-label fw-semibold">Présentation / Bio</label>
                            <form:textarea path="bio" rows="3" cssClass="form-control" placeholder="Expérience, horaires, parcours..."/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Nouveau mot de passe (optionnel)</label>
                            <form:password path="newPassword" cssClass="form-control" placeholder="Laisser vide pour ne pas changer"/>
                            <form:errors path="newPassword" cssClass="text-danger small"/>
                        </div>
                    </div>
                    <div class="d-flex justify-content-end mt-4">
                        <button type="submit" class="btn btn-primary">Enregistrer les modifications</button>
                    </div>
                </form:form>
            </div>

            <div class="card p-4 danger-zone">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-3">
                    <div>
                        <h6 class="fw-bold text-danger mb-1">Supprimer mon compte médecin</h6>
                        <p class="muted small mb-0">Cette action supprime définitivement votre profil et votre accès à la plateforme.</p>
                    </div>
                    <form method="post" action="${pageContext.request.contextPath}/medecin/profile/delete"
                          onsubmit="return confirm('Êtes-vous sûr de vouloir supprimer définitivement votre profil médecin ?')">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <button type="submit" class="btn btn-danger">Supprimer mon profil</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
