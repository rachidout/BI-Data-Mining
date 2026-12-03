USE AbsenceDW;
GO

BEGIN TRANSACTION;

-- Employé fictif
INSERT INTO dbo.Dim_Employe
(code_emp, nom, prenom, service, ville, region, pays)
VALUES
(99999, N'Test', N'Employe', N'Informatique',
 N'Agadir', N'Souss-Massa', N'Maroc');

-- Récupération de sa clé substitut
DECLARE @SK_Employe INT = SCOPE_IDENTITY();

-- Catégorie fictive
INSERT INTO dbo.Dim_Categorie
(id_categorie, nom_cat, description)
VALUES
(99999, N'Maladie - Test', N'Categorie de test');

DECLARE @SK_Categorie INT = SCOPE_IDENTITY();

-- Cinq jours ouvrés
INSERT INTO dbo.Dim_Temps
(SK_Temps, date_jour, jour, mois, trimestre,
 semestre, annee, nom_jour, nom_mois, jour_ouvre)
VALUES
(20261102, '2026-11-02', 2, 11, 4, 2, 2026, N'Lundi', N'Novembre', 1),
(20261103, '2026-11-03', 3, 11, 4, 2, 2026, N'Mardi', N'Novembre', 1),
(20261104, '2026-11-04', 4, 11, 4, 2, 2026, N'Mercredi', N'Novembre', 1),
(20261105, '2026-11-05', 5, 11, 4, 2, 2026, N'Jeudi', N'Novembre', 1),
(20261106, '2026-11-06', 6, 11, 4, 2, 2026, N'Vendredi', N'Novembre', 1);

-- Insertion dans la table de faits
INSERT INTO dbo.Fait_Absence
(SK_Employe, SK_Temps, SK_Categorie,
 NB_JOURS_ABSENCE, NB_JOURS_THEORIQUES)
VALUES
(@SK_Employe, 20261102, 0, 0, 1),
(@SK_Employe, 20261103, @SK_Categorie, 1, 1),
(@SK_Employe, 20261104, @SK_Categorie, 1, 1),
(@SK_Employe, 20261105, 0, 0, 1),
(@SK_Employe, 20261106, 0, 0, 1);

-- Vérification
SELECT * FROM dbo.Fait_Absence
WHERE SK_Employe = @SK_Employe;

-- Calcul du taux d'absentéisme
SELECT
    SUM(NB_JOURS_ABSENCE) AS Total_Absence,
    SUM(NB_JOURS_THEORIQUES) AS Total_Theorique,
    100.0 * SUM(NB_JOURS_ABSENCE)
    / NULLIF(SUM(NB_JOURS_THEORIQUES), 0)
    AS Taux_Absenteisme
FROM dbo.Fait_Absence
WHERE SK_Employe = @SK_Employe;

-- Annulation des insertions de test
ROLLBACK TRANSACTION;