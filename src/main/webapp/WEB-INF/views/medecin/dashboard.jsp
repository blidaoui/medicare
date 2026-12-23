<%@ page pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/header.jsp" %>
<main class="page-wrap">
    <div class="d-flex justify-content-between align-items-end flex-wrap gap-3 mb-4">
        <div class="d-flex align-items-center gap-3">
            <div class="avatar-circle">
                ${medecinCourant != null && not empty medecinCourant.prenom ? medecinCourant.prenom.substring(0,1) : 'D'}${medecinCourant != null && not empty medecinCourant.nom ? medecinCourant.nom.substring(0,1) : 'R'}
            </div>
            <div>
                <span class="eyebrow">Espace médecin · ${medecinCourant != null ? medecinCourant.specialite : 'Médecine générale'}</span>
                <h1 class="page-title mb-1">
                    Bonjour <c:if test="${medecinCourant != null}">Dr. ${medecinCourant.prenom} ${medecinCourant.nom}</c:if>
                </h1>
                <p class="muted mb-0">Pilotage de vos consultations, demandes et dossiers médicaux.</p>
            </div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/medecin/profile">Mon profil</a>
            <a class="btn btn-outline-primary" href="${pageContext.request.contextPath}/medecin/patients">Dossiers patients</a>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/medecin/consultations/nouvelle">+ Nouvelle consultation</a>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">♙</div>
                <div class="muted mt-3">Mes patients</div>
                <div class="stat-value">${nbPatients}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">◷</div>
                <div class="muted mt-3">Demandes en attente</div>
                <div class="stat-value">${nbDemandes}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">▤</div>
                <div class="muted mt-3">Programmées</div>
                <div class="stat-value">${nbProgrammees}</div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="card stat-card">
                <div class="stat-icon">✓</div>
                <div class="muted mt-3">Effectuées</div>
                <div class="stat-value">${nbEffectuees}</div>
            </div>
        </div>
    </div>

    <!-- Analytics Section -->
    <div class="row g-4 mb-4">
        <div class="col-lg-8">
            <div class="card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Courbe analytique de votre activité</h5>
                        <p class="muted small mb-0">Consultations des 6 derniers mois</p>
                    </div>
                    <a class="btn btn-sm btn-outline-primary" href="${pageContext.request.contextPath}/medecin/consultations">Toutes les consultations</a>
                </div>
                <div class="chart-box">
                    <canvas id="doctorActivityChart"></canvas>
                </div>
            </div>
        </div>
        <div class="col-lg-4">
            <div class="card p-4 h-100">
                <h5 class="fw-bold mb-1">Répartition des statuts</h5>
                <p class="muted small mb-3">Vue synthétique de vos rendez-vous</p>
                <div class="chart-box-sm">
                    <canvas id="doctorStatusChart"></canvas>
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

    <!-- Organized Action Queues -->
    <div class="row g-4">
        <div class="col-lg-6">
            <div class="card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Demandes à confirmer</h5>
                        <p class="muted small mb-0">Validation rapide des demandes patients</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/medecin/consultations?statut=DEMANDEE" class="small fw-semibold">Voir tout</a>
                </div>
                <c:if test="${empty demandesRecentes}">
                    <p class="muted text-center py-4 mb-0">Aucune demande en attente.</p>
                </c:if>
                <c:if test="${not empty demandesRecentes}">
                    <div class="list-group list-group-flush">
                        <c:forEach var="c" items="${demandesRecentes}">
                            <div class="list-group-item px-0 py-3 d-flex justify-content-between align-items-center gap-2 flex-wrap">
                                <div>
                                    <div class="fw-semibold">
                                        <a class="text-decoration-none" href="${pageContext.request.contextPath}/medecin/patients/${c.patient.id}/dossier">
                                            ${c.patient.prenom} ${c.patient.nom}
                                        </a>
                                    </div>
                                    <div class="small muted">${c.dateConsultation} à ${c.heure} · ${c.motif}</div>
                                </div>
                                <div class="d-flex gap-1">
                                    <form method="post" action="${pageContext.request.contextPath}/medecin/consultations/statut/${c.id}/PROGRAMMEE">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button type="submit" class="btn btn-sm btn-info text-white">Confirmer</button>
                                    </form>
                                    <a class="btn btn-sm btn-outline-secondary"
                                       href="${pageContext.request.contextPath}/medecin/patients/${c.patient.id}/dossier">Dossier</a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:if>
            </div>
        </div>

        <div class="col-lg-6">
            <div class="card p-4 h-100">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div>
                        <h5 class="fw-bold mb-1">Consultations programmées</h5>
                        <p class="muted small mb-0">Rendez-vous confirmés à venir</p>
                    </div>
                    <a href="${pageContext.request.contextPath}/medecin/consultations?statut=PROGRAMMEE" class="small fw-semibold">Voir tout</a>
                </div>
                <c:if test="${empty prochainesConsultations}">
                    <p class="muted text-center py-4 mb-0">Aucune consultation programmée.</p>
                </c:if>
                <c:if test="${not empty prochainesConsultations}">
                    <div class="list-group list-group-flush">
                        <c:forEach var="c" items="${prochainesConsultations}">
                            <div class="list-group-item px-0 py-3 d-flex justify-content-between align-items-center gap-2 flex-wrap">
                                <div>
                                    <div class="fw-semibold">
                                        <a class="text-decoration-none" href="${pageContext.request.contextPath}/medecin/patients/${c.patient.id}/dossier">
                                            ${c.patient.prenom} ${c.patient.nom}
                                        </a>
                                    </div>
                                    <div class="small muted">${c.dateConsultation} à ${c.heure} · ${c.motif}</div>
                                </div>
                                <div class="d-flex gap-1">
                                    <form method="post" action="${pageContext.request.contextPath}/medecin/consultations/statut/${c.id}/EFFECTUEE">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button type="submit" class="btn btn-sm btn-success">Effectuée</button>
                                    </form>
                                    <a class="btn btn-sm btn-outline-primary"
                                       href="${pageContext.request.contextPath}/medecin/consultations/modifier/${c.id}">Modifier</a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:if>
            </div>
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

        const actCtx = document.getElementById('doctorActivityChart');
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

        const stCtx = document.getElementById('doctorStatusChart');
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
