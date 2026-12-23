<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<h3 class="mb-4">Espace patient : qui êtes-vous ?</h3>
<c:if test="${empty patients}">
    <div class="alert alert-info">Aucun patient enregistré. Le médecin doit d'abord créer un patient.</div>
</c:if>
<div class="row g-3">
    <c:forEach var="p" items="${patients}">
        <div class="col-md-4">
            <div class="card shadow-sm"><div class="card-body d-flex justify-content-between align-items-center">
                <span>${p.nom} ${p.prenom}</span>
                <a class="btn btn-success btn-sm" href="${pageContext.request.contextPath}/patient/${p.id}/rendezvous">Accéder</a>
            </div></div>
        </div>
    </c:forEach>
</div>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>