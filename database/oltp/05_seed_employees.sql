USE AbsenceDB;
GO

-- Genere 500 employes (codes 1001 a 1500) de facon deterministe.
-- Pas de NEWID() ni de RAND() : un hachage SHA-256 de l'indice donne
-- exactement les memes employes sur toutes les machines.
-- Le profil d'absence (faible / modere / eleve) n'est PAS stocke ici :
-- il est derive des codes employes dans 06_seed_absences.sql.
-- A executer une seule fois, apres 04_seed_reference_data.sql.

DECLARE @Prenoms TABLE (id INT PRIMARY KEY, valeur NVARCHAR(100));
DECLARE @Noms    TABLE (id INT PRIMARY KEY, valeur NVARCHAR(100));
DECLARE @Services TABLE (borne_inf INT, borne_sup INT, valeur NVARCHAR(100));
DECLARE @Villes   TABLE (borne_inf INT, borne_sup INT, id_ville VARCHAR(20));

INSERT INTO @Prenoms (id, valeur) VALUES
    (1, N'Mohamed'),
    (2, N'Fatima'),
    (3, N'Youssef'),
    (4, N'Khadija'),
    (5, N'Ahmed'),
    (6, N'Aicha'),
    (7, N'Omar'),
    (8, N'Salma'),
    (9, N'Hamza'),
    (10, N'Meryem'),
    (11, N'Ayoub'),
    (12, N'Sara'),
    (13, N'Karim'),
    (14, N'Imane'),
    (15, N'Said'),
    (16, N'Nadia'),
    (17, N'Rachid'),
    (18, N'Houda'),
    (19, N'Hassan'),
    (20, N'Zineb'),
    (21, N'Amine'),
    (22, N'Hajar'),
    (23, N'Mehdi'),
    (24, N'Soukaina'),
    (25, N'Anas'),
    (26, N'Loubna'),
    (27, N'Yassine'),
    (28, N'Asmae'),
    (29, N'Bilal'),
    (30, N'Ghita'),
    (31, N'Reda'),
    (32, N'Kenza'),
    (33, N'Ismail'),
    (34, N'Samira'),
    (35, N'Adil'),
    (36, N'Naima'),
    (37, N'Tarik'),
    (38, N'Latifa'),
    (39, N'Jamal'),
    (40, N'Widad');

INSERT INTO @Noms (id, valeur) VALUES
    (1, N'Alaoui'),
    (2, N'Bennani'),
    (3, N'El Idrissi'),
    (4, N'Tazi'),
    (5, N'Berrada'),
    (6, N'Fassi'),
    (7, N'Benjelloun'),
    (8, N'Lahlou'),
    (9, N'Chraibi'),
    (10, N'Amrani'),
    (11, N'Idrissi'),
    (12, N'Bouazza'),
    (13, N'Mansouri'),
    (14, N'Saidi'),
    (15, N'Naciri'),
    (16, N'Haddad'),
    (17, N'Zeroual'),
    (18, N'Benali'),
    (19, N'Ouazzani'),
    (20, N'Kabbaj'),
    (21, N'Skalli'),
    (22, N'Filali'),
    (23, N'Sebti'),
    (24, N'Lamrani'),
    (25, N'Bakkali'),
    (26, N'Daoudi'),
    (27, N'Ennaji'),
    (28, N'Rachidi'),
    (29, N'Slaoui'),
    (30, N'Tahiri'),
    (31, N'Belkadi'),
    (32, N'Guerrouj'),
    (33, N'Moussaoui'),
    (34, N'Qadiri'),
    (35, N'Hajji'),
    (36, N'Boukhari'),
    (37, N'Raji'),
    (38, N'Mejjati'),
    (39, N'Sbai'),
    (40, N'Talbi');

-- Repartition par service (en %, total 100)
INSERT INTO @Services (borne_inf, borne_sup, valeur) VALUES
    (0, 22, N'Production'),
    (22, 37, N'Logistique'),
    (37, 52, N'Commercial'),
    (52, 64, N'Informatique'),
    (64, 76, N'Maintenance'),
    (76, 84, N'Comptabilite'),
    (84, 92, N'Qualite'),
    (92, 100, N'Ressources Humaines');

-- Repartition par ville (en %, total 100)
INSERT INTO @Villes (borne_inf, borne_sup, id_ville) VALUES
    (0, 18, 'CAS'),
    (18, 34, 'AGA'),
    (34, 46, 'RAB'),
    (46, 58, 'MAR'),
    (58, 68, 'TNG'),
    (68, 76, 'FES'),
    (76, 83, 'KEN'),
    (83, 89, 'MEK'),
    (89, 95, 'TET'),
    (95, 100, 'OUJ');

WITH Numeros AS (
    SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
),
Tirages AS (
    SELECT
        1000 + n AS code_emp,
        ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(n, '|prenom')), 1, 4) AS INT) AS BIGINT)) % 40 + 1 AS i_prenom,
        ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(n, '|nom')), 1, 4) AS INT) AS BIGINT)) % 40 + 1 AS i_nom,
        ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(n, '|service')), 1, 4) AS INT) AS BIGINT)) % 100 AS r_service,
        ABS(CAST(CAST(SUBSTRING(HASHBYTES('SHA2_256', CONCAT(n, '|ville')), 1, 4) AS INT) AS BIGINT)) % 100 AS r_ville
    FROM Numeros
)
INSERT INTO dbo.Employe (code_emp, nom, prenom, service, id_ville)
SELECT t.code_emp, nm.valeur, pr.valeur, sv.valeur, vl.id_ville
FROM Tirages AS t
JOIN @Prenoms  AS pr ON pr.id = t.i_prenom
JOIN @Noms     AS nm ON nm.id = t.i_nom
JOIN @Services AS sv ON t.r_service >= sv.borne_inf AND t.r_service < sv.borne_sup
JOIN @Villes   AS vl ON t.r_ville   >= vl.borne_inf AND t.r_ville   < vl.borne_sup;
GO
