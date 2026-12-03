USE AbsenceDW;
GO

CREATE TABLE dbo.Fait_Absence (
    SK_Employe INT NOT NULL,
    SK_Temps INT NOT NULL,
    SK_Categorie INT NOT NULL,

    NB_JOURS_ABSENCE DECIMAL(4,2) NOT NULL,
    NB_JOURS_THEORIQUES DECIMAL(4,2) NOT NULL,

    CONSTRAINT PK_Fait_Absence
        PRIMARY KEY (SK_Employe, SK_Temps),

    CONSTRAINT FK_Fait_Employe
        FOREIGN KEY (SK_Employe)
        REFERENCES dbo.Dim_Employe(SK_Employe),

    CONSTRAINT FK_Fait_Temps
        FOREIGN KEY (SK_Temps)
        REFERENCES dbo.Dim_Temps(SK_Temps),

    CONSTRAINT FK_Fait_Categorie
        FOREIGN KEY (SK_Categorie)
        REFERENCES dbo.Dim_Categorie(SK_Categorie),

    CONSTRAINT CK_Jours_Theoriques
        CHECK (NB_JOURS_THEORIQUES = 1),

    CONSTRAINT CK_Jours_Absence
        CHECK (NB_JOURS_ABSENCE IN (0, 1)),

    CONSTRAINT CK_Categorie_Absence
        CHECK (
            (NB_JOURS_ABSENCE = 0 AND SK_Categorie = 0)
            OR
            (NB_JOURS_ABSENCE = 1 AND SK_Categorie <> 0)
        )
);
GO