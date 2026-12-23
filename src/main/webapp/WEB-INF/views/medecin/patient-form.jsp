<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <span class="eyebrow">Espace médecin</span>
                    <h2 class="page-title mb-0">${patient.id != null ? 'Modifier la fiche patient' : 'Nouveau patient'}</h2>
                </div>
                <a href="${pageContext.request.contextPath}/medecin/patients" class="btn btn-outline-secondary">← Retour</a>
            </div>

            <div class="card p-4">
                <form:form method="post" modelAttribute="patient"
                           action="${pageContext.request.contextPath}/medecin/patients/save">
                    <form:hidden path="id"/>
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
                            <form:input type="date" path="dateNaissance" cssClass="form-control"/>
                            <form:errors path="dateNaissance" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Groupe sanguin</label>
                            <form:select path="groupeSanguin" cssClass="form-select">
                                <form:option value="" label="-- Non renseigné --"/>
                                <form:option value="A+" label="A+"/><form:option value="A-" label="A-"/>
                                <form:option value="B+" label="B+"/><form:option value="B-" label="B-"/>
                                <form:option value="AB+" label="AB+"/><form:option value="AB-" label="AB-"/>
                                <form:option value="O+" label="O+"/><form:option value="O-" label="O-"/>
                            </form:select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Téléphone</label>
                            <form:input path="telephone" cssClass="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Email</label>
                            <form:input path="email" cssClass="form-control"/>
                            <form:errors path="email" cssClass="text-danger small"/>
                        </div>
                        <div class="col-12">
                            <label class="form-label fw-semibold">Adresse</label>
                            <form:input path="adresse" cssClass="form-control"/>
                        </div>
                        <div class="col-12 pt-3 border-top">
                            <h6 class="fw-bold mb-2">Dossier médical</h6>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Allergies</label>
                            <form:textarea path="allergies" rows="2" cssClass="form-control" placeholder="Médicaments, aliments..."/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Antécédents médicaux</label>
                            <form:textarea path="antecedents" rows="2" cssClass="form-control" placeholder="Pathologies, chirurgies..."/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Traitements en cours</label>
                            <form:textarea path="traitementsEnCours" rows="2" cssClass="form-control"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label">Notes médicales</label>
                            <form:textarea path="notesMedicales" rows="2" cssClass="form-control"/>
                        </div>
                    </div>
                    <div class="d-flex justify-content-end gap-2 mt-4">
                        <a href="${pageContext.request.contextPath}/medecin/patients" class="btn btn-outline-secondary">Annuler</a>
                        <button type="submit" class="btn btn-success">Enregistrer</button>
                    </div>
                </form:form>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
