<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div>
            <span class="eyebrow">Administration</span>
            <h1 class="page-title mb-1">Tableau de bord &amp; Utilisateurs</h1>
            <p class="muted mb-0">Gestion complète des administrateurs, médecins, patients et suivi analytique.</p>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin/users/new?role=ADMIN">+ Admin secondaire</a>
            <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/admin/users/new?role=MEDECIN">+ Médecin</a>
            <a class="btn btn-success" href="${pageContext.request.contextPath}/admin/users/new?role=PATIENT">+ Patient</a>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">🛡</div>
                <div class="muted mt-3">Administrateurs</div>
                <div class="stat-value">${nbAdmins}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">✚</div>
                <div class="muted mt-3">Médecins</div>
                <div class="stat-value">${nbMedecins}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">♙</div>
                <div class="muted mt-3">Patients</div>
                <div class="stat-value">${nbPatients}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">▤</div>
                <div class="muted mt-3">Consultations (${nbDemandes} en attente)</div>
                <div class="stat-value">${nbConsultations}</div>
            </div>
        </div>
    </div>

    <!-- Analytics Curves -->
    <div class="row g-4 mb-4">
        <div class="col-lg-8">
            <div class="card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Courbe analytique des consultations</h5>
                        <p class="muted small mb-0">Évolution mensuelle sur les 6 derniers mois</p>
                    </div>
                    <span class="badge text-bg-light border">Total : ${nbConsultations}</span>
                </div>
                <div class="chart-box">
                    <canvas id="adminActivityChart"></canvas>
                </div>
            </div>
        </div>
        <div class="col-lg-4">
            <div class="card p-4 h-100">
                <h5 class="fw-bold mb-1">Répartition par statut</h5>
                <p class="muted small mb-3">État global des rendez-vous</p>
                <div class="chart-box-sm">
                    <canvas id="adminStatusChart"></canvas>
                </div>
                <div class="d-flex flex-wrap gap-2 mt-3 justify-content-center small">
                    <span class="badge text-bg-warning">Demandées: ${nbDemandes}</span>
                    <span class="badge text-bg-info">Programmées: ${nbProgrammees}</span>
                    <span class="badge text-bg-success">Effectuées: ${nbEffectuees}</span>
                    <span class="badge text-bg-secondary">Annulées: ${nbAnnulees}</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Users CRUD Section -->
    <div class="card p-4">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-3">
            <div>
                <h5 class="fw-bold mb-1">Gestion des comptes (${nbComptes})</h5>
                <p class="muted small mb-0">Créer, modifier, activer/désactiver ou supprimer tout utilisateur</p>
            </div>
            <div class="d-flex flex-wrap gap-2">
                <a class="btn btn-sm ${selectedRole == 'ALL' ? 'btn-dark' : 'btn-outline-dark'}"
                   href="${pageContext.request.contextPath}/admin/dashboard?role=ALL&q=${q}">Tous</a>
                <a class="btn btn-sm ${selectedRole == 'ADMIN' ? 'btn-primary' : 'btn-outline-primary'}"
                   href="${pageContext.request.contextPath}/admin/dashboard?role=ADMIN&q=${q}">Admins</a>
                <a class="btn btn-sm ${selectedRole == 'MEDECIN' ? 'btn-info text-white' : 'btn-outline-info'}"
                   href="${pageContext.request.contextPath}/admin/dashboard?role=MEDECIN&q=${q}">Médecins</a>
                <a class="btn btn-sm ${selectedRole == 'PATIENT' ? 'btn-success' : 'btn-outline-success'}"
                   href="${pageContext.request.contextPath}/admin/dashboard?role=PATIENT&q=${q}">Patients</a>
            </div>
        </div>

        <form method="get" action="${pageContext.request.contextPath}/admin/dashboard" class="row g-2 mb-3">
            <input type="hidden" name="role" value="${selectedRole}">
            <div class="col-md-5">
                <input type="text" name="q" value="${q}" class="form-control"
                       placeholder="Rechercher par e-mail, nom, prénom ou spécialité...">
            </div>
            <div class="col-auto">
                <button type="submit" class="btn btn-primary">Rechercher</button>
                <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-outline-secondary">Réinitialiser</a>
            </div>
        </form>

        <div class="table-responsive">
            <table class="table table-hover align-middle">
                <thead>
                <tr>
                    <th>Utilisateur</th>
                    <th>E-mail</th>
                    <th>Rôle</th>
                    <th>Détails</th>
                    <th>État</th>
                    <th class="text-end">Actions</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="u" items="${comptes}">
                    <tr>
                        <td class="fw-semibold">
                            <c:choose>
                                <c:when test="${u.medecin != null}">Dr. ${u.medecin.prenom} ${u.medecin.nom}</c:when>
                                <c:when test="${u.patient != null}">${u.patient.prenom} ${u.patient.nom}</c:when>
                                <c:when test="${u.email.equalsIgnoreCase(primaryAdminEmail)}">Administrateur principal</c:when>
                                <c:otherwise>Administrateur secondaire</c:otherwise>
                            </c:choose>
                            <c:if test="${u.email.equalsIgnoreCase(currentAdminEmail)}">
                                <span class="badge text-bg-dark ms-1">Vous</span>
                            </c:if>
                        </td>
                        <td>${u.email}</td>
                        <td>
                            <c:choose>
                                <c:when test="${u.role == 'ADMIN'}"><span class="badge text-bg-primary">ADMIN</span></c:when>
                                <c:when test="${u.role == 'MEDECIN'}"><span class="badge text-bg-info">MÉDECIN</span></c:when>
                                <c:otherwise><span class="badge text-bg-success">PATIENT</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="small muted">
                            <c:choose>
                                <c:when test="${u.medecin != null}">${u.medecin.specialite}</c:when>
                                <c:when test="${u.patient != null}">
                                    <c:if test="${not empty u.patient.telephone}">${u.patient.telephone}</c:if>
                                    <c:if test="${empty u.patient.telephone}">Dossier patient #${u.patient.id}</c:if>
                                </c:when>
                                <c:otherwise>Accès gestion plateforme</c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <span class="badge ${u.enabled ? 'text-bg-success' : 'text-bg-secondary'}">
                                ${u.enabled ? 'Actif' : 'Désactivé'}
                            </span>
                        </td>
                        <td class="text-end text-nowrap">
                            <c:choose>
                                <c:when test="${u.email.equalsIgnoreCase(primaryAdminEmail)}">
                                    <span class="badge text-bg-warning text-dark">Protégé</span>
                                </c:when>
                                <c:otherwise>
                                    <a class="btn btn-sm btn-outline-primary"
                                       href="${pageContext.request.contextPath}/admin/users/${u.id}/edit">Modifier</a>
                                    <c:if test="${!u.email.equalsIgnoreCase(currentAdminEmail)}">
                                        <form method="post" class="d-inline"
                                              action="${pageContext.request.contextPath}/admin/users/${u.id}/toggle">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                            <button type="submit" class="btn btn-sm ${u.enabled ? 'btn-outline-warning' : 'btn-outline-success'}">
                                                ${u.enabled ? 'Désactiver' : 'Activer'}
                                            </button>
                                        </form>
                                        <form method="post" class="d-inline"
                                              action="${pageContext.request.contextPath}/admin/users/${u.id}/delete"
                                              onsubmit="return confirm('Supprimer définitivement ce compte ?')">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">Supprimer</button>
                                        </form>
                                    </c:if>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty comptes}">
                    <tr><td colspan="6" class="text-center muted py-4">Aucun utilisateur trouvé.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</main>

