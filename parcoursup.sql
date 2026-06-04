DROP TABLE IF EXISTS stats_mentions,stats_selection,stats_admission,stats_demande,offre,formation,etablissement,localisation, import CASCADE;

CREATE TABLE import (
    n1 int, n2 text, n3 char(8), n4 text, n5 char(3), n6 text, n7 text, n8 text, n9 text, n10 text,
    n11 text, n12 text, n13 text, n14 text, n15 text, n16 text, n17 text, n18 int, n19 int, n20 int,
    n21 int, n22 int, n23 int, n24 int, n25 int, n26 int, n27 int, n28 int, n29 int, n30 int,
    n31 int, n32 int, n33 int, n34 int, n35 int, n36 int, n37 int, n38 int, n39 int, n40 int,
    n41 int, n42 int, n43 int, n44 int, n45 int, n46 int, n47 int, n48 int, n49 int, n50 int,
    n51 int, n52 int, n53 int, n54 int, n55 int, n56 int, n57 int, n58 int, n59 int, n60 int,
    n61 int, n62 int, n63 int, n64 int, n65 int, n66 int, n67 int, n68 int, n69 int, n70 int,
    n71 int, n72 int, n73 float, n74 float, n75 float, n76 float, n77 float, n78 float, n79 float, n80 float,
    n81 float, n82 float, n83 float, n84 float, n85 float, n86 float, n87 float, n88 float, n89 float, n90 float,
    n91 float, n92 float, n93 float, n94 float, n95 float, n96 float, n97 float, n98 float, n99 float, n100 float,
    n101 text, n102 text, n103 text, n104 text, n105 text, n106 text, n107 text, n108 text, n109 text, n110 int,
    n111 text, n112 text, n113 int, n114 int, n115 int, n116 text, n117 text, n118 text
);

\copy import FROM 'parcoursup.csv' WITH (DELIMITER ';', NULL '');

CREATE TABLE localisation(commune, code_dept, departement, region, academie)
AS SELECT n9,MAX(n5),MAX(n6),MAX(n7), MAX(n8)
FROM import GROUP BY n9;

ALTER TABLE localisation ADD PRIMARY KEY (commune);

CREATE TABLE etablissement(uai,nom,statut,commune)
AS SELECT DISTINCT n3,n4,n2,n9
FROM import;

ALTER TABLE etablissement ADD PRIMARY KEY(uai);
ALTER TABLE etablissement ADD CONSTRAINT fk_commune FOREIGN KEY(commune) REFERENCES localisation(commune);

CREATE TABLE formation(fno,formation_general,selectivite)
AS SELECT DISTINCT n13,n10,n11
FROM import;

ALTER TABLE formation ADD PRIMARY KEY(fno);

CREATE TABLE offre(cod_form,uai,fno,capacite,taux_acces)
AS SELECT DISTINCT n110,n3,n13,n18,n113
FROM import;

ALTER TABLE offre ADD PRIMARY KEY (cod_form);
ALTER TABLE offre ADD CONSTRAINT fk_uai FOREIGN KEY (uai) REFERENCES etablissement(uai);
ALTER TABLE offre ADD CONSTRAINT fk_fno FOREIGN KEY (fno) REFERENCES formation(fno);

CREATE TABLE stats_demande(cod_form,nb_voeux_total,nb_voeux_candidates,nb_voeux_gen,nb_voeux_tech,nb_voeux_pro)
AS SELECT n110,n19,n20,n23,n25,n27
FROM import;

ALTER TABLE stats_demande ADD PRIMARY KEY (cod_form);
ALTER TABLE stats_demande ADD CONSTRAINT fk_demande_offre FOREIGN KEY (cod_form) REFERENCES offre(cod_form);

CREATE TABLE stats_selection(cod_form,nb_classes_total,nb_classes_gen,nb_classes_tech,nb_classes_pro)
AS SELECT n110,n35,n39,n41,n43
FROM import;

ALTER TABLE stats_selection ADD PRIMARY KEY (cod_form);
ALTER TABLE stats_selection ADD CONSTRAINT fk_selection_offre FOREIGN KEY (cod_form) REFERENCES offre(cod_form);

CREATE TABLE stats_admission(cod_form,nb_admis_total,nb_admis_candidates,nb_admis_boursiers,nb_admis_gen,nb_admis_tech,nb_admis_pro_effectif,nb_admis_pro,nb_admis_avant_fin,nb_admis_autres, nb_admis_neoBachelier)
AS SELECT n110,n47,n49,n55,n57,n58,n59,n93,n53,n60,n56
FROM import;

ALTER TABLE stats_admission ADD PRIMARY KEY (cod_form);
ALTER TABLE stats_admission ADD CONSTRAINT fk_admis_offre FOREIGN KEY (cod_form) REFERENCES offre(cod_form);

CREATE TABLE stats_mentions(cod_form,nb_mention_gen,nb_mention_tech,nb_mention_pro)
AS SELECT n110,n67,n68,n69
FROM import;

ALTER TABLE stats_mentions ADD PRIMARY KEY (cod_form);
ALTER TABLE stats_mentions ADD CONSTRAINT fk_mentions_offre FOREIGN KEY (cod_form) REFERENCES offre(cod_form);