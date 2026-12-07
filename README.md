# Sauvegarde et restauration PostgreSQL après une panne

**Une sauvegarde est-elle vraiment utilisable ?** Ce labo permet de s’entraîner à arrêter une base PostgreSQL, à restaurer sa sauvegarde dans une instance séparée et à vérifier que les données reviennent. L’exercice fonctionne en local avec Docker Compose, PowerShell et cinq lignes fictives : aucune base de production n’est nécessaire.

> **État du projet :** la configuration Docker Compose et la syntaxe des quatre scripts PowerShell ont été vérifiées. Le scénario complet n’a pas encore été exécuté : Docker Desktop n’était pas démarré lors de la vérification.

## Le scénario en quatre étapes

1. **Sauvegarder** la base avec `pg_dump` et enregistrer une empreinte SHA-256.
2. **Simuler la panne** en arrêtant uniquement le conteneur PostgreSQL du labo.
3. **Restaurer** la sauvegarde dans une instance temporaire, sans modifier la base d’origine.
4. **Vérifier** l’intégrité du fichier, les cinq lignes attendues et la donnée témoin `CTRL-2026` ; relever le temps de restauration.

La base principale tourne sur un réseau Docker interne sans port publié. La sauvegarde et le fichier `.env` ne sont pas suivis dans Git.

## Reproduire le labo

**Prérequis :** un poste Windows, PowerShell et Docker Desktop démarré avec les conteneurs Linux. Utiliser uniquement des données fictives.

Depuis la racine du dépôt :

```powershell
.\scripts\init-env.ps1
docker compose up -d
docker compose ps
docker compose exec -T db pg_isready -U lab_admin -d lab_continuity
.\scripts\backup.ps1
.\scripts\simulate-outage.ps1
.\scripts\restore-test.ps1
docker compose start db
```

Attendre que PostgreSQL soit prêt avant de lancer la sauvegarde. Les cinq lignes et la donnée témoin sont les **résultats attendus**, pas un résultat déjà mesuré.

## Documentation

- [Guide de restauration](docs/restore-guide.md)
- [Scénario d’incident et contrôles attendus](docs/incident-report.md)
- [Questions pour expliquer le projet en entretien](docs/interview-prep.md)

## Ce qui changerait en production

Cet exercice ne valide aucun délai de reprise en production. Il faudrait notamment chiffrer et externaliser les sauvegardes, gérer les secrets séparément, superviser le service et répéter les tests de restauration.

Projet personnel de BTS CIEL réalisé avec assistance IA, distinct de mon stage et sans donnée interne à une organisation.

---

Local PostgreSQL backup and disaster recovery lab: simulate an outage, restore a SQL backup to a separate Docker instance, and verify sample data with PowerShell.
