<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <span class="eyebrow">Administration</span>
                    <h2 class="page-title mb-0">${isEdit ? 'Modifier le compte utilisateur' : 'Nouvel utilisateur'}</h2>
                </div>
                <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/admin/dashboard">← Retour</a>
            </div>

            <div class="card p-4">
                <c:set var="actionUrl" value="${isEdit ? pageContext.request.contextPath.concat('/admin/users/').concat(form.id).concat('/update') : pageContext.request.contextPath.concat('/admin/users/save')}"/>
                <form:form method="post" modelAttribute="form" action="${actionUrl}">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Rôle</label>
                            <c:choose>
                                <c:when test="${isEdit}">
                                    <input type="text" class="form-control" value="${form.role}" readonly>
                                    <form:hidden path="role" id="roleSelect"/>
                                </c:when>
                                <c:otherwise>
                                    <form:select path="role" id="roleSelect" cssClass="form-select">
                                        <form:option value="ADMIN" label="Administrateur (secondaire)"/>
                                        <form:option value="MEDECIN" label="Médecin"/>
                                        <form:option value="PATIENT" label="Patient"/>
                                    </form:select>
                                </c:otherwise>
                            </c:choose>
                            <form:errors path="role" cssClass="text-danger small"/>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Adresse e-mail</label>
                            <form:input path="email" type="email" cssClass="form-control" placeholder="utilisateur@medicare.tn"/>
                            <form:errors path="email" cssClass="text-danger small"/>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">
                                ${isEdit ? 'Nouveau mot de passe (optionnel)' : 'Mot de passe'}
                            </label>
                            <form:password path="password" cssClass="form-control"
                                           placeholder="${isEdit ? 'Laisser vide pour ne pas modifier' : 'Minimum 8 caractères'}"/>
                            <form:errors path="password" cssClass="text-danger small"/>
                        </div>

                        <div class="col-md-6 d-flex align-items-end">
                            <div class="form-check form-switch mb-2">
                                <form:checkbox path="enabled" cssClass="form-check-input" id="enabledSwitch"/>
                                <label class="form-check-label fw-semibold" for="enabledSwitch">Compte actif</label>
                            </div>
                        </div>
                    </div>

                    <!-- Profile Fields for MEDECIN & PATIENT -->
                    <div id="personFields" class="mt-4 pt-3 border-top">
                        <h6 class="fw-bold mb-3" id="personTitle">Informations personnelles</h6>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label">Nom</label>
                                <form:input path="nom" cssClass="form-control"/>
                                <form:errors path="nom" cssClass="text-danger small"/>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Prénom</label>
                                <form:input path="prenom" cssClass="form-control"/>
                                <form:errors path="prenom" cssClass="text-danger small"/>
                            </div>
                            <div class="col-md-6 doctor-only">
                                <label class="form-label">Spécialité</label>
                                <form:input path="specialite" cssClass="form-control" placeholder="Ex : Cardiologie, Médecine générale"/>
                            </div>
                            <div class="col-md-6 patient-only">
                                <label class="form-label">Date de naissance</label>
                                <form:input path="dateNaissance" type="date" cssClass="form-control"/>
                            </div>
                            <div class="col-md-6 patient-only">
                                <label class="form-label">Groupe sanguin</label>
                                <form:select path="groupeSanguin" cssClass="form-select">
                                    <form:option value="" label="-- Non renseigné --"/>
                                    <form:option value="A+" label="A+"/><form:option value="A-" label="A-"/>
                                    <form:option value="B+" label="B+"/><form:option value="B-" label="B-"/>
                                    <form:option value="AB+" label="AB+"/><form:option value="AB-" label="AB-"/>
                                    <form:option value="O+" label="O+"/><form:option value="O-" label="O-"/>
                                </form:select>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Téléphone</label>
                                <form:input path="telephone" cssClass="form-control"/>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Adresse</label>
                                <form:input path="adresse" cssClass="form-control"/>
                            </div>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end gap-2 mt-4">
                        <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/admin/dashboard">Annuler</a>
                        <button type="submit" class="btn btn-primary">${isEdit ? 'Enregistrer les modifications' : 'Créer le compte'}</button>
                    </div>
                </form:form>
            </div>
        </div>
    </div>
</main>

<script>
    (function () {
        const roleEl = document.getElementById('roleSelect');
        const personFields = document.getElementById('personFields');
        const personTitle = document.getElementById('personTitle');
        const doctorOnly = document.querySelectorAll('.doctor-only');
        const patientOnly = document.querySelectorAll('.patient-only');

        function syncRoleFields() {
            const r = roleEl.value;
            if (r === 'ADMIN') {
                personFields.style.display = 'none';
            } else {
                personFields.style.display = 'block';
                personTitle.textContent = r === 'MEDECIN' ? 'Informations du médecin' : 'Informations du patient';
                doctorOnly.forEach(el => el.style.display = (r === 'MEDECIN') ? 'block' : 'none');
                patientOnly.forEach(el => el.style.display = (r === 'PATIENT') ? 'block' : 'none');
            }
        }
        roleEl.addEventListener('change', syncRoleFields);
        syncRoleFields();
    })();
</script>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
