# Question 2 — Schéma relationnel R-OLAP

**Statut : proposition à valider ; scripts SQL non encore implémentés.**  
Issue : [#3](https://github.com/rachidout/BI-Data-Mining/issues/3).

Entrepôt proposé : AbsenceDW. Traduction du [schéma conceptuel](CONCEPTUAL_DW.md) en modèle en étoile : trois dimensions et une table de faits.

```mermaid
erDiagram
    Dim_Employe ||--o{ Fait_Absence : employe
    Dim_Temps ||--o{ Fait_Absence : jour
    Dim_Categorie ||--o{ Fait_Absence : categorie
    Dim_Employe {
        int SK_Employe PK
        int code_emp UK
        nvarchar nom
        nvarchar prenom
        nvarchar service
        nvarchar ville
        nvarchar region
        nvarchar pays
    }
    Dim_Temps {
        int SK_Temps PK
        date date_jour UK
        tinyint jour
        tinyint mois
        tinyint trimestre
        tinyint semestre
        smallint annee
        nvarchar nom_jour
        nvarchar nom_mois
        bit jour_ouvre
    }
    Dim_Categorie {
        int SK_Categorie PK
        int id_categorie UK
        nvarchar nom_cat
        nvarchar description
    }
    Fait_Absence {
        int SK_Employe PK,FK
        int SK_Temps PK,FK
        int SK_Categorie FK
        decimal NB_JOURS_ABSENCE
        decimal NB_JOURS_THEORIQUES
    }
```

## Dictionnaire des données SQL Server

| Table | Attribut(s) | Type proposé | Règle |
|---|---|---|---|
| Dim_Employe | SK_Employe | INT IDENTITY | PK |
| Dim_Employe | code_emp | INT | UNIQUE NOT NULL |
| Dim_Employe | nom, prenom, service, ville, region, pays | NVARCHAR(100) chacun | Attributs descriptifs |
| Dim_Temps | SK_Temps | INT | PK au format AAAAMMJJ |
| Dim_Temps | date_jour | DATE | UNIQUE NOT NULL |
| Dim_Temps | jour, mois, trimestre, semestre | TINYINT chacun | Composantes de la date |
| Dim_Temps | annee | SMALLINT | Année |
| Dim_Temps | nom_jour, nom_mois | NVARCHAR(20) chacun | Libellés |
| Dim_Temps | jour_ouvre | BIT | Indicateur ouvré selon calendrier retenu |
| Dim_Categorie | SK_Categorie | INT IDENTITY | PK ; membre technique 0 réservé |
| Dim_Categorie | id_categorie | INT | UNIQUE pour les catégories source ; NULL réservé au membre technique |
| Dim_Categorie | nom_cat | NVARCHAR(100) | Libellé |
| Dim_Categorie | description | NVARCHAR(255) | Description |
| Fait_Absence | SK_Employe | INT | PK composée, FK |
| Fait_Absence | SK_Temps | INT | PK composée, FK |
| Fait_Absence | SK_Categorie | INT | FK NOT NULL |
| Fait_Absence | NB_JOURS_ABSENCE | DECIMAL(4,2) | NOT NULL, 0 ou 1 en V1 |
| Fait_Absence | NB_JOURS_THEORIQUES | DECIMAL(4,2) | NOT NULL, 1 en V1 |

PK du fait : (SK_Employe, SK_Temps). SK_Categorie n'appartient pas à cette clé pour empêcher un double comptage du jour théorique.

Le membre technique SK_Categorie = 0 doit être inséré explicitement (IDENTITY_INSERT en SQL Server) ou créé par une procédure équivalente. Son id_categorie est NULL ; aucune catégorie métier ne doit partager cette valeur. Les lignes sans absence pointent sur ce membre, les lignes d'absence sur une catégorie métier.

Les contraintes de la première version doivent garantir 0 <= NB_JOURS_ABSENCE <= NB_JOURS_THEORIQUES = 1, avec valeurs entières 0/1 et cohérence du membre technique. Le contrôle que le jour est ouvré relève du chargement ETL ou d'un contrôle inter-tables.

## Mappings prévisionnels

| Job Talend proposé | Source | Destination |
|---|---|---|
| jDim_Employe | Employe JOIN Ville | Dim_Employe |
| jDim_Temps | Calendrier généré | Dim_Temps |
| jDim_Categorie | Categorie + membre technique | Dim_Categorie |
| jFait_Absence | Employés × jours ouvrés LEFT JOIN absences acceptées, puis lookups des dimensions | Fait_Absence |

Charger les trois dimensions avant le fait. Pour chaque demande, identifier les jours ouvrés dans l'intervalle inclusif date_debut/date_fin ; vérifier nb_jour, rejeter les chevauchements selon les règles validées. Charger aussi les journées sans correspondance d'absence. Le mapping détaillé sera documenté lors de l'issue #7.

## Calcul et validation du taux

Exemple SQL global (sans filtre de catégorie) :

```sql
SELECT 100.0 * SUM(NB_JOURS_ABSENCE)
       / NULLIF(SUM(NB_JOURS_THEORIQUES), 0) AS TauxAbsenteisme
FROM dbo.Fait_Absence;
```

Exemple DAX pour un taux sous filtre de catégorie (formater en pourcentage, sans multiplier par 100) :

```dax
TauxAbsenteisme =
DIVIDE(
    SUM(Fait_Absence[NB_JOURS_ABSENCE]),
    CALCULATE(
        SUM(Fait_Absence[NB_JOURS_THEORIQUES]),
        REMOVEFILTERS(Dim_Categorie)
    )
)
```

Ce calcul suppose un schéma Power BI avec filtrage des dimensions vers le fait ; les filtres de catégorie passent par Dim_Categorie, pas directement par la FK du fait.

## Tests à prévoir

- Unicité employé/date et intégrité référentielle.
- Une ligne par employé actif et jour ouvré, y compris sans absence.
- Aucun fait un jour non ouvré ; aucun jour théorique dupliqué.
- Comparer les totaux à la source et au calendrier.
- Vérifier l'exemple 2 jours d'absence sur 5 = 40 %, y compris sous filtre Maladie.
- Vérifier les employés à 0 % et les périodes à dénominateur nul.

Hypothèses et limites : voir [REQUIREMENTS.md](REQUIREMENTS.md). Le modèle initial conserve l'état courant des attributs Employé (pas de SCD2) ; l'historisation porte sur les faits datés. Toute évolution nécessitera une validation du grain et des clés.

Prochain livrable : scripts SQL dans database/dwh/ (issue #5).
