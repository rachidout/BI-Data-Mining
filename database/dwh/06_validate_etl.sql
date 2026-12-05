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