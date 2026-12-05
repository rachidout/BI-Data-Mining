# Mappings ETL — AbsenceDW

## 1. Objectif

Le processus ETL permet d'extraire les données de la base transactionnelle AbsenceDB, de les transformer et de les charger dans l'entrepôt AbsenceDW afin de faciliter l'analyse de l'absentéisme des employés.

## 2. Environnement technique

- SQL Server
- Talend Open Studio for Data Integration 8.0.1
- Base source : AbsenceDB
- Base destination : AbsenceDW

## 3. Architecture ETL

```mermaid
flowchart TD
    A[AbsenceDB] --> B[jDim_Employe]
    A --> C[jDim_Categorie]
    D[Calendrier SQL] --> E[jDim_Temps]
    B --> F[Dim_Employe]
    C --> G[Dim_Categorie]
    E --> H[Dim_Temps]
    A --> I[jFait_Absence]
    F --> I
    G --> I
    H --> I
    I --> J[Fait_Absence]
```

## 4. Règles de gestion

- Période d'analyse : du 01/01/2023 au 31/12/2025.
- Les jours travaillés correspondent au lundi jusqu'au vendredi.
- Les samedis et dimanches sont exclus des jours travaillés.
- Les jours fériés ne sont pas exclus.
- Seules les demandes ayant le statut Acceptee sont comptabilisées.
- Chaque ligne de la table de faits représente un employé et une journée de travail théorique.
- Les employés sans absence sont également pris en compte.
- Une seule catégorie d'absence est autorisée par employé et par jour.

## 5. Mapping de la dimension Employé

Job : jDim_Employe

Sources : Employe et Ville.

Destination : Dim_Employe.

| Attribut cible | Source |
|---|---|
| SK_Employe | Généré par SQL Server |
| code_emp | Employe.code_emp |
| nom | Employe.nom |
| prenom | Employe.prenom |
| service | Employe.service |
| ville | Ville.nom |
| region | Ville.region |
| pays | Ville.pays |

La jointure entre les deux tables est effectuée à partir de id_ville.

## 6. Mapping de la dimension Temps

Job : jDim_Temps

Source : calendrier généré par une requête SQL.

Destination : Dim_Temps.

| Attribut cible | Transformation |
|---|---|
| SK_Temps | Date au format AAAAMMJJ |
| date_jour | Date générée |
| jour | Jour du mois |
| mois | Numéro du mois |
| trimestre | Trimestre de l'année |
| semestre | Semestre de l'année |
| annee | Année |
| nom_jour | Nom du jour |
| nom_mois | Nom du mois |
| jour_ouvre | 1 du lundi au vendredi, 0 sinon |

## 7. Mapping de la dimension Catégorie

Job : jDim_Categorie

Source : Categorie.

Destination : Dim_Categorie.

| Attribut cible | Source |
|---|---|
| SK_Categorie | Généré par SQL Server |
| id_categorie | Categorie.id_categorie |
| nom_cat | Categorie.nom_cat |
| description | Categorie.description |

La catégorie technique de clé 0, représentant les journées sans absence, est conservée dans le DW.

## 8. Mapping de la table de faits

Job : jFait_Absence

Le traitement génère toutes les combinaisons entre les employés et les jours ouvrés de la période. Les demandes d'absence acceptées sont ensuite associées aux journées correspondantes.

| Attribut cible | Transformation |
|---|---|
| SK_Employe | Clé substitut de Dim_Employe |
| SK_Temps | Clé de Dim_Temps |
| SK_Categorie | Clé de Dim_Categorie ou 0 sans absence |
| NB_JOURS_ABSENCE | 1 si absence acceptée, 0 sinon |
| NB_JOURS_THEORIQUES | 1 |

Les trois dimensions doivent être alimentées avant l'exécution de ce job.

## 9. Architecture des jobs Talend

Les jobs utilisent les composants suivants :

- tDBInput : extraction et transformations SQL.
- tMap : correspondance des attributs source et destination.
- tDBOutput : chargement des données dans le Data Warehouse.

## 10. Résultats de validation

Tests réalisés le 5 décembre 2026.

| Table | Nombre de lignes obtenu |
|---|---:|
| Dim_Employe | 500 |
| Dim_Temps | 1096 |
| Dim_Categorie | 7 |
| Fait_Absence | 391500 |

### Indicateurs décisionnels

| Année | Jours d'absence | Jours théoriques | Taux d'absentéisme |
|---|---:|---:|---:|
| 2023 | 4038 | 130000 | 3,106 % |
| 2024 | 4007 | 131000 | 3,059 % |
| 2025 | 3989 | 130500 | 3,057 % |
| Total | 12034 | 391500 | 3,074 % |

Les résultats globaux et annuels du Data Warehouse correspondent aux résultats de référence calculés depuis AbsenceDB.

La comparaison par service et par catégorie complète la validation.

## 11. Conclusion

Le processus ETL a permis d'alimenter les trois dimensions et la table de faits. Le Data Warehouse est prêt pour les analyses décisionnelles et la préparation des données destinées au clustering K-Means.