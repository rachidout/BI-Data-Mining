USE AbsenceDB;
GO


SET XACT_ABORT OFF;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Ville (id_ville, nom, region, pays)
    VALUES ('TST', N'VilleTest', N'RegionTest', N'PaysTest');

    INSERT INTO dbo.Categorie (id_categorie, nom_cat, description)
    VALUES (99901, N'CategorieTest', NULL);

    INSERT INTO dbo.Employe (code_emp, nom, prenom, service, id_ville)
    VALUES (99901, N'Nom', N'Prenom', N'Service', 'TST');

    INSERT INTO dbo.Demande_Absence
        (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
    VALUES
        (99901, '2026-11-02', '2026-11-03', '2026-11-04', N'Acceptee',   99901),
        (99902, '2026-11-02', '2026-11-05', '2026-11-05', N'En attente', 99901),
        (99903, '2026-11-02', '2026-11-06', '2026-11-06', N'Refusee',    99901);

    -- taux_absenteisme peut etre NULL
    INSERT INTO dbo.Detail_Absence
        (num_demande, code_employe, nb_jour, taux_absenteisme)
    VALUES
        (99901, 99901, 2, 0.77),
        (99902, 99901, 1, NULL);

    -- Cas invalides : chaque instruction doit echouer avec l'erreur attendue
    -- 2627 = cle primaire dupliquee, 547 = FK ou CHECK, 515 = NULL interdit
    DECLARE @Tests TABLE (
        ID INT IDENTITY(1,1),
        Nom NVARCHAR(100),
        Instruction NVARCHAR(MAX),
        ErreurAttendue INT
    );

    INSERT INTO @Tests (Nom, Instruction, ErreurAttendue)
    VALUES
    (N'Ville : cle primaire dupliquee',
     N'INSERT INTO dbo.Ville (id_ville, nom, region, pays)
       VALUES (''TST'', ''X'', ''X'', ''X'')', 2627),

    (N'Employe : ville inexistante',
     N'INSERT INTO dbo.Employe (code_emp, nom, prenom, service, id_ville)
       VALUES (99902, ''N'', ''P'', ''S'', ''ZZZ'')', 547),

    (N'Employe : ville obligatoire',
     N'INSERT INTO dbo.Employe (code_emp, nom, prenom, service, id_ville)
       VALUES (99902, ''N'', ''P'', ''S'', NULL)', 515),

    (N'Demande : categorie inexistante',
     N'INSERT INTO dbo.Demande_Absence
         (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
       VALUES (99904, ''2026-11-02'', ''2026-11-03'', ''2026-11-03'', ''Acceptee'', -1)', 547),

    (N'Demande : date_fin avant date_debut',
     N'INSERT INTO dbo.Demande_Absence
         (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
       VALUES (99904, ''2026-11-02'', ''2026-11-05'', ''2026-11-03'', ''Acceptee'', 99901)', 547),

    (N'Demande : statut invalide',
     N'INSERT INTO dbo.Demande_Absence
         (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
       VALUES (99904, ''2026-11-02'', ''2026-11-03'', ''2026-11-03'', ''Inconnu'', 99901)', 547),

    (N'Demande : date_debut obligatoire',
     N'INSERT INTO dbo.Demande_Absence
         (num_dem, date_demande, date_debut, date_fin, status, id_categorie)
       VALUES (99904, ''2026-11-02'', NULL, ''2026-11-03'', ''Acceptee'', 99901)', 515),

    (N'Detail : demande inexistante',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (-1, 99901, 1, NULL)', 547),

    (N'Detail : employe inexistant',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99903, -1, 1, NULL)', 547),

    (N'Detail : cle primaire dupliquee',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99901, 99901, 1, NULL)', 2627),

    (N'Detail : nb_jour negatif',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99903, 99901, -1, NULL)', 547),

    (N'Detail : taux superieur a 100',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99903, 99901, 1, 150)', 547),

    (N'Detail : taux negatif',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99903, 99901, 1, -5)', 547),

    (N'Detail : nb_jour obligatoire',
     N'INSERT INTO dbo.Detail_Absence (num_demande, code_employe, nb_jour, taux_absenteisme)
       VALUES (99903, 99901, NULL, NULL)', 515);

    DECLARE @Resultats TABLE (
        Test NVARCHAR(100),
        Resultat VARCHAR(10),
        CodeErreur INT
    );

    DECLARE @i INT = 1;
    DECLARE @n INT = (SELECT COUNT(*) FROM @Tests);
    DECLARE @sql NVARCHAR(MAX);
    DECLARE @msg NVARCHAR(400);

    WHILE @i <= @n
    BEGIN
        SELECT @sql = Instruction FROM @Tests WHERE ID = @i;

        BEGIN TRY
            EXEC (@sql);
            THROW 51000, 'Une insertion invalide a ete acceptee.', 1;
        END TRY
        BEGIN CATCH
            IF ERROR_NUMBER() <>
                (SELECT ErreurAttendue FROM @Tests WHERE ID = @i)
            BEGIN
                SET @msg = CONCAT(
                    N'TEST ECHOUE : ',
                    (SELECT Nom FROM @Tests WHERE ID = @i),
                    N' - erreur recue ', ERROR_NUMBER(),
                    N' : ', ERROR_MESSAGE());
                THROW 51001, @msg, 1;
            END;

            INSERT INTO @Resultats (Test, Resultat, CodeErreur)
            SELECT Nom, 'PASS', ERROR_NUMBER()
            FROM @Tests WHERE ID = @i;
        END CATCH;

        SET @i = @i + 1;
    END;

    ROLLBACK TRANSACTION;

    SELECT Test, Resultat, CodeErreur FROM @Resultats;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
