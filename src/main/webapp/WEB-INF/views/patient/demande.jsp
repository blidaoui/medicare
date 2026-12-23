<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<main class="page-wrap">
    <div class="row justify-content-center">
        <div class="col-lg-6">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <span class="eyebrow">Espace patient</span>
                    <h2 class="page-title mb-0">Demande de consultation</h2>
                </div>
                <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/patient/dashboard">← Retour</a>
            </div>

            <div class="card p-4">
                <form:form method="post" modelAttribute="consultation"
                           action="${pageContext.request.contextPath}/patient/${patientCourant.id}/demande">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Médecin souhaité</label>
                        <select name="medecinId" class="form-select">
                            <c:forEach var="m" items="${medecins}">
                                <option value="${m.id}" ${consultation.medecin != null && consultation.medecin.id == m.id ? 'selected' : ''}>
                                    Dr. ${m.prenom} ${m.nom} — ${m.specialite}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Date souhaitée</label>
                            <form:input type="date" path="dateConsultation" cssClass="form-control"/>
                            <form:errors path="dateConsultation" cssClass="text-danger small"/>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Heure souhaitée</label>
                            <form:input type="time" path="heure" cssClass="form-control"/>
                            <form:errors path="heure" cssClass="text-danger small"/>
                        </div>
                    </div>
                    <div class="mt-3">
                        <label class="form-label fw-semibold">Motif</label>
                        <form:textarea path="motif" rows="3" cssClass="form-control" placeholder="Décrivez brièvement le motif de votre visite..."/>
                        <form:errors path="motif" cssClass="text-danger small"/>
                    </div>
                    <button type="submit" class="btn btn-success w-100 mt-4">Envoyer la demande</button>
                </form:form>
            </div>
        </div>
    </div>
</main>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
