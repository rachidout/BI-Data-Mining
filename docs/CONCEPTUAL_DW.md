# Question 1 — Schéma conceptuel de l'entrepôt

**Statut : proposition à valider par les deux membres.**  
Issue : [#3](https://github.com/rachidout/BI-Data-Mining/issues/3).

## Objectif et grain

Construire un entrepôt pour analyser les absences par employé, période et catégorie, conformément à la contrainte de trois dimensions et d'une table de faits.

**Grain proposé : une ligne par employé et par journée de travail théorique**, avec une seule catégorie par jour. Chaque journée ouvrée d'un employé actif existe dans le fait, même sans absence. Ce choix permet de compter les jours théoriques une seule fois.

## Schéma conceptuel multidimensionnel

```mermaid
flowchart TD
    E["Dimension Employé<br/>Employé, service, ville, région, pays"] --- F["Fait Absence<br/>Jours d'absence<br/>Jours de travail théoriques"]
    T["Dimension Temps<br/>Jour, mois, trimestre, semestre, année"] --- F
    C["Dimension Catégorie<br/>Motif d'absence ou aucune absence"] --- F
    F -. "Indicateur calculé" .-> K["Taux d'absentéisme"]
```

## Dimensions et hiérarchies

| Dimension | Attributs conceptuels | Hiérarchies proposées |
|---|---|---|
| Employé | Code, nom, prénom, service, ville, région, pays | Pays > Région > Ville > Employé ; Service > Employé |
| Temps | Date, jour, mois, trimestre, semestre, année, jour ouvré | Année > Semestre > Trimestre > Mois > Jour |
| Catégorie | Identifiant, nom, description | Catégorie (niveau unique) |

Les informations Ville sont intégrées dans la dimension Employé afin de conserver exactement trois dimensions. Un membre technique « Aucune absence » représente les journées sans absence.

## Mesures

| Mesure | Nature | Définition au grain journalier |
|---|---|---|
| NB_JOURS_ABSENCE | Additive | 1 si journée d'absence admissible, 0 sinon |
| NB_JOURS_THEORIQUES | Additive sur employés et temps | 1 pour chaque journée de travail théorique |
| TAUX_ABSENTEISME | Non additive, calculée | 100 × SUM(absences) / SUM(jours théoriques) |

Le taux n'est pas une colonne du fait. En analyse par motif, le numérateur est filtré par catégorie, mais le dénominateur doit rester celui de la population et période sélectionnées, toutes catégories confondues. Un filtre sur les seuls jours de maladie ne doit pas produire automatiquement 100 %.

## Exemple fictif

| Employé | Jour ouvré | Catégorie | Absence | Théorique |
|---|---|---|---:|---:|
| E01 | Lundi | Aucune absence | 0 | 1 |
| E01 | Mardi | Maladie | 1 | 1 |
| E01 | Mercredi | Maladie | 1 | 1 |
| E01 | Jeudi | Aucune absence | 0 | 1 |
| E01 | Vendredi | Aucune absence | 0 | 1 |
| Total | | | 2 | 5 |

Taux global de l'employé : 2 / 5 × 100 = 40 %. Taux pour maladie : 40 %, et non 100 %. 

## Sources et limites

- Employé : Employe + Ville.
- Temps : calendrier généré pour la période d'analyse.
- Catégorie : Categorie + membre technique.
- Fait : employés actifs × jours ouvrés, enrichis des demandes et détails d'absence admissibles.

Le calendrier commun, l'activité sur toute la période, les journées entières et l'absence de chevauchement sont des hypothèses du projet à valider. Si plusieurs catégories ou des horaires individuels doivent être pris en charge, le grain et les règles d'allocation devront être revus. Le nombre de demandes ne peut pas être déduit en comptant les lignes du fait journalier.

Suite : [Question 2 — Schéma R-OLAP](ROLAP_MODEL.md).
