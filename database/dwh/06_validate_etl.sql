USE AbsenceDW;
GO

SELECT
    e.service,
    COUNT(DISTINCT f.SK_Employe) AS Nb_Employes,
    SUM(f.NB_JOURS_ABSENCE) AS Jours_Absence,
    SUM(f.NB_JOURS_THEORIQUES) AS Jours_Theoriques,
    CAST(
        100.0 * SUM(f.NB_JOURS_ABSENCE)
        / NULLIF(SUM(f.NB_JOURS_THEORIQUES), 0)
        AS DECIMAL(6,3)
    ) AS Taux_Absenteisme
FROM dbo.Fait_Absence f
JOIN dbo.Dim_Employe e
    ON f.SK_Employe = e.SK_Employe
GROUP BY e.service
ORDER BY e.service;

-- Jours d'absence par categorie (hors categorie technique).
SELECT
    c.id_categorie,
    c.nom_cat,
    COALESCE(SUM(f.NB_JOURS_ABSENCE), 0) AS Jours_Absence
FROM dbo.Dim_Categorie c
LEFT JOIN dbo.Fait_Absence f
    ON f.SK_Categorie = c.SK_Categorie
WHERE c.SK_Categorie <> 0
GROUP BY c.id_categorie, c.nom_cat
ORDER BY c.id_categorie;
