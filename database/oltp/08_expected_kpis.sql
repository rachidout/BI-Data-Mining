USE AbsenceDB;
GO

SET NOCOUNT ON;

-- Totaux de reference calcules depuis la source AbsenceDB.
-- A lancer apres 06_seed_absences.sql.
-- Ils servent a verifier l'entrepot AbsenceDW apres le chargement Talend.
-- Grain du fait : employe x jour ouvre.
-- Seules les demandes Acceptee sont comptabilisees.
-- Ce script ne modifie aucune donnee permanente.

DROP TABLE IF EXISTS #Cal;
DROP TABLE IF EXISTS #AbsJour;

-- 1. Jours ouvres (lundi-vendredi) de la periode 2023-2025
WITH Nums AS (
    SELECT TOP (1100)
        CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) - 1 AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
SELECT
    DATEADD(DAY, n, CAST('2023-01-01' AS DATE)) AS jour
INTO #Cal
FROM Nums
WHERE n <= DATEDIFF(DAY, '2023-01-01', '2025-12-31')
  AND DATEDIFF(
        DAY,
        '19000101',
        DATEADD(DAY, n, '2023-01-01')
      ) % 7 < 5;

-- 2. Une ligne par employe et par jour ouvre d'absence acceptee
WITH Nums AS (
    SELECT TOP (400)
        CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) - 1 AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
SELECT
    di.code_employe AS code_emp,
    DATEADD(DAY, n.n, d.date_debut) AS jour,
    d.id_categorie
INTO #AbsJour
FROM dbo.Demande_Absence AS d
JOIN dbo.Detail_Absence AS di
    ON di.num_demande = d.num_dem
JOIN Nums AS n
    ON n.n <= DATEDIFF(DAY, d.date_debut, d.date_fin)
WHERE d.status = N'Acceptee'
  AND DATEDIFF(
        DAY,
        '19000101',
        DATEADD(DAY, n.n, d.date_debut)
      ) % 7 < 5;

-- RESULTAT 1 : totaux globaux
SELECT
    e.nb AS nb_employes,
    c.nbj AS jours_ouvres_periode,
    e.nb * c.nbj AS jours_theoriques,
    a.nb AS jours_absence,
    (
        SELECT COALESCE(SUM(di.nb_jour), 0)
        FROM dbo.Detail_Absence AS di
        JOIN dbo.Demande_Absence AS d
            ON d.num_dem = di.num_demande
        WHERE d.status = N'Acceptee'
    ) AS jours_absence_selon_nb_jour,
    CAST(
        100.0 * a.nb / NULLIF(e.nb * c.nbj, 0)
        AS DECIMAL(6,3)
    ) AS taux_pct
FROM (SELECT COUNT(*) AS nb FROM dbo.Employe) AS e
CROSS JOIN (SELECT COUNT(*) AS nbj FROM #Cal) AS c
CROSS JOIN (SELECT COUNT(*) AS nb FROM #AbsJour) AS a;

-- RESULTAT 2 : indicateurs par annee
SELECT
    y.annee,
    e.nb AS nb_employes,
    y.nbj AS jours_ouvres,
    e.nb * y.nbj AS jours_theoriques,
    ISNULL(a.nb, 0) AS jours_absence,
    CAST(
        100.0 * ISNULL(a.nb, 0) / NULLIF(e.nb * y.nbj, 0)
        AS DECIMAL(6,3)
    ) AS taux_pct
FROM (
    SELECT
        YEAR(jour) AS annee,
        COUNT(*) AS nbj
    FROM #Cal
    GROUP BY YEAR(jour)
) AS y
CROSS JOIN (
    SELECT COUNT(*) AS nb
    FROM dbo.Employe
) AS e
LEFT JOIN (
    SELECT
        YEAR(jour) AS annee,
        COUNT(*) AS nb
    FROM #AbsJour
    GROUP BY YEAR(jour)
) AS a
    ON a.annee = y.annee
ORDER BY y.annee;

-- RESULTAT 3 : indicateurs par service
SELECT
    s.service,
    s.nb AS nb_employes,
    s.nb * c.nbj AS jours_theoriques,
    ISNULL(a.nb, 0) AS jours_absence,
    CAST(
        100.0 * ISNULL(a.nb, 0) / NULLIF(s.nb * c.nbj, 0)
        AS DECIMAL(6,3)
    ) AS taux_pct
FROM (
    SELECT
        service,
        COUNT(*) AS nb
    FROM dbo.Employe
    GROUP BY service
) AS s
CROSS JOIN (
    SELECT COUNT(*) AS nbj
    FROM #Cal
) AS c
LEFT JOIN (
    SELECT
        e.service,
        COUNT(*) AS nb
    FROM #AbsJour AS j
    JOIN dbo.Employe AS e
        ON e.code_emp = j.code_emp
    GROUP BY e.service
) AS a
    ON a.service = s.service
ORDER BY s.service;

-- RESULTAT 4 : jours d'absence acceptes par categorie
SELECT
    c.id_categorie,
    COUNT(j.jour) AS jours_absence
FROM dbo.Categorie AS c
LEFT JOIN #AbsJour AS j
    ON j.id_categorie = c.id_categorie
GROUP BY c.id_categorie
ORDER BY c.id_categorie;

-- Nettoyage des tables temporaires
DROP TABLE IF EXISTS #AbsJour;
DROP TABLE IF EXISTS #Cal;
GO
