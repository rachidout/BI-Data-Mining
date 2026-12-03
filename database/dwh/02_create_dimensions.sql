USE AbsenceDW;
GO

CREATE TABLE dbo.Dim_Employe (
    SK_Employe INT IDENTITY(1,1) PRIMARY KEY,
    code_emp INT NOT NULL UNIQUE,
    nom NVARCHAR(100),
    prenom NVARCHAR(100),
    service NVARCHAR(100),
    ville NVARCHAR(100),
    region NVARCHAR(100),
    pays NVARCHAR(100)
);
CREATE TABLE dbo.Dim_Temps (
    SK_Temps INT PRIMARY KEY,
    date_jour DATE NOT NULL UNIQUE,
    jour TINYINT NOT NULL,
    mois TINYINT NOT NULL,
    trimestre TINYINT NOT NULL,
    semestre TINYINT NOT NULL,
    annee SMALLINT NOT NULL,
    nom_jour NVARCHAR(20),
    nom_mois NVARCHAR(20),
    jour_ouvre BIT NOT NULL
);
CREATE TABLE dbo.Dim_Categorie (
    SK_Categorie INT IDENTITY(1,1) PRIMARY KEY,
    id_categorie INT UNIQUE,
    nom_cat NVARCHAR(100) NOT NULL,
    description NVARCHAR(255)
);
SET IDENTITY_INSERT dbo.Dim_Categorie ON;

INSERT INTO dbo.Dim_Categorie (
    SK_Categorie,
    id_categorie,
    nom_cat,
    description
)
VALUES (
    0,
    NULL,
    N'Aucune absence',
    N'Journée de travail sans absence'
);

SET IDENTITY_INSERT dbo.Dim_Categorie OFF;