# infra-recovery-lab

Labo local de continuité de service et de reprise après panne avec Docker Compose et PostgreSQL, orienté cybersécurité défensive (réseau isolé, aucun port exposé, validation de sauvegarde sur instance jetable).

## Le problème et ce que démontre le labo

Une sauvegarde non testée ne garantit pas la reprise d'activité. Ce labo démontre un cycle complet et reproductible sur poste Windows (Docker Desktop, conteneurs Linux) :

1. **Déploiement isolé et durci** : un service PostgreSQL interne sur un réseau Docker privé (`internal: true`), sans port exposé, avec `no-new-privileges:true` et `cap_drop: ALL` (seules les capabilities nécessaires à l'initialisation sont conservées).
2. **Sauvegarde horodatée et intègre** : export logique (`pg_dump`) stocké dans `backups/` avec empreinte **SHA-256** (`.sha256`), le tout ignoré par Git.
3. **Simulation de panne** : arrêt ciblé du seul conteneur `db`, sans toucher aux autres services.
4. **Restauration prouvée** : vérification de l'empreinte SHA-256, import dans un conteneur jetable distinct, contrôle du nombre de lignes et d'une donnée témoin (`CTRL-2026`), puis mesure du temps observé en labo.

## Schéma simple

```text
[Poste Windows / PowerShell]
        |
        |  (docker compose exec / pg_dump)
        v
+---------------------------------------+
| Réseau Docker privé (internal: true)  |
|  +---------------------------------+  |
|  | infra-recovery-db (PostgreSQL)  |  |---> Volume persistant: pg_data
|  +---------------------------------+  |
+---------------------------------------+
        |
        |  Sauvegarde -> backups/backup-YYYYMMDD-HHmmss.sql
        v
+---------------------------------------+
| Conteneur jetable (restore-test.ps1)  |---> Vérifie 5 lignes + CTRL-2026
+---------------------------------------+
```

## Commandes pour reproduire

### 1. Préparer l'environnement local (sans secret dans Git)
```powershell
.\scripts\init-env.ps1
```

### 2. Démarrer le service et vérifier sa disponibilité
```powershell
docker compose up -d
docker compose ps
docker compose exec -T db pg_isready -U lab_admin -d lab_continuity
```

### 3. Créer une sauvegarde horodatée
```powershell
.\scripts\backup.ps1
```

### 4. Simuler une panne et constater l'arrêt
```powershell
.\scripts\simulate-outage.ps1
```

### 5. Restaurer sur une instance jetable et vérifier les données
```powershell
.\scripts\restore-test.ps1
```

### 6. Relancer le service principal
```powershell
docker compose start db
```

## Preuves de test et état d'exécution

Les vérifications statiques suivantes ont été exécutées sur ce dépôt :
- Validation de la configuration Docker Compose (`docker compose config -q`).
- Vérification syntaxique PowerShell des 4 scripts dans `scripts/`.
- Vérification des liens internes du `README.md` et de l'exclusion de `.env` et `backups/*.sql` par `.gitignore`.

Les tests d'exécution Docker (`up`, `backup.ps1`, `simulate-outage.ps1`, `restore-test.ps1`) **n'ont pas pu être exécutés** lors de la création du dépôt car le démon Docker Desktop n'était pas démarré sur le poste (`npipe:////./pipe/dockerDesktopLinuxEngine` introuvable).

## Documentation complémentaire

- [Compte rendu de panne](docs/incident-report.md)
- [Guide de restauration](docs/restore-guide.md)
- [Fiche de préparation à l'entretien (5 Q/R)](docs/interview-prep.md)

## Limites du labo et passage en production

Ce labo est un exercice pédagogique sur poste unique. Avant un déploiement réel, il faudrait ajouter :
- Le chiffrement et l'externalisation des sauvegardes hors de la machine hôte (règle 3-2-1).
- Un coffre-fort de secrets (au lieu d'un fichier `.env` local).
- Une supervision avec alertes automatiques et des comptes à privilèges séparés.
- Le temps mesuré par `restore-test.ps1` est une mesure de labo sur 5 lignes fictives, pas un engagement de production (RTO).

## Retour d'expérience (stage) et transposition cloud

Lors de mon stage au support informatique d'une mairie, j'ai préparé et déployé des postes Windows 11 via PXE/WDS/MDT, participé avec mon encadrant au diagnostic d'un incident Active Directory et renseigné les informations de suivi du parc. Ce dépôt est un exercice distinct réalisé après le stage avec assistance IA, sans aucune donnée interne ni déploiement cloud en production.

Ce qui se transpose au cloud (IaaS/PaaS) : l'isolation réseau (sous-réseaux privés sans exposition publique), l'automatisation des sauvegardes et surtout le test régulier de restauration sur une instance isolée avant de considérer une sauvegarde comme fiable.
