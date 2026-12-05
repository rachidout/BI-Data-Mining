USE AbsenceDB;
GO


CREATE TABLE dbo.Ville (
    id_ville VARCHAR(20)   NOT NULL,
    nom      NVARCHAR(100) NOT NULL,
    region   NVARCHAR(100) NOT NULL,
    pays     NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_Ville PRIMARY KEY (id_ville)
);

CREATE TABLE dbo.Categorie (
    id_categorie INT           NOT NULL,
    nom_cat      NVARCHAR(100) NOT NULL,
    description  NVARCHAR(255) NULL,

    CONSTRAINT PK_Categorie PRIMARY KEY (id_categorie)
);

CREATE TABLE dbo.Employe (
    code_emp INT           NOT NULL,
    nom      NVARCHAR(100) NOT NULL,
    prenom   NVARCHAR(100) NOT NULL,
    service  NVARCHAR(100) NOT NULL,
    id_ville VARCHAR(20)   NOT NULL,

    CONSTRAINT PK_Employe PRIMARY KEY (code_emp),

    CONSTRAINT FK_Employe_Ville
        FOREIGN KEY (id_ville)
        REFERENCES dbo.Ville(id_ville)
);

CREATE TABLE dbo.Demande_Absence (
    num_dem      INT          NOT NULL,
    date_demande DATE         NOT NULL,
    date_debut   DATE         NOT NULL,
    date_fin     DATE         NOT NULL,
    status       NVARCHAR(30) NOT NULL,
    id_categorie INT          NOT NULL,

    CONSTRAINT PK_Demande_Absence PRIMARY KEY (num_dem),

    CONSTRAINT FK_Demande_Categorie
        FOREIGN KEY (id_categorie)
        REFERENCES dbo.Categorie(id_categorie),

    CONSTRAINT CK_Demande_Dates
        CHECK (date_fin >= date_debut),

    CONSTRAINT CK_Demande_Status
        CHECK (status IN (N'Acceptee', N'Refusee', N'En attente'))
);

CREATE TABLE dbo.Detail_Absence (
    num_demande      INT           NOT NULL,
    code_employe     INT           NOT NULL,
    nb_jour          DECIMAL(8,2)  NOT NULL,
    taux_absenteisme DECIMAL(5,2)  NULL,

    CONSTRAINT PK_Detail_Absence
        PRIMARY KEY (num_demande, code_employe),

    CONSTRAINT FK_Detail_Demande
        FOREIGN KEY (num_demande)
        REFERENCES dbo.Demande_Absence(num_dem),

    CONSTRAINT FK_Detail_Employe
        FOREIGN KEY (code_employe)
        REFERENCES dbo.Employe(code_emp),

    CONSTRAINT CK_Detail_NbJour
        CHECK (nb_jour >= 0),

    CONSTRAINT CK_Detail_Taux
        CHECK (taux_absenteisme BETWEEN 0 AND 100)
);
GO
