# Guide de restauration (instance isolée)

Ce guide explique comment vérifier qu'une sauvegarde est exploitable sans risquer d'écraser la base d'origine.

## Prérequis
- Docker Desktop démarré en mode conteneurs Linux.
- Une sauvegarde présente dans `backups/backup-YYYYMMDD-HHmmss.sql` (créée avec `.\scripts\backup.ps1`).

## Procédure automatique (recommandée)
Exécuter depuis la racine du dépôt :

```powershell
.\scripts\restore-test.ps1
```

Le script :
1. Démarre un conteneur PostgreSQL jetable (`infra-recovery-restore-test`) sans port exposé.
2. Attend que `pg_isready` réponde.
3. Restaure la sauvegarde la plus récente.
4. Vérifie le nombre de lignes dans `demo_assets` et la présence de la ligne de contrôle `CTRL-2026`.
5. Supprime le conteneur jetable et affiche le temps mesuré en labo.

## Emplacement et vérification d'une sauvegarde
- Emplacement : `backups/backup-YYYYMMDD-HHmmss.sql` (ignoré par Git).
- Vérification rapide :
  - Taille non nulle.
  - Présence de la table `demo_assets` et des instructions `INSERT` / `COPY`.
  - Test réel de restauration via `.\scripts\restore-test.ps1` (une sauvegarde non testée n'est pas fiable).
