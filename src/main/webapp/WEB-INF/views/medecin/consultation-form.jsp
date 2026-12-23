<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="row justify-content-center">
        <div class="col-lg-8">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <span class="eyebrow">Espace médecin</span>
                    <h2 class="page-title mb-0">${consultation.id != null ? 'Modifier la consultation' : 'Programmer une consultation'}</h2>
                </div>
                <a href="${pageContext.request.contextPath}/medecin/consultations" class="btn btn-outline-secondary">← Retour</a>
            </div>

            <div class="card p-4">
                <form:form method="post" modelAttribute="consultation"
                           action="${pageContext.request.contextPath}/medecin/consultations/save">
                    <form:hidden path="id"/>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Patient</label>
                        <form:select path="patient.id" cssClass="form-select">
                            <form:option value="" label="-- Choisir un patient --"/>
                            <form:options items="${patients}" itemValue="id" itemLabel="nomComplet"/>
                        </form:select>
                        <form:errors path="patient.id" cssClass="text-danger small"/>
                    </div>

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Date</label>
                            <form:input type="date" path="dateConsultation" cssClass="form-control"/>
                            <form:errors path="dateConsultation" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Heure</label>
                            <form:input type="time" path="heure" cssClass="form-control"/>
                            <form:errors path="heure" cssClass="text-danger small"/>
                        </div>
                    </div>

                    <div class="mt-3">
                        <label class="form-label fw-semibold">Motif</label>
                        <form:input path="motif" cssClass="form-control"/>
                        <form:errors path="motif" cssClass="text-danger small"/>
                    </div>

                    <div class="mt-3">
                        <label class="form-label fw-semibold">Observations</label>
                        <form:textarea path="observations" rows="3" cssClass="form-control"/>
                    </div>

                    <div class="mt-3">
                        <label class="form-label fw-semibold">Statut</label>
                        <form:select path="statut" items="${statuts}" cssClass="form-select"/>
                    </div>

                    <div class="d-flex justify-content-end gap-2 mt-4">
                        <a href="${pageContext.request.contextPath}/medecin/consultations" class="btn btn-outline-secondary">Annuler</a>
                        <button type="submit" class="btn btn-success">Enregistrer</button>
                    </div>
                </form:form>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
