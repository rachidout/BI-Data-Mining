# Modèle opérationnel — AbsenceDB

**Statut : schéma implémenté dans `database/oltp/` ; règles métier proposées à confirmer.**
Issue : [#2](https://github.com/rachidout/BI-Data-Mining/issues/2).

## Modèle relationnel proposé

Les cinq entités reprennent la figure 1 du sujet. Les types, tailles, clés et cardinalités ci-dessous sont une adaptation SQL Server proposée, pas une transcription de contraintes toutes explicitement imposées.

```mermaid
erDiagram
    VILLE ||--o{ EMPLOYE : localise
    CATEGORIE ||--o{ DEMANDE_ABSENCE : categorise
    EMPLOYE ||--o{ DETAIL_ABSENCE : concerne
    DEMANDE_ABSENCE ||--o{ DETAIL_ABSENCE : contient
    VILLE {
        varchar id_ville PK
        nvarchar nom
        nvarchar region
        nvarchar pays
    }
    EMPLOYE {
        int code_emp PK
        nvarchar nom
        nvarchar prenom
        nvarchar service
        varchar id_ville FK
    }
    CATEGORIE {
        int id_categorie PK
        nvarchar nom_cat
        nvarchar description
    }
    DEMANDE_ABSENCE {
        int num_dem PK
        date date_demande
        date date_debut
        date date_fin
        nvarchar status
        int id_categorie FK
    }
    DETAIL_ABSENCE {
        int num_demande PK,FK
        int code_employe PK,FK
        decimal nb_jour
        decimal taux_absenteisme
    }
```

## Dictionnaire des données

| Table | Attribut | Type SQL Server proposé | Clé |
|---|---|---|---|
| Ville | id_ville | VARCHAR(20) | PK |
| Ville | nom, region, pays | NVARCHAR(100) chacun | |
| Employe | code_emp | INT | PK |
| Employe | nom, prenom, service | NVARCHAR(100) chacun | |
| Employe | id_ville | VARCHAR(20) | FK vers Ville |
| Categorie | id_categorie | INT | PK |
| Categorie | nom_cat | NVARCHAR(100) | |
| Categorie | description | NVARCHAR(255) | |
| Demande_Absence | num_dem | INT | PK |
| Demande_Absence | date_demande, date_debut, date_fin | DATE chacun | |
| Demande_Absence | status | NVARCHAR(30) | |
| Demande_Absence | id_categorie | INT | FK vers Categorie |
| Detail_Absence | num_demande | INT | PK composée, FK vers Demande_Absence(num_dem) |
| Detail_Absence | code_employe | INT | PK composée, FK vers Employe(code_emp) |
| Detail_Absence | nb_jour | DECIMAL(8,2) | |
| Detail_Absence | taux_absenteisme | DECIMAL(5,2), nullable | |

Clé primaire de Detail_Absence : (num_demande, code_employe). Une demande peut concerner plusieurs employés dans le modèle proposé.

## Adaptations et ambiguïtés de la figure

- Les types Oracle VARCHAR2 et NUMBER sont adaptés à SQL Server.
- Les identifiants des détails sont harmonisés avec les types des clés référencées ; la figure semble mélanger VARCHAR2 et NUMBER.
- Les FK id_ville et id_categorie matérialisent les relations de la figure.
- La figure indique `FLOAT` pour `taux_absenteisme` ; l'implémentation SQL le représente en `DECIMAL(5,2) NULL`. Cette valeur reste informative et ne constitue pas la source de vérité analytique : le taux décisionnel est recalculé à partir des jours d'absence et des jours théoriques.
- La clé composée et les cardinalités 1:N sont déduites des relations ; elles restent à valider.

## Contraintes implémentées et règles proposées

Les scripts implémentent les PK et FK, les colonnes obligatoires, `date_fin >= date_debut`, `nb_jour >= 0` et, si renseigné, `taux_absenteisme` entre 0 et 100. Le domaine de statuts codé est `Acceptee`, `Refusee` et `En attente` ; ces valeurs doivent encore être confirmées avec l'équipe.

L'absence de chevauchement entre demandes acceptées d'un même employé reste une règle proposée et n'est pas contrôlée par les contraintes SQL actuelles. Elle devra être validée avant de définir le contrôle correspondant dans les données synthétiques ou l'ETL.

La source ne fournit pas explicitement les jours de travail théoriques. Le calendrier de l'entrepôt sera généré selon les hypothèses du [document de besoins](REQUIREMENTS.md). Aucun nouveau champ opérationnel n'est imposé à ce stade.

L'ordre d'exécution des scripts est décrit dans [`database/oltp/README.md`](../database/oltp/README.md).
