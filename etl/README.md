# Processus ETL — AbsenceBI

## Prérequis

- Talend Open Studio 8.0.1.
- SQL Server.
- Base AbsenceDB créée et alimentée.
- Base AbsenceDW créée avec ses trois dimensions et sa table de faits.
- Utilisateur SQL disposant des permissions nécessaires.

## Importation

1. Créer un projet Talend nommé AbsenceBI.
2. Importer les éléments depuis l'archive AbsenceBI_ETL.zip.
3. Configurer les variables de contexte des quatre jobs.

## Configuration des contextes

| Variable | Valeur |
|---|---|
| dbHost | localhost |
| dbPort | 1433 |
| dbUser | talend_user |
| dbPassword | À renseigner localement |
| dateDebut | 2023-01-01 |
| dateFin | 2025-12-31 |
| joursFeries | Vide |
| statutAccepte | Acceptee |

## Ordre d'exécution

1. jDim_Temps
2. jDim_Employe
3. jDim_Categorie
4. jFait_Absence

## Résultats attendus

- 1096 dates.
- 500 employés.
- 7 catégories, dont une catégorie technique.
- 391500 lignes dans la table de faits.
- Taux d'absentéisme global : 3,074 %.

## Documentation

Consulter le fichier [ETL_MAPPING.md](../docs/ETL_MAPPING.md) pour les détails des mappings et des transformations.

Les mots de passe SQL ne sont pas inclus dans l'archive et doivent être configurés localement.