<script>
    (function () {
        if (typeof Chart === 'undefined') return;
        const labels = ${curveLabelsJson};
        const total = ${curveTotalJson};
        const programmee = ${curveProgrammeeJson};
        const effectuee = ${curveEffectueeJson};
        const demandee = ${curveDemandeeJson};

        const actCtx = document.getElementById('adminActivityChart');
        if (actCtx) {
            new Chart(actCtx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [
                        {
                            label: 'Total',
                            data: total,
                            borderColor: '#2878d0',
                            backgroundColor: 'rgba(40,120,208,0.12)',
                            fill: true,
                            tension: 0.35,
                            borderWidth: 3
                        },
                        {
                            label: 'Effectuées',
                            data: effectuee,
                            borderColor: '#20b8a6',
                            backgroundColor: 'rgba(32,184,166,0.08)',
                            fill: false,
                            tension: 0.35,
                            borderWidth: 2
                        },
                        {
                            label: 'Programmées',
                            data: programmee,
                            borderColor: '#0dcaf0',
                            fill: false,
                            tension: 0.35,
                            borderWidth: 2
                        },
                        {
                            label: 'Demandées',
                            data: demandee,
                            borderColor: '#f59e0b',
                            fill: false,
                            tension: 0.35,
                            borderWidth: 2
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { position: 'bottom' } },
                    scales: { y: { beginAtZero: true, ticks: { precision: 0 } } }
                }
            });
        }

        const stCtx = document.getElementById('adminStatusChart');
        if (stCtx) {
            new Chart(stCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Demandées', 'Programmées', 'Effectuées', 'Annulées'],
                    datasets: [{
                        data: [${nbDemandes}, ${nbProgrammees}, ${nbEffectuees}, ${nbAnnulees}],
                        backgroundColor: ['#f59e0b', '#0dcaf0', '#20b8a6', '#94a3b8'],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    cutout: '66%'
                }
            });
        }
    })();
</script>
<%@ include file="/WEB-INF/views/includes/footer.jsp" %>
