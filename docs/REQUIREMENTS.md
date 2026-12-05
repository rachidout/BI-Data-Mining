# Analyse des besoins — AbsenceDB

**Statut : proposition à valider par les deux membres.**  
Issue : [#1](https://github.com/rachidout/BI-Data-Mining/issues/1).

## Contexte et périmètre

Analyser l'absentéisme des employés d'une entreprise pour soutenir la prise de décision. Le projet suit le sujet BI & DataMining du module Informatique décisionnelle (Faculté des sciences, Centre d'Excellence IT).

## Exigences du sujet

| ID | Exigence |
|---|---|
| E01 | Concevoir et implémenter la base opérationnelle AbsenceDB, selon la figure 1. |
| E02 | Proposer un schéma conceptuel de l'entrepôt. |
| E03 | Traduire le modèle en schéma R-OLAP. |
| E04 | Créer trois dimensions et une table de faits. |
| E05 | Définir les mappings ETL avec Talend. |
| E06 | Réaliser des tableaux de bord avec Power BI (Excel est une alternative autorisée). |
| E07 | Exploiter les données historisées avec K-Means pour regrouper les employés selon leur taux d'absence : faible, modéré, élevé. |

SSAS et MDX constituent une extension facultative, non un prérequis du sujet.

## Indicateurs

Le taux d'absentéisme (%) est imposé par le sujet :

$$
TA = 100 \times \frac{\text{Nombre total de jours d'absence}}{\text{Nombre total de jours de travail théoriques}}
$$

Les deux sommes doivent porter sur les mêmes employés et la même période. Si le dénominateur vaut zéro, le taux n'est pas défini (NULL/BLANK). Ne pas additionner ou moyenner les taux individuels pour obtenir le taux global.

Indicateurs complémentaires proposés : total des jours d'absence, nombre d'employés ayant une absence, nombre de demandes (à compter distinctement depuis la source ou un modèle adapté), durée moyenne par demande. Ces deux derniers ne sont pas directement disponibles dans le fait journalier proposé.

## Règles métier proposées (non imposées par le sujet)

- Calendrier commun : du lundi au vendredi, sans exclusion des jours fériés. Les samedis et dimanches sont exclus des jours de travail théoriques.
- Pour les données fictives, chaque employé est actif sur toute la période d'observation (la source ne donne pas de dates d'embauche ni de départ). Les horaires individuels et changements d'affectation sont hors périmètre initial.
- Seules les demandes acceptées, selon un statut convenu, alimentent les absences.
- Absences en journées entières pour la première version ; au plus une catégorie d'absence par employé et par jour. Les chevauchements et incohérences sont à rejeter ou résoudre avant chargement.
- Inclure les employés sans absence ; générer leurs jours théoriques.
- Le champ nb_jour doit être cohérent avec les jours ouvrés couverts par la demande. Définir précisément le traitement des bornes inclusives.
- Ne pas utiliser un taux stocké dans la source comme mesure additive ; le taux décisionnel est recalculé.

## Data Mining

Une ligne par employé sur une période commune, avec son taux calculé et un identifiant fictif exclu des variables de clustering. K-Means avec K = 3 est proposé pour obtenir les trois groupes demandés. Classer les groupes par ordre de leur centroïde ; aucun seuil numérique n'est imposé. Les résultats restent exploratoires.

## Validation attendue

- [ ] Valider les règles métier et le calendrier avec les deux membres.
- [ ] Valider le modèle opérationnel et le modèle dimensionnel.
- [ ] Contrôler la cohérence des taux entre SQL, Power BI et le dataset Weka.
- [ ] Utiliser uniquement des données synthétiques ; aucun secret ni donnée RH réelle.

Voir [modèle OLTP](OLTP_MODEL.md), [schéma conceptuel](CONCEPTUAL_DW.md) et [schéma R-OLAP](ROLAP_MODEL.md).
