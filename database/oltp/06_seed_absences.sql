USE AbsenceDB;
GO

-- Genere les demandes d'absence et leurs details, de facon deterministe.
-- Periode : 2023-01-01 a 2025-12-31 (jours ouvres lundi-vendredi, sans jours feries).
-- Pas de NEWID() ni de RAND() : hachage SHA-256, memes donnees sur toutes les machines.
--
-- Principe : le calendrier des jours ouvres est numerote 1..N. Pour chaque
-- employe, la periode est decoupee en K tranches disjointes (K depend du profil :
-- faible 0-6, modere 8-12, eleve 16-24) et chaque tranche recoit au plus UNE demande,
-- placee a l'interieur de la tranche. Consequences :
--   * deux demandes d'un meme employe ne se chevauchent jamais ;
--   * nb_jour = nombre exact de jours ouvres entre date_debut et date_fin ;
--   * date_debut et date_fin sont toujours des jours ouvres.
-- Le profil n'est pas stocke : il est derive du code employe.
-- A executer une seule fois, apres 05_seed_employees.sql.

DROP TABLE IF EXISTS #Demandes;
DROP TABLE IF EXISTS #CatSaison;
DROP TABLE IF EXISTS #JO;

DECLARE @nbj INT;

-- 1. Jours ouvres de la periode, numerotes
CREATE TABLE #JO (idx INT PRIMARY KEY, d DATE NOT NULL UNIQUE);

WITH Jours AS (
    SELECT CAST('2023-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM Jours WHERE d < '2025-12-31'
)
INSERT INTO #JO (idx, d)
SELECT ROW_NUMBER() OVER (ORDER BY d), d
FROM Jours
WHERE DATEDIFF(DAY, '19000101', d) % 7 < 5
OPTION (MAXRECURSION 2000);

SET @nbj = (SELECT COUNT(*) FROM #JO);

-- 2. Repartition des categories selon la saison (en %, total 100)
--    saison 1 = decembre-fevrier, 2 = juin-septembre, 3 = autres mois
CREATE TABLE #CatSaison (
    saison INT, borne_inf INT, borne_sup INT, id_categorie INT
);

INSERT INTO #CatSaison (saison, borne_inf, borne_sup, id_categorie) VALUES
    (1,  0,  52, 1), (1,  52,  60, 2), (1,  60,  65, 3),
    (1, 65,  75, 4), (1,  75,  85, 5), (1,  85, 100, 6),
    (2,  0,  28, 1), (2,  28,  38, 2), (2,  38,  44, 3),
    (2, 44,  76, 4), (2,  76,  82, 5), (2,  82, 100, 6),
    (3,  0,  40, 1), (3,  40,  50, 2), (3,  50,  55, 3),
    (3, 55,  70, 4), (3,  70,  85, 5), (3,  85, 100, 6);

-- 3. Generation des demandes
WITH Nums AS (
    SELECT TOP (28) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS INT) AS n
    FROM sys.all_objects
),
EmpK AS (
    SELECT
        e.code_emp,
        CAST(CASE WHEN p.r < 45 THEN 1 WHEN p.r < 80 THEN 2 ELSE 3 END AS INT) AS profil,
        CAST(CASE WHEN p.r < 45 THEN q.r % 7
                  WHEN p.r < 80 THEN 8 + q.r % 5
                  ELSE 16 + q.r % 9 END AS INT) AS k
    FROM dbo.Employe AS e
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(e.code_emp, '|profil')), 1, 4) AS INT) AS BIGINT)) % 100 AS r) AS p
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(e.code_emp, '|k')), 1, 4) AS INT) AS BIGINT)) AS r) AS q
),
Slots AS (
    SELECT
        ek.code_emp, ek.profil, ek.k, s.n AS slot,
        ((s.n - 1) * @nbj) / NULLIF(ek.k, 0) + 1 AS slot_debut,
        (s.n * @nbj) / NULLIF(ek.k, 0) AS slot_fin
    FROM EmpK AS ek
    JOIN Nums AS s ON s.n <= ek.k
),
Durees AS (
    SELECT
        sl.code_emp, sl.profil, sl.slot, sl.slot_debut, sl.slot_fin,
        CAST(CASE WHEN sl.profil = 3 AND a.r % 100 < 10 THEN 6 + b.r % 3
                  ELSE 1 + c.r % 5 END AS INT) AS duree
    FROM Slots AS sl
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(sl.code_emp, '|', sl.slot, '|long')), 1, 4) AS INT) AS BIGINT)) AS r) AS a
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(sl.code_emp, '|', sl.slot, '|dl')), 1, 4) AS INT) AS BIGINT)) AS r) AS b
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(sl.code_emp, '|', sl.slot, '|d')), 1, 4) AS INT) AS BIGINT)) AS r) AS c
),
Positions AS (
    SELECT
        du.code_emp, du.slot, du.duree,
        CAST(du.slot_debut + o.r % (du.slot_fin - du.slot_debut + 2 - du.duree) AS INT) AS idx_debut
    FROM Durees AS du
    CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(du.code_emp, '|', du.slot, '|off')), 1, 4) AS INT) AS BIGINT)) AS r) AS o
)
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY p.code_emp, p.slot) AS INT) AS num_dem,
    p.code_emp,
    p.duree,
    jd.d AS date_debut,
    jf.d AS date_fin,
    DATEADD(DAY, -CAST(dl.r % 6 AS INT), jd.d) AS date_demande,
    CASE WHEN st.r % 100 < 88 THEN N'Acceptee'
         WHEN st.r % 100 < 98 OR p.idx_debut <= @nbj - 60 THEN N'Refusee'
         ELSE N'En attente' END AS status,
    cs.id_categorie
INTO #Demandes
FROM Positions AS p
JOIN #JO AS jd ON jd.idx = p.idx_debut
JOIN #JO AS jf ON jf.idx = p.idx_debut + p.duree - 1
CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(p.code_emp, '|', p.slot, '|dem')), 1, 4) AS INT) AS BIGINT)) AS r) AS dl
CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(p.code_emp, '|', p.slot, '|stat')), 1, 4) AS INT) AS BIGINT)) AS r) AS st
CROSS APPLY (SELECT ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(p.code_emp, '|', p.slot, '|cat')), 1, 4) AS INT) AS BIGINT)) % 100 AS r) AS ct
JOIN #CatSaison AS cs
    ON cs.saison = CASE WHEN MONTH(jd.d) IN (12, 1, 2) THEN 1
                        WHEN MONTH(jd.d) BETWEEN 6 AND 9 THEN 2
                        ELSE 3 END
   AND ct.r >= cs.borne_inf AND ct.r < cs.borne_sup;

-- 4. Insertion dans les tables (tout ou rien)
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO dbo.Demande_Absence
    (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
SELECT num_dem, date_demande, date_debut, date_fin, status, id_categorie
FROM #Demandes;

-- taux_absenteisme (informatif) = nb_jour / jours ouvres de l'annee de debut x 100
INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
SELECT dm.num_dem, dm.code_emp, dm.duree,
       CAST(100.0 * dm.duree / a.nb_jours AS DECIMAL(5,2))
FROM #Demandes AS dm
JOIN (SELECT YEAR(d) AS annee, COUNT(*) AS nb_jours
      FROM #JO GROUP BY YEAR(d)) AS a
    ON a.annee = YEAR(dm.date_debut);

COMMIT TRANSACTION;
SET XACT_ABORT OFF;

DROP TABLE #Demandes;
DROP TABLE #CatSaison;
DROP TABLE #JO;
GO
