# MediCare— Plateforme médicale multi-rôles

Application web médicale développée avec **Spring Boot 4.2 (Java 21)**, **Spring Security**, **Spring Data JPA / MySQL 8**, **JSP / JSTL**, **Bootstrap 5** et **Chart.js**.

## Fonctionnalités

### Sécurité & Authentification
- Connexion sécurisée par e-mail et mot de passe (Spring Security + BCrypt).
- Trois rôles : `ADMIN`, `MEDECIN`, `PATIENT`, avec redirection automatique vers le tableau de bord correspondant.
- Inscription publique réservée aux patients (`/register`).
- Protection des routes par rôle, protection CSRF sur tous les formulaires `POST`, autorisation des dispatches JSP (`FORWARD`, `ERROR`) et encodage UTF-8 complet.

### Espace Administrateur (`/admin/**`)
- **CRUD complet des utilisateurs** : création d'administrateurs secondaires (`ADMIN`), de médecins (`MEDECIN`) et de patients (`PATIENT`), modification, activation/désactivation et suppression.
- **Protection de l'administrateur principal** (`admin@medicare.tn`) : protégé côté interface et backend contre toute modification, désactivation ou suppression.
- **Recherche & filtrage** des comptes par rôle et mot-clé (e-mail, nom, prénom, spécialité).
- **Analytique (Chart.js)** : courbe d'évolution des consultations sur les 6 derniers mois et répartition par statut.

### Espace Médecin (`/medecin/**`)
- **Tableau de bord organisé** : statistiques personnelles, validation rapide des demandes en attente, suivi des consultations programmées et courbe analytique d'activité (Chart.js).
- **Isolation par médecin** : chaque médecin ne voit et ne gère que ses propres consultations et les patients associés à son suivi.
- **Dossiers médicaux patients** (`/medecin/patients/{id}/dossier`) : groupe sanguin, allergies, antécédents médicaux, traitements en cours, notes médicales du cabinet et historique des consultations avec ce médecin.
- **Recherche multi-critères** (`/medecin/patients`) : recherche par nom, prénom, e-mail, téléphone, groupe sanguin, mot-clé médical, date de naissance ou date de rendez-vous.
- **Profil médecin** (`/medecin/profile`) : consultation, modification des informations/mot de passe et suppression du profil.

### Espace Patient (`/patient/**`)
- **Tableau de bord clair** : vue d'ensemble des rendez-vous, résumé du dossier médical et accès rapide aux praticiens disponibles.
- **Prise de rendez-vous** (`/patient/{id}/demande`) : demande de consultation avec sélection du médecin souhaité.
- **Historique par médecin** (`/patient/{id}/rendezvous`) : filtrage par médecin, vue regroupée par praticien et annulation des demandes en attente.
- **Profil patient** (`/patient/profile`) : modification des coordonnées et du mot de passe, consultation du dossier médical et suppression du compte.

## Comptes de démonstration créés au premier démarrage

| Rôle | E-mail | Mot de passe | Remarque |
|---|---|---|---|
| Administrateur principal | `admin@medicare.tn` | `Admin@123` | Compte protégé (non modifiable / non supprimable) |
| Médecin | `medecin@medicare.tn` | `Medecin@123` | Profil médecin initial |
| Patient | Créer un compte via `/register` | Choisi à l'inscription | Accès limité à son propre espace |

**Important :** ces identifiants sont destinés uniquement au développement local. Changez-les avant tout déploiement en production.

## Configuration MySQL

Assurez-vous que MySQL 8 est démarré sur `localhost:3306`, puis créez la base et l'utilisateur définis dans `src/main/resources/application.properties` :

```sql
CREATE DATABASE IF NOT EXISTS dbprojetmvc;
CREATE USER IF NOT EXISTS 'medicare_user'@'localhost' IDENTIFIED BY 'Medicare@123';
GRANT ALL PRIVILEGES ON dbprojetmvc.* TO 'medicare_user'@'localhost';
FLUSH PRIVILEGES;
```

L'URL JDBC inclut `createDatabaseIfNotExist=true` et `allowPublicKeyRetrieval=true` pour la compatibilité avec MySQL 8 (`caching_sha2_password`). Hibernate crée et met à jour les tables automatiquement via `spring.jpa.hibernate.ddl-auto=update`.

## Démarrage

Depuis la racine du projet (avec **Java 21** et **MySQL** démarré) :

```bash
./mvnw clean package && java -jar target/medicare-0.0.1-SNAPSHOT.war
```

Ou directement avec Maven :

```bash
./mvnw spring-boot:run
```

Puis ouvrir `http://localhost:8080`.

## Parcours principaux
- `/` : page d'accueil
- `/login` : connexion
- `/register` : inscription patient
- `/dashboard` : redirection automatique selon le rôle
- `/admin/dashboard` : tableau de bord administrateur, analytique et gestion des comptes
- `/admin/users/new` : création d'un utilisateur (`ADMIN` secondaire, `MEDECIN`, `PATIENT`)
- `/medecin/dashboard` : tableau de bord médecin et courbe analytique
- `/medecin/patients` : recherche et liste des dossiers patients
- `/medecin/patients/{id}/dossier` : dossier médical complet d'un patient
- `/medecin/consultations` : gestion des consultations du médecin
- `/medecin/profile` : profil médecin
- `/patient/dashboard` : tableau de bord patient
- `/patient/{id}/rendezvous` : historique des rendez-vous par médecin
- `/patient/{id}/demande` : demande de consultation avec choix du médecin
- `/patient/profile` : profil et résumé médical du patient
