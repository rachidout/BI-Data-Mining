USE AbsenceDB;
GO

INSERT INTO dbo.Ville (id_ville, nom, region, pays)
VALUES
    ('AGA', N'Agadir',     N'Souss-Massa',               N'Maroc'),
    ('CAS', N'Casablanca', N'Casablanca-Settat',         N'Maroc'),
    ('RAB', N'Rabat',      N'Rabat-Sale-Kenitra',        N'Maroc'),
    ('KEN', N'Kenitra',    N'Rabat-Sale-Kenitra',        N'Maroc'),
    ('MAR', N'Marrakech',  N'Marrakech-Safi',            N'Maroc'),
    ('FES', N'Fes',        N'Fes-Meknes',                N'Maroc'),
    ('MEK', N'Meknes',     N'Fes-Meknes',                N'Maroc'),
    ('TNG', N'Tanger',     N'Tanger-Tetouan-Al Hoceima', N'Maroc'),
    ('TET', N'Tetouan',    N'Tanger-Tetouan-Al Hoceima', N'Maroc'),
    ('OUJ', N'Oujda',      N'Oriental',                  N'Maroc');

INSERT INTO dbo.Categorie (id_categorie, nom_cat, description)
VALUES
    (1, N'Maladie',             N'Arret maladie avec certificat medical'),
    (2, N'Accident de travail', N'Absence suite a un accident survenu au travail'),
    (3, N'Conge de naissance',  N'Conge accorde a la naissance d''un enfant'),
    (4, N'Evenement familial',  N'Mariage, deces ou autre evenement familial'),
    (5, N'Formation',           N'Absence pour formation externe'),
    (6, N'Absence injustifiee', N'Absence sans justificatif');
GO
