# Analyse des besoins

## Contexte
Le projet porte sur l'analyse de l'absentéisme des employés et l'aide à la décision au sein d'une entreprise.

## Exigences
- E01 : Concevoir et implémenter la base de données AbsenceDB.
- E02 : Concevoir un modèle conceptuel d'entrepôt de données (Data Warehouse).
- E03 : Traduire le modèle en un schéma R-OLAP.
- E04 : Implémenter trois dimensions et une table de faits.
- E05 : Définir et implémenter les flux ETL à l'aide de Talend.
- E06 : Développer des tableaux de bord à l'aide de Power BI.
- E07 : Appliquer l'algorithme K-Means aux données historiques des employés.

## Base de données opérationnelle
La base de données source contient cinq entités :
- Employe
- Ville
- Categorie
- Demande_Absence
- Detail_Absence

## Indicateur clé de performance (KPI)
Taux d'absentéisme (%) = (Nombre total de jours d'absence / Nombre total de jours ouvrés théoriques) * 100

## KPI supplémentaires proposés
- Nombre total de jours d'absence
- Nombre de demandes d'absence
- Nombre d'employés absents
- Durée moyenne des absences

## Fouille de données (Data Mining)
Appliquer l'algorithme K-Means avec K = 3 pour identifier les groupes d'employés :
- Absentéisme faible
- Absentéisme modéré
- Absentéisme élevé

## Décisions à valider
- Définition des jours ouvrés théoriques.
- Traitement des week-ends et des jours fériés.
- Statuts des demandes d'absence à inclure.
- Granularité de la table de faits.
- Sélection des trois dimensions.

## Confidentialité des données
Seules des données synthétiques seront utilisées dans le dépôt public.

## Référence
Cahier des charges officiel du projet BI et Data Mining. Faculté des Sciences, Agadir.
