USE AbsenceDW;
GO

SET XACT_ABORT OFF;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Donnees temporaires
    INSERT INTO dbo.Dim_Employe (code_emp, nom)
    VALUES (99999, N'Test');

    DECLARE @emp INT = SCOPE_IDENTITY();

    INSERT INTO dbo.Dim_Categorie (id_categorie, nom_cat)
    VALUES (99999, N'Maladie Test');

    DECLARE @cat INT = SCOPE_IDENTITY();

    INSERT INTO dbo.Dim_Temps
    (SK_Temps, date_jour, jour, mois, trimestre,
     semestre, annee, nom_jour, nom_mois, jour_ouvre)
    VALUES
    (20261109, '2026-11-09', 9, 11, 4, 2, 2026,
     N'Lundi', N'Novembre', 1),
    (20261110, '2026-11-10', 10, 11, 4, 2, 2026,
     N'Mardi', N'Novembre', 1);

    -- Ligne valide
    INSERT INTO dbo.Fait_Absence
    VALUES (@emp, 20261109, @cat, 1, 1);

    DECLARE @Tests TABLE (
        ID INT IDENTITY(1,1),
        Nom NVARCHAR(100),
        Employe INT,
        Temps INT,
        Categorie INT,
        Absence DECIMAL(4,2),
        Theorique DECIMAL(4,2),
        ErreurAttendue INT
    );

    INSERT INTO @Tests
    VALUES
    (N'Cle primaire dupliquee',
     @emp, 20261109, @cat, 1, 1, 2627),

    (N'Employe inexistant',
     -1, 20261110, @cat, 1, 1, 547),

    (N'Date inexistante',
     @emp, -1, @cat, 1, 1, 547),

    (N'Categorie inexistante',
     @emp, 20261110, -1, 1, 1, 547),

    (N'Jours absence invalides',
     @emp, 20261110, @cat, 2, 1, 547),

    (N'Jours theoriques invalides',
     @emp, 20261110, @cat, 1, 0, 547),

    (N'Categorie incoherente',
     @emp, 20261110, 0, 1, 1, 547);

    DECLARE @i INT = 1;

    WHILE @i <= 7
    BEGIN
        BEGIN TRY

            INSERT INTO dbo.Fait_Absence
            SELECT Employe, Temps, Categorie,
                   Absence, Theorique
            FROM @Tests
            WHERE ID = @i;

            THROW 51000,
                'Une insertion invalide a ete acceptee.', 1;

        END TRY
        BEGIN CATCH

            IF ERROR_NUMBER() <>
                (SELECT ErreurAttendue
                 FROM @Tests WHERE ID = @i)
                THROW;

            SELECT
                Nom AS Test,
                'PASS' AS Resultat,
                ERROR_NUMBER() AS CodeErreur,
                ERROR_MESSAGE() AS Detail
            FROM @Tests
            WHERE ID = @i;

        END CATCH;

        SET @i = @i + 1;
    END;

    ROLLBACK TRANSACTION;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;