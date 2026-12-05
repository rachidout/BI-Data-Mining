USE AbsenceDB;
GO

-- Controles de qualite des donnees synthetiques (a lancer apres 06).
-- Resultat 1 : une ligne par controle, colonne Resultat = PASS ou FAIL.
-- Resultat 2 : repartition des employes par taux d'absenteisme (information).
-- Ce script ne modifie aucune donnee.

DROP TABLE IF EXISTS #Taux;

-- Taux d'absenteisme par employe : jours acceptes / jours ouvres de la periode x 100
WITH Nums AS (
    SELECT TOP (1100) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) - 1 AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
),
Cal AS (
    SELECT COUNT(*) AS nbj
    FROM Nums
    WHERE n <= DATEDIFF(DAY, '2023-01-01', '2025-12-31')
      AND DATEDIFF(DAY, '19000101', DATEADD(DAY, n, '2023-01-01')) % 7 < 5
)
SELECT
    e.code_emp,
    c.nbj,
    SUM(CASE WHEN d.status = N'Acceptee' THEN di.nb_jour ELSE 0 END) AS jours_acceptes,
    100.0 * SUM(CASE WHEN d.status = N'Acceptee' THEN di.nb_jour ELSE 0 END) / c.nbj AS taux
INTO #Taux
FROM dbo.Employe AS e
CROSS JOIN Cal AS c
LEFT JOIN dbo.Detail_Absence AS di ON di.code_employe = e.code_emp
LEFT JOIN dbo.Demande_Absence AS d ON d.num_dem = di.num_demande
GROUP BY e.code_emp, c.nbj;

-- Resultat 1 : controles
WITH Nums AS (
    SELECT TOP (400) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) - 1 AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
),
Dem AS (
    SELECT d.num_dem, di.code_employe, di.nb_jour, d.date_debut, d.date_fin, d.status
    FROM dbo.Demande_Absence AS d
    JOIN dbo.Detail_Absence AS di ON di.num_demande = d.num_dem
),
Calc AS (
    SELECT dm.num_dem, dm.nb_jour,
           SUM(CASE WHEN DATEDIFF(DAY, '19000101', DATEADD(DAY, n.n, dm.date_debut)) % 7 < 5
                    THEN 1 ELSE 0 END) AS nb_calcule
    FROM Dem AS dm
    JOIN Nums AS n ON n.n <= DATEDIFF(DAY, dm.date_debut, dm.date_fin)
    GROUP BY dm.num_dem, dm.nb_jour
)
SELECT Ordre, Controle, Valeur, Min_attendu, Max_attendu,
       CASE WHEN Valeur BETWEEN Min_attendu AND Max_attendu THEN 'PASS' ELSE 'FAIL' END AS Resultat
FROM (
    SELECT 1 AS Ordre, N'Chevauchements entre demandes acceptees' AS Controle,
           (SELECT COUNT(*) FROM Dem AS a JOIN Dem AS b
                ON a.code_employe = b.code_employe AND a.num_dem < b.num_dem
               AND a.date_debut <= b.date_fin AND b.date_debut <= a.date_fin
            WHERE a.status = N'Acceptee' AND b.status = N'Acceptee') AS Valeur,
           0 AS Min_attendu, 0 AS Max_attendu
    UNION ALL
    SELECT 2, N'nb_jour different du nombre de jours ouvres',
           (SELECT COUNT(*) FROM Calc WHERE nb_jour <> nb_calcule), 0, 0
    UNION ALL
    SELECT 3, N'Date de debut ou de fin un week-end',
           (SELECT COUNT(*) FROM Dem
            WHERE DATEDIFF(DAY, '19000101', date_debut) % 7 >= 5
               OR DATEDIFF(DAY, '19000101', date_fin) % 7 >= 5), 0, 0
    UNION ALL
    SELECT 4, N'Dates hors de la periode 2023-2025',
           (SELECT COUNT(*) FROM Dem
            WHERE date_debut < '2023-01-01' OR date_fin > '2025-12-31'), 0, 0
    UNION ALL
    SELECT 5, N'Demandes sans exactement un detail',
           (SELECT COUNT(*) FROM dbo.Demande_Absence AS d
            WHERE (SELECT COUNT(*) FROM dbo.Detail_Absence AS x
                   WHERE x.num_demande = d.num_dem) <> 1), 0, 0
    UNION ALL
    SELECT 6, N'taux_absenteisme manquant',
           (SELECT COUNT(*) FROM dbo.Detail_Absence WHERE taux_absenteisme IS NULL), 0, 0
    UNION ALL
    SELECT 7, N'Employes avec un taux superieur a 100 %',
           (SELECT COUNT(*) FROM #Taux WHERE taux > 100), 0, 0
    UNION ALL
    SELECT 8, N'Employes sans aucune absence acceptee (au moins 1)',
           (SELECT COUNT(*) FROM #Taux WHERE jours_acceptes = 0), 1, 1000
    UNION ALL
    SELECT 9, N'Demandes a cheval sur deux mois (au moins 1)',
           (SELECT COUNT(*) FROM Dem WHERE DATEDIFF(MONTH, date_debut, date_fin) > 0), 1, 100000
    UNION ALL
    SELECT 10, N'Demandes a cheval sur deux annees (au moins 1)',
           (SELECT COUNT(*) FROM Dem WHERE YEAR(date_debut) <> YEAR(date_fin)), 1, 100000
    UNION ALL
    SELECT 11, N'Statuts differents utilises (3 attendus)',
           (SELECT COUNT(DISTINCT status) FROM dbo.Demande_Absence), 3, 3
    UNION ALL
    SELECT 12, N'Categories utilisees (6 attendues)',
           (SELECT COUNT(DISTINCT id_categorie) FROM dbo.Demande_Absence), 6, 6
) AS t
ORDER BY Ordre;

-- Resultat 2 : nombre d'employes par tranche de taux (information)
SELECT CAST(FLOOR(taux) AS INT) AS taux_a_partir_de,
       COUNT(*) AS nb_employes
FROM #Taux
GROUP BY CAST(FLOOR(taux) AS INT)
ORDER BY taux_a_partir_de;

DROP TABLE #Taux;
GO
