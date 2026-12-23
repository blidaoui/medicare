<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>MediCare</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/medicare.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
</head>
<body>
<nav class="navbar navbar-expand-lg app-navbar">
    <div class="container">
        <a class="navbar-brand brand" href="${pageContext.request.contextPath}/">
            <span class="brand-mark">✚</span>MediCare
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <div class="navbar-nav ms-auto align-items-lg-center gap-lg-1">
                <c:if test="${not empty pageContext.request.userPrincipal}">
                    <c:if test="${pageContext.request.isUserInRole('ROLE_ADMIN')}">
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">Administration</a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/admin/users/new?role=ADMIN">+ Nouvel utilisateur</a>
                    </c:if>
                    <c:if test="${pageContext.request.isUserInRole('ROLE_MEDECIN')}">
                        <a class="nav-link" href="${pageContext.request.contextPath}/medecin/dashboard">Dashboard</a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/medecin/patients">Dossiers patients</a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/medecin/consultations">Consultations</a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/medecin/profile">Mon profil</a>
                    </c:if>
                    <c:if test="${pageContext.request.isUserInRole('ROLE_PATIENT')}">
                        <a class="nav-link" href="${pageContext.request.contextPath}/patient/dashboard">Mon espace</a>
                        <a class="nav-link" href="${pageContext.request.contextPath}/patient/profile">Mon profil</a>
                    </c:if>
                    <span class="small muted px-2">${pageContext.request.userPrincipal.name}</span>
                    <form method="post" action="${pageContext.request.contextPath}/logout" class="d-inline">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <button class="btn btn-outline-secondary btn-sm" type="submit">Déconnexion</button>
                    </form>
                </c:if>
                <c:if test="${empty pageContext.request.userPrincipal}">
                    <a class="nav-link" href="${pageContext.request.contextPath}/login">Connexion</a>
                    <a class="btn btn-primary btn-sm ms-lg-2" href="${pageContext.request.contextPath}/register">Créer un compte</a>
                </c:if>
            </div>
        </div>
    </div>
</nav>
<c:if test="${param.deleted != null}">
    <div class="container mt-3"><div class="alert alert-info">Votre compte a été supprimé.</div></div>
</c:if>
<c:if test="${not empty success}">
    <div class="container mt-3"><div class="alert alert-success">${success}</div></div>
</c:if>
<c:if test="${not empty message}">
    <div class="container mt-3"><div class="alert alert-info">${message}</div></div>
</c:if>
<c:if test="${not empty errorMessage}">
    <div class="container mt-3"><div class="alert alert-danger">${errorMessage}</div></div>
</c:if>
