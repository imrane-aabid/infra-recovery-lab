# Compte rendu de panne (exercice de labo)

## Contexte
Simulation d'un arrêt brutal du service interne PostgreSQL (`infra-recovery-db`) dans le cadre d'un exercice de continuité de service en labo local.

## Détection
- Commande exécutée : `docker compose ps`
- Constat : le conteneur `infra-recovery-db` passe à l'état `Exited (0)` après `.\scripts\simulate-outage.ps1`.
- Le contrôle de disponibilité (`pg_isready`) ne répond plus.

## Diagnostic
- Périmètre touché : uniquement le conteneur `infra-recovery-db` du réseau privé `lab_private_net`.
- Données : le volume persistant `pg_data` n'a pas été supprimé, et une sauvegarde logique horodatée existe dans `backups/`.
- Aucun autre service ou réseau de la machine hôte n'est affecté.

## Rétablissement et vérification
1. Validation de la sauvegarde sur une instance jetable isolée via `.\scripts\restore-test.ps1` (sans toucher à la base d'origine).
2. Vérification du nombre de lignes (`5`) et de la donnée de contrôle (`CTRL-2026`).
3. Redémarrage du service principal : `docker compose start db`.
