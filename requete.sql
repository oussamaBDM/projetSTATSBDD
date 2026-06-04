/*
--Q1
SELECT n56,n57+n58+n59 AS total
FROM import;

--Q2
SELECT SUM(n56), SUM(n57+n58+n59) AS total
FROM import;

--Q3
SELECT n74,ROUND((n51 * 1.0 / n47 * 100)) AS total
FROM import 
WHERE n47 <> 0;

--Q4
SELECT COUNT(*)
FROM import
WHERE n47 <> 0 AND n74-(n51 *1.0 / n47 * 100) >= 1;

--Q5
SELECT n76,ROUND((n53 * 1.0 / n47) * 100 )AS total
FROM import
WHERE n47 <> 0;

--Q6 
SELECT ROUND((nb_admis_avant_fin * 1.0 / nb_admis_total * 100)) AS total
FROM stats_admission
WHERE nb_admis_total <> 0;

--Q7
SELECT n81,ROUND((n55 * 1.0 / n56) * 100 )AS total
FROM import
WHERE n56 <> 0;

--Q8

SELECT ROUND((nb_admis_boursiers * 1.0 / nb_admis_neoBachelier) * 100 )AS total
FROM stats_admission
WHERE nb_admis_neoBachelier <> 0;





SELECT 
    f.formation_general,
    SUM(sd.nb_voeux_total) AS total_candidats,
    SUM(sd.nb_voeux_candidates) AS total_filles,
    ROUND((SUM(sd.nb_voeux_candidates)* 1.0 /SUM(sd.nb_voeux_total) * 100), 2) AS pourcentage_filles
FROM offre o
JOIN formation f ON o.fno = f.fno
JOIN stats_demande sd ON o.cod_form = sd.cod_form
JOIN etablissement e ON o.uai = e.uai
JOIN localisation l ON e.commune = l.commune
WHERE (l.region = 'Bourgogne-Franche-Comté' OR l.region = 'Grand Est')
  AND (f.formation_general LIKE '%Sciences%' 
       OR f.formation_general LIKE '%Informatique%'
       OR f.formation_general LIKE '%Mathématiques%'
       OR f.formation_general LIKE '%Physique%'
       OR f.formation_general LIKE '%Chimie%'
       OR f.formation_general LIKE '%Ingénieur%'
       OR f.formation_general LIKE '%SVT%')
GROUP BY f.formation_general
ORDER BY pourcentage_filles ASC;


SELECT 
    f.selectivite,
    -- On utilise COALESCE pour transformer les NULL en 0 au cas où
    SUM(COALESCE(sd.nb_voeux_gen, 0)) AS candidats_gen,
    SUM(COALESCE(sa.nb_admis_gen, 0)) AS admis_gen,
    SUM(COALESCE(sd.nb_voeux_tech, 0)) AS candidats_tech,
    SUM(COALESCE(sa.nb_admis_tech, 0)) AS admis_tech
FROM offre o
JOIN formation f ON o.fno = f.fno
JOIN stats_demande sd ON o.cod_form = sd.cod_form
JOIN stats_admission sa ON o.cod_form = sa.cod_form
JOIN etablissement e ON o.uai = e.uai
JOIN localisation l ON e.commune = l.commune
WHERE (l.region = 'Bourgogne-Franche-Comté' OR l.region = 'Grand Est')
GROUP BY f.formation_general, f.selectivite
ORDER BY candidats_tech DESC;


SELECT 
    CASE 
        WHEN f.formation_general LIKE 'BTS%' OR f.formation_general LIKE 'BUT%' THEN 'Court (Pro/Techno)'
        WHEN f.formation_general LIKE 'Licence%' THEN 'Court (Généraliste)'
        WHEN f.formation_general LIKE 'CPGE%' OR f.formation_general LIKE 'Ingénieur%' THEN 'Long (Sélectif)'
        ELSE 'Autre'
    END AS duree_etudes,
    COUNT(*) AS nb_formations,
    SUM(sa.nb_admis_total) AS total_admis,
    SUM(sa.nb_admis_boursiers) AS total_boursiers,
    ROUND((SUM(sa.nb_admis_boursiers)::DECIMAL / NULLIF(SUM(sa.nb_admis_total), 0) * 100), 2) AS part_boursiers_moyenne
FROM offre o
JOIN formation f ON o.fno = f.fno
JOIN stats_admission sa ON o.cod_form = sa.cod_form
JOIN etablissement e ON o.uai = e.uai
JOIN localisation l ON e.commune = l.commune
WHERE (l.region = 'Bourgogne-Franche-Comté' OR l.region = 'Grand Est')
GROUP BY 1
ORDER BY part_boursiers_moyenne DESC;


SELECT 
    e.uai,
    sd.nb_voeux_total AS total_candidats,
    sd.nb_voeux_candidates AS candidates_femmes,
    -- Calcul du pourcentage de filles parmi les candidats
    ROUND((sd.nb_voeux_candidates::DECIMAL / NULLIF(sd.nb_voeux_total, 0) * 100), 2) AS taux_filles_candidat
FROM offre o
JOIN etablissement e ON o.uai = e.uai
JOIN stats_demande sd ON o.cod_form = sd.cod_form
JOIN formation f ON o.fno = f.fno
WHERE o.uai IN ('0211139Z', '0900231M')
  AND f.formation_general ILIKE '%BUT - Informatique%';

SELECT 
    e.uai,
    f.formation_general, -- On l'affiche pour vérifier qu'on ne se trompe pas
    ss.nb_classes_total,
    ss.nb_classes_gen AS BG_classes,
    ss.nb_classes_tech AS BTN_classes,
    (ss.nb_classes_total - ss.nb_classes_gen - ss.nb_classes_tech) AS Autres_classes
FROM offre o
JOIN etablissement e ON o.uai = e.uai
JOIN stats_selection ss ON o.cod_form = ss.cod_form
JOIN formation f ON o.fno = f.fno
WHERE o.uai IN ('0211139Z', '0900231M')
  AND f.formation_general ILIKE '%BUT - Informatique%'
  AND f.formation_general NOT ILIKE '%apprentissage%'; 
  -- Le NOT ILIKE permet d'éviter de compter deux fois si l'IUT propose l'alternance
  */
  SELECT 
    e.uai,
    e.nom AS nom_etablissement,
    sa.nb_admis_total,
    sa.nb_admis_boursiers,
    -- Calcul du pourcentage de boursiers parmi les admis
    ROUND((sa.nb_admis_boursiers::DECIMAL / NULLIF(sa.nb_admis_total, 0) * 100), 2) AS taux_boursiers_admis
FROM offre o
JOIN etablissement e ON o.uai = e.uai
JOIN stats_admission sa ON o.cod_form = sa.cod_form
JOIN formation f ON o.fno = f.fno
WHERE o.uai IN ('0211139Z', '0900231M')
  AND f.formation_general ILIKE '%BUT - Informatique%'
  AND f.formation_general NOT ILIKE '%apprentissage%';