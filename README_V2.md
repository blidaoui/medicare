# MediCare V2 — authentification et tableaux de bord par rôle

## Fonctionnalités
- Connexion sécurisée par e-mail et mot de passe (Spring Security + BCrypt).
- Trois rôles : `ADMIN`, `MEDECIN`, `PATIENT`.
- Redirection automatique vers le tableau de bord correspondant au rôle.
- Inscription publique réservée aux patients.
- Protection des routes par rôle et protection CSRF des formulaires POST.
- Le patient connecté ne peut consulter que son propre dossier et ses rendez-vous.
- Interface responsive basée sur Bootstrap 5 et une feuille de style MediCare.
- Base MySQL existante conservée : `dbprojetmvc`.

## Comptes de démonstration créés au premier démarrage

| Rôle | E-mail | Mot de passe |
|---|---|---|
| Administrateur | `admin@medicare.tn` | `Admin@123` |
| Médecin | `medecin@medicare.tn` | `Medecin@123` |
| Patient | Créer un compte via `/register` | Mot de passe choisi à l'inscription |

**Important :** ces mots de passe sont destinés uniquement au développement local. Changez-les avant tout déploiement et ne publiez jamais de mots de passe réels dans le dépôt.

## Configuration MySQL
Vérifier `src/main/resources/application.properties` et créer la base si nécessaire :

```sql
CREATE DATABASE IF NOT EXISTS dbprojetmvc;
```

Le compte MySQL défini dans `application.properties` doit avoir les droits sur cette base. Hibernate crée/met à jour la table `user_accounts` et les autres tables avec `spring.jpa.hibernate.ddl-auto=update`.

## Démarrage
Depuis le dossier du projet :

```bash
./mvnw clean package
java -jar target/medicare-0.0.1-SNAPSHOT.war
```

Puis ouvrir `http://localhost:8080`.

## Parcours
- `/` : page d'accueil
- `/login` : connexion
- `/register` : inscription patient
- `/dashboard` : redirection automatique selon le rôle
- `/admin/dashboard` : tableau de bord administrateur
- `/medecin/dashboard` : tableau de bord médecin
- `/patient/dashboard` : tableau de bord patient

## Remarque
Le projet doit être compilé et testé sur votre machine avec Java 21 et Maven. Les identifiants de démonstration sont créés automatiquement uniquement si les comptes correspondants n'existent pas encore.
