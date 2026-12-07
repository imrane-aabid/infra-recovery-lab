# Fiche de préparation à l'entretien (5 questions / réponses)

## 1. Pourquoi ne pas exposer le port de PostgreSQL sur l'hôte ?
Parce qu'une base de données interne n'a pas besoin d'être accessible depuis l'extérieur. Dans ce labo, le conteneur est placé sur un réseau Docker `internal: true` sans directive `ports:`. Cela réduit la surface d'exposition.

## 2. Comment savez-vous que votre sauvegarde est réellement exploitable ?
Un fichier `.sql` non vide ne suffit pas : il faut le restaurer dans une instance isolée et vérifier les données. Le script `restore-test.ps1` crée un conteneur jetable, importe le dump et contrôle le nombre de lignes ainsi qu'une donnée témoin (`CTRL-2026`).

## 3. Pourquoi tester la restauration sur une instance jetable plutôt que sur la base d'origine ?
Pour éviter d'aggraver un incident en écrasant des données encore récupérables dans le volume d'origine, et pour valider la procédure sans interruption supplémentaire.

## 4. Quelle est la différence entre le temps mesuré ici et un engagement de production (RTO) ?
Le temps mesuré par `restore-test.ps1` concerne une petite base de démonstration en local sur un seul poste. En production, le temps de reprise dépend du volume de données, du réseau, du stockage et des tests applicatifs.

## 5. Qu'est-ce qui manque dans ce labo avant une mise en production ?
Des sauvegardes chiffrées et externalisées hors de la machine hôte, une gestion centralisée des secrets (coffre-fort), une supervision avec alertes, et des comptes à privilèges séparés (sauvegarde vs administration).
