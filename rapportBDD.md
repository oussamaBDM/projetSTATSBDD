---
title: "SAE 2.04 : Rapport de Base de Données"
subtitle: "Analyse des données Parcoursup - Session 2025"
author: 
  - "Oussama HOUAIDJ"
  - "Zakaria BADAI"
date: "2025/2026"
lang: fr-FR
toc: true
number-sections: true
---

# 1. Introduction

Dans le cadre de cette **SAÉ**, nous étudions les données de **Parcoursup** en 2025. 

Ce projet consiste à exploiter les données mises à disposition par Parcoursup afin de comprendre la structure des vœux, les classements et les admissions dans l’enseignement supérieur. L'objectif central est de transformer des **données brutes**en une **base de données** organisée, cohérente et facilement exploitable.

---

# 2. Récupération des données

### 2.1 Téléchargement et organisation
La première étape a consisté à récupérer les données officiel. 

**Méthodologie :**

* 1. **Extraction :** Récupération du fichier au format `.csv`.
* 2. **Stockage :** Déplacement du fichier dans un répertoire de travail dédié nommé `SAEBDD`.
* 3. **Nommage :** Pour simplifier les futurs scripts d'importation et de requêtage, nous avons renommé le fichier en `parcoursup.csv`.

### 2.2 Analyse visuelle du fichier
Dès l'ouverture du fichier, plusieurs constats s'imposent sur sa structure :

* **Le séparateur :** Les données sont délimitées par des **points-virgules (`;`)**.
* **La structure :** On remarque immédiatement que les colonnes mélangent des informations de natures différentes sur une seule ligne :
    * Informations sur l'**établissement** (nom, UAI, ville).
    * Détails de la **formation** (filière, sélectivité).
    * Indicateurs **statistiques** (nombre de candidats, boursiers, mentions).

---

# 3. Analyse du fichier récupéré

### Q1. Nombre de lignes dans le fichier

Pour déterminer le volume de données à traiter, nous avons effectué une commande simple :

```bash
cat parcoursup.csv | wc -l
```

* **Nombre total de lignes :** `14253`
* **Justifiaction :** Ici, la commande nous donne directement le nombre de lignes du fichier.
À noter qu’il faut enlever une ligne correspondant à l’en-tête du fichier : il y a donc réellement c lignes de contenu.

### Q2. Que représente une ligne ?

Après avoir regardé un peu le fichier, nous en avons déduit un résultat.
Chaque ligne représente une **formation précise au sein d'un établissement**.
Donc, au total, en 2025, Parcoursup proposait 14 252 formations.

### Q3. Combien y-a t-il de colonnes ?

Pour déterminer le nombre de colonnes, nous avons isolé la première ligne `head -n 1` afin de compter les séparateurs :

```bash
cat parcoursup.csv | head -n 1| grep -o ';'|wc -l
```

* **Nombre total de colonnes :** `117`
* **Justifiaction :** Le fichier utilise le point-virgule `;` comme délimiteur entre chaque colonne. La commande nous indique qu'il y a 117 séparateurs sur une ligne. Le dernier champ n'étant pas suivi d'un point-virgule, il faut ajouter 1 au résultat précédent : il y a donc réellement **118** colonnes dans le fichier.

### Q4. Quelle colonne identifie un établissement ?

Pour identifier un établissement de manière unique, nous nous fions au code **UAI**. Ce code fait office de numéro d'identité unique pour chaque établissement. C'est comme une clé primaire.

Pour trouver le nom exact et la position de cette colonne dans notre fichier, nous avons utilisé la commande suivante :
```bash
cat parcoursup.csv |head -n 1| tr ';' '\n'|cat -n|grep -w 'UAI'
```
* **Numéro de la colonnes :** `3`
* **Nom de la colonne :** `Code UAI de l'établissement`

### Q5. uelle colonne identifie une formation ?

L'identification d'une formation est plus complexe que celle d'un établissement car un même lycée ou une même université propose plusieurs cursus. En analysant nous avons identifié la variable la plus précise.
```bash
cat parcoursup.csv |head -n 1| tr ';' '\n'|cat -n|grep -w 'formation'
```
* **Numéro de la colonnes :** `16`
* **Nom de la colonne :** `Filière de formation très détaillée`

### Q6.Comment repérer notre BUT Informatique ?

On va effectuer une commande avec des filtres précis. Par exemple, on sait que l’IUT se situe à Villeneuve-d’Ascq et qu’il s’agit d’un `BUT` dans le domaine de `l’informatique`.
On va donc orienter notre commande avec ces critères :
```bash
cat parcoursup.csv |grep -w 'BUT'|grep -w 'Informatique'|grep -w 'Villeneuve'
```

On tombe bien sur notre IUT ainsi que sur toutes les informations de la formation.

### Q7.Quelle colonne identifie un département ?

Comme précédemment, on effectue quasiment la même commande, mais ici on se focalise sur le mot-clé `Département`

```bash
cat parcoursup.csv |head -n 1| tr ';' '\n'|cat -n|grep -w 'Département'
```
* **Numéro de la colonnes :** `6`
* **Nom de la colonne :** `Département de l’établissement`

### Q8.omment envisagez vous importer ces données ?

Pour intégrer ces données dans notre base, nous n'envisageons pas de faire une saisie manuelle, ce qui serait impossible vu les 14 252 lignes.
Cela prendrait bien trop de temps et d’énergie.

Nous allons utiliser la commande `COPY`, qui nous permettra de copier toutes les données du CSV vers une table importée, que nous ventilerons par la suite pour nous faciliter la tâche.
À partir de la table d’import, nous créerons plusieurs tables qui nous permettront d’y voir plus clair à travers toutes ces données.

### Q9.Quels problèmes identifiez vous dans ces données initiales ?

Après avoir exploré le fichier, nous avons identifié plusieurs problèmes qui selon nous poserait certains problèmes :

**1. La redondance:**
Nous savons qu’il faut toujours, au maximum, éviter la redondance lorsqu’elle est possible.
Ici c'est l'un des plus gros problème. Comme chaque ligne représente une formation, les informations d'un même établissement sont répétées des dizaines de fois. Si on modifie le nom d'un lycée sur une ligne mais pas sur les autres, nos données deviennent incohérentes.

**2. Le mélange des types de données :**
Dans un même fichier, on retrouve à la fois des informations **géographiques** , des informations **administratives** et des **statistiques**. Tout est mélangé sur une seule ligne géante de 118 colonnes, ce qui rend la lecture difficile. C’est donc ici que la ventilation des données prend sens, car elle nous permettra d’y voir plus clair.

**3. Les colonnes inutiles ou vides :**
Sur les 118 colonnes, beaucoup ne nous serviront pas pour notre base. De plus, certaines cellules sont vides pour certaines formations, ce qui peut créer des erreurs lors de l'importation (`NULL`).

Ici, ces problèmes nous montrent à quel point le traitement des données directement depuis un fichier `CSV` peut se révéler fastidieux et très complexe.
Face à ces nombreux problèmes, nous allons organiser le transfert de toutes ces données vers une base de données contenant plusieurs tables.
La création de notre base nous aidera à traiter et analyser les données de manière plus précise et moins fatigante.

# 4. Importation des données

### Note : Qu'est-ce que le fichier `dico.xls` ?

Le fichier `dico.xls` est ce qu'on appelle un **Dictionnaire des données**.
Comme notre fichier `parcoursup.csv` est immense et contient 118 colonnes, le dictionnaire sert à nous guider.

**Il nous indique pour chaque colonne :**
1. **Sa définition :** Il explique concrètement ce que contient la colonne pour qu'on ne se trompe pas de chiffre.
2. **Son type :** Il nous dit si c'est du texte, un nombre ou un pourcentage.
3. **Son importance :** Il nous aide à savoir quelles colonnes sont essentielles et lesquelles nous pouvons ignorer pour notre projet.

Maintenant que l’on sait un peu plus ce qu’est un` dico.xls`, cela va nous aider à le constituer.

### Q1. Constitution du fichier dico.xls

Comme dit précédemment, le fichier va grandement **faciliter** la récupération des colonnes du fichier CSV, ce qui va nous faire gagner beaucoup de temps.
Le fichier `dico.xls` nous sert de table de correspondance pour nous retrouver dans les 118 colonnes du fichier initial. Plutôt que de tout recopier à la main, nous avons utilisé les commandes Linux pour extraire proprement les données.


On va, dans un premier temps, récupérer tous les noms de colonnes et leurs numéros, que l’on va directement mettre dans un fichier `colonne.txt` via cette commande :
```bash
cat parcoursup.csv |head -n 1| tr ';' '\n'|cat -n > colonne.txt
```

Une fois notre fichier intermédiaire `colonnes.txt` généré, la finalisations'est faite très simplement :

Nous avons ouvert **LibreOffice Calc** et fait glisser notre fichier texte directement sur la feuille de données.
Grâce au formatage du terminal, le logiciel a immédiatement séparé les données : la **colonne A** contient les numéros et la **colonne B** contient les noms des colonnes de `parcoursup.csv`.
On rajoute une colonne C dans laquelle on note les types de donnée.
Pour la vérification des données, nous avons simplement consulté le fichier et identifié les types correspondant à chaque colonne selon nous.
Ce qui nous donne trois colonnes dans le document : **A**, **B** et **C**.
Après une rapide vérification de la correspondance des lignes, nous avons enregistré le document au format `.xls`.


Cette méthode nous a permis d'obtenir un fichier `dico.xls` fiable et propre de manière très rapide. Ce fichier va nous aider pour la création de la table `import`.

Voici ce sur quoi nous nous sommes basés :
[Source](https://www.data-bird.co/blog/dictionnaire-de-donnee)

Voici à quoi ressemble notre fichier` dico.xls` :

![dico.xls](img/dico.png)

### Q2. Création de la table `import`

Ici, nous nous sommes appuyés sur notre fichier `dico.xls` pour créer la table import et répondre à la demande en utilisant les types les plus restrictifs possible.
Voici notre script pour créer notre table import :
```sql
DROP TABLE IF EXISTS import;

CREATE TABLE import (
    n1 int, n2 text, n3 char(8), n4 text, n5 char(3),
    n6 text, n7 text, n8 text, n9 text, n10 text,
    n11 text, n12 text, n13 text, n14 text, n15 text,
    n16 text, n17 text, n18 int, n19 int, n20 int,
    n21 int, n22 int, n23 int, n24 int, n25 int,
    n26 int, n27 int, n28 int, n29 int, n30 int,
    n31 int, n32 int, n33 int, n34 int, n35 int,
    n36 int, n37 int, n38 int, n39 int, n40 int,
    n41 int, n42 int, n43 int, n44 int, n45 int,
    n46 int, n47 int, n48 int, n49 int, n50 int,
    n51 int, n52 int, n53 int, n54 int, n55 int,
    n56 int, n57 int, n58 int, n59 int, n60 int,
    n61 int, n62 int, n63 int, n64 int, n65 int,
    n66 int, n67 int, n68 int, n69 int, n70 int,
    n71 int, n72 int, n73 float, n74 float, n75 float,
    n76 float, n77 float, n78 float, n79 float, n80 float,
    n81 float, n82 float, n83 float, n84 float, n85 float,
    n86 float, n87 float, n88 float, n89 float, n90 float,
    n91 float, n92 float, n93 float, n94 float, n95 float,
    n96  float, n97  float, n98  float, n99  float, n100  float,
    n101 text, n102 text, n103 text, n104 text, n105 text,
    n106 text, n107 text, n108 text, n109 text, n110 int,
    n111 text, n112 text, n113 int, n114 int, n115 int,
    n116 text, n117 text, n118 text
);
```

#### Justification du typage :
* **`int`** : Pour les données de comptage (effectifs, capacités, rangs).
* **`char(x)`** : Pour les codes à longueur fixe.
* **`text`** : Pour les libellés textuels à longueur variable
* **`float`** : Pour les pourcentages, afin de conserver la précision décimale pour les calculs statistiques.

Nous avons préféré utiliser des `VARCHAR` plutôt que des `TEXT`, car nous avons souhaité suivre le sujet et adopter les types les plus restrictifs possible.
Nous savons également, grâce à notre légère expérience, qu’il est toujours préférable d’appliquer des restrictions dans une base de données afin d’éviter de laisser une liberté trop excessive aux utilisateurs.
Voici donc pourquoi nous avons effectué ces choix.

Avant d’importer les données, n’oublions pas de supprimer la première ligne du fichier, qui contient les en-têtes de chaque colonne, car cela pourrait poser problème lors de l’importation :
```bash
sed -i '1d' parcoursup.csv
```

### Q4. Remplissement de la table

Passons maintenant à l’importation des données.

Voici la commande à exécuter depuis le serveur psql :
```sql
\copy import FROM 'parcoursup.csv' WITH (DELIMITER ';', NULL '');
```

On peut voir apparaître le message suivant :
```bash
COPY 14252
```

Nos lignes ont bien été importées ! Si nous souhaitons vérifier plus précisément, il suffit de regarder la table import :

```sql
SELECT * FROM import;
```

On peut constater que nos données sont bien présentes, même si elles apparaissent un peu en désordre, mais elles sont bel et bien importées.

#### NOTE
Lors de notre première tentative, nous avons utilisé la commande  suivante présente dans l'un des TP:
```sql
\copy import FROM 'parcoursup.csv' DELIMITER ';'
```
#### Explication du problème
Le fichier `parcoursup.csv` contient de nombreuses **valeurs vides**, matérialisées par des délimiteurs successifs (`;;`). 

* **Comportement par défaut :** PostgreSQL interprète une absence de caractères entre deux délimiteurs comme une **chaîne de caractères vide** (`''`).
* **Conflit de type :**Étant donné que nous avons défini certaines colonnes avec des types comme `int` ou `float`, cela pose un conflit de type, car ces types ne peuvent pas accepter de valeurs vides.
* **Conséquence :** L'importation s'arrête immédiatement pour protéger l'intégrité des données.

#### Solution technique
Pour remédier à cela, nous avons utilisé l'option `NULL` de la commande `COPY`. Cette option permet de définir explicitement quelle chaîne de caractères doit être convertie en valeur `NULL`.

### Q5. Quelques requêtes

#### (a) Combien il y a de formations gérés par ParcourSup ?

Voici notre requête :
```sql
SELECT COUNT(*) FROM import;
```

**Résultat obtenu :** `14252`

Ce résultat est parfaitement cohérent avec notre analyse préliminaire du fichier `csv`. Le fichier comptait  **14 252 lignes**. Le fait d'obtenir le même nombre en base de données confirme que l'intégralité des enregistrements a été importée sans aucune perte ni rejet.

#### (b) Combien il y a d’établissements gérés par ParcourSup ?

Ici, il faut faire attention, car il y a évidemment plusieurs formations au sein d’un même établissement. Nous allons donc concevoir notre approche en tenant compte de cela.

Voici notre requête :
```sql
SELECT COUNT(DISTINCT n3) from import;
```

Comme on l’avait dit, ce qui identifie un établissement est son **UAI**, ici notre `n3`. On va donc compter sans doublons tous nos UAI, ce qui nous donnera logiquement le nombre d’établissements gérés par Parcoursup, ou en tout cas présents sur la plateforme.

**Résultat obtenu :** `4058`

#### (c) Combien il y a de formations pour l’université de Lille ?

Ici, on va simplement faire une restriction pour ne traiter que ce qui concerne l’IUT de Lille.
La colonne concernée est la `n4`, donc c’est sur celle-ci que nous allons nous concentrer :

```sql
SELECT COUNT(*) FROM import WHERE n4 LIKE '%Université%Lille%';
```

**Résultat obtenu :** `146`

Ici, on compte le nombre de formations proposées par l’Université de Lille. Il suffit d’utiliser la clause **LIKE** avec `%Université%Lille%` afin de filtrer les résultats et obtenir uniquement ceux correspondant à notre université.

Après avoir examiné les résultats sur le site de Parcoursup, on en conclut que le chiffre est cohérent.
On additionne toutes les formations des différents sites de l’université de Lille : **3** + **3** + **6** + **10** + **124**, ce qui nous donne bien **146**.

#### (d) Combien il y a de formations pour notre site de IUT ?

Dans un premier temps, on va récupérer le site de l’IUT en recherchant précisément notre BUT Informatique. Cela nous facilitera la tâche pour trouver le site pour notre prochaine requête :

```sql
SELECT * FROM import WHERE n9 LIKE '%Villeneuve%Ascq%';
```

Grâce à cette requête, nous connaissons maintenant notre site.


#### (e) Quel est le code du BUT Informatique de l’unversité de Lille ?

Dans un premier temps, nous allons nous focaliser sur la manière de retrouver notre **BUT Informatique**.
Pour cela, rien de plus simple : il suffit de regarder la colonne correspondant à la filière de formation `(n10)`, puis nous allons nous concentrer sur le site de **Villeneuve-d’Ascq** `(n9).`
On sait que l’on cherche le code de la formation grâce à notre fichier `dico.xls`.
On sait que cela correspond à la colonne `n110` :

```sql
SELECT n110 FROM import WHERE n10 LIKE '%BUT%nformatique' AND n9 LIKE '%Villeneuve-%Ascq%';
```

**Résultat obtenu :** `6888`

Grâce à cette requête, on obtient bien le code du BUT Informatique de Lille.
On peut le vérifier en allant directement sur la [fiche de notre BUT](https://dossierappel.parcoursup.fr/Candidats/public/fiches/afficherFicheFormation?g_ta_cod=6888&typeBac=0&originePc=0) et en regardant l’URL : `g_ta_cod=6888` apparaît dans la barre, ce qui confirme que notre résultat est correct.

#### (f) Citez 5 colonnes contenant des valeurs nulles

```sql
SELECT n3, n4, n47, n55, n113 
FROM import 
WHERE n47 IS NULL OR n55 IS NULL OR n113 IS NULL
LIMIT 5;
```

Pour cette requête, nous avons simplement choisi certaines colonnes afin de vérifier la présence de valeurs `NULL`.

Ce test aurait pu être réalisé sur n’importe quelle autre colonne de la table.

---

# 5. Ventilation des données

L'objectif de cette étape est de transformer la table `import`, qui est une table contenant l'ensemble des données brutes et de nombreuses redondances, en un schéma relationnel optimisé respectant ce qui nous est demandé.

### Les choix de structuration
Nous avons décomposé les données selon quatre axes principaux pour garantir l'intégrité et la performance de la base :

1.  **Table (`localisation`)** : 
    * **Justification** : Dans le fichier initial, le nom de la région et du département est répété pour chaque formation. En isolant ces données, nous supprimons des milliers de doublons textuels.

2.  **Table (`etablissement`)** :
    * **Justification** : Un établissement (identifié par son code UAI) peut proposer plusieurs formations. Cette table permet de ne stocker qu'une seule fois le nom et le statut de l'établissement.

3.  **Table (`formation` et `offre`)** :
    * **Justification** : Nous avons séparé les formations et les offres concrètes proposée par un établissement. La table `offre` devient le pivot central de notre schéma.

4.  **Tables (Statistiqueq)** :
    * **Justification** : La table `import` contient plus de 100 colonnes de chiffres. Pour éviter une table géante, nous avons ventilé les statistiques par étapes du processus Parcoursup logique:
        * `stats_demande` : Analyse des vœux .
        * `stats_selection` : Analyse du classement.
        * `stats_admission` : Analyse des admis.
        * `stats_mentions` : Analyse de l'excellence académique.

---

#### Notre choix
Ici, nous avons fait en sorte de ne manquer aucune information cruciale tout en délaissant celles que nous considérions comme inutiles.
Selon nous, notre schéma est le plus logique et le plus complet possible.

---

### Idempotence du script

L’ordre et la création du script ont été faits de manière à ce que le fichier puisse être réexécuté autant de fois que voulu, il continuera de donner le même résultat.

---

## MCD

![Image MCD](img/MCD.png)

Voici le MCD obtenu suite à la ventilation des données. On observe que l’ensemble des tables est interconnecté, garantissant une cohérence et une accessibilité aux données simple et facile.

#### Note

Ici, dans notre **MCD**, nous avons oublié de souligner les clés primaires, qui correspondent au premier champ de chaque table.
Concernant les tables de statistiques, le champ `cod_form` ne doit pas être pris en compte, car il apparaît automatiquement lors du passage du MCD au modèle relationnel.
Ainsi, notre MCD peut prêter à confusion en raison de problèmes techniques rencontrés.

# 6.Une question de taille !

### 6.1 Taille parcoursup.csv

Pour voir la taille en octets de notre fichier `.csv`, on effectue cette commande :
```bash
cat parcoursup.csv|wc -c
```

**Résultat obtenu :** `12879259`
C’est un nombre assez conséquent, mais plutôt logique au vu du nombre faramineux de données que contient le fichier.

### 6.2 Taille table import

Pour obtenir cette information, on peut lister l’entièreté de la taille des tables en termes d’espace grâce à une commande simple de psql.
```bash
\dt+
```
En utilisant la commande `\dt+`, nous accédons à la colonne size, qui indique la taille de chaque table.

Pour la table import, la taille affichée est de **16 MB**. Pour convertir cette valeur en octets, il faut multiplier la valeur par 1024, puis à nouveau par 1024 pour avoir finalement notre nombre d'octets.

**Le calcul est le suivant :** 16 * 1024 * 1024 = **16 777 216 octets**

La taille ici est supérieure à celle du fichier CSV. Nous avons appris que c’est parce que psql ajoute des données en interne, ce qui rend, par effet, le fichier plus lourd.

### 6.3 Taille des tables créeées

Comme précédemment, ici nous allons lister toutes nos tables et leurs tailles respectives puis nous il nous suffira ensuite de les additionner.

**Somme des valeurs:**
440 + 2512 + 136 + 2104 + 984 + 760 + 760 + 656 = **8 352 kB**

**Conversion en octets:**
8 352 × 1024 = **8 552 448 octets**

Le passage à la structure ventilée a permis de réduire significativement la taille des données.
Ici, on peut constater une économie d’espace de près de **50 %** grâce à la suppression des redondances, ce qui nous permet de travailler de manière plus fluide et de consommer moins d’énergie lors des requêtes et de nos potentiels calculs.

### 6.4 Somme des tailles des fichiers exportés

Ici, nous allons donc créer un fichier pour chaque table ventilée de notre base de données, ce qui nous donne au total 8 tables et donc 8 fichiers à créer.

Pour exporter nos tables et leurs données en fichiers `CSV`, nous allons simplement effectuer :

```sql
\copy nom_de_la_table TO 'nom_du_fichier.csv'
```

Par exemple, pour notre table **etablissement**, la commande donne :

```sql
\copy etablissement TO 'etablissement.csv'
```

Puis, on répète le processus pour l’entièreté de nos tables.
```sql
\copy localisation TO 'localisation.csv'
\copy etablissement TO 'etablissement.csv'
\copy formation TO 'formation.csv' 
\copy offre TO 'offre.csv' 
\copy stats_demande TO 'stats_demande.csv' 
\copy stats_selection TO 'stats_selection.csv' 
\copy stats_admission TO 'stats_admission.csv' 
\copy stats_mentions TO 'stats_mentions.csv' 
```

À la fin, nous avons tous nos fichiers `CSV` dans un répertoire que nous avons créé à l’occasion pour pouvoir les stocker. À l’intérieur de ce répertoire, nous allons effectuer une commande qui va nous permettre de récupérer le nombre total d’octets des fichiers. Cette commande nous renverra la somme, comme demandé dans la question :
```bash
du -cb *.csv|grep total
```

**Résultat obtenu :** `5 119 054`
On constate que la somme de ces fichiers est nettement inférieure à la taille de la table `import` initiale et du fichier `csv`.

---

# 7. Requêtage

Passons maintenant à quelques requêtes que nous allons effectuer sur la table import.

### RQ1. Calcul et Recalcul
Ici on doit vérifier que la colonne `n56` correspond bien à la somme des effectifs par type de baccalauréat différent.
Voici la requête que nous avons effectuée pour trouver ce résultat :
```sql
SELECT n56,n57+n58+n59 as "total"
FROM import;
```
On obtient un résultat qui paraît cohérent, car on a les mêmes valeurs sur les deux colonnes de droite et de gauche.

### RQ2. Vérification
Ici, pour vérifier notre résultat précédent, nous effectuons une requête afin d’obtenir la somme. Si nos valeurs sont égales sur nos deux colonnes, alors nous saurons que notre requête précédente est la bonne.
```sql
SELECT SUM(n56), SUM(n57+n58+n59) as "total"
FROM import;
```

**Résultat obtenu :** `485250` | `485250`

On obtient bien le même résultat, cela confirme donc notre requête précédente.

### RQ3. Calcul et Recalcul

Ici, nous devons recalculer la colonne n74 à partir de différentes colonnes.
Pour cela, nous avons effectué cette requête :
```sql
SELECT n74,ROUND((n51 * 1.0 / n47 * 100)) AS total
FROM import 
WHERE n47 <> 0;
```

Les résultats semblent cohérents, car on a sur la colonne de gauche les mêmes résultats que sur la colonne de droite.
La similarité des résultats nous fait penser que notre requête est correcte, mais nous allons vérifier cela dans la requête suivante.

### RQ4. Vérification
Dans cette requête, nous allons vérifier la véracité de notre requête précédente.
Pour cela, nous effectuons la requête suivante :
```sql
SELECT COUNT(*)
FROM import
WHERE n47 <> 0 AND n74-(n51 *1.0 / n47 * 100) >= 1;
```
Cette requête comptabilise les erreurs résiduelles et, en affichant un résultat de 0, elle prouve mathématiquement que la formule est parfaitement exacte car aucun écart, même minime, n'existe entre notre calcul et les données.
L’utilisation de `1.0` est obligatoire pour éviter l’erreur de division par zéro, étant donné que `n51`est un entier car il correspond à un effectif et que nous calculons un pourcentage.
**La logique de notre calcul est donc confirmée et validée.**

### RQ5. Calcul et Recalcul
Ici, nous souhaitons faire en sorte d’obtenir, à partir d’autres colonnes, le même résultat que la colonne `n81`.
Pour cela, nous effectuons la requête suivante :
```sql
SELECT n76,ROUND((n53 * 1.0 / n47) * 100 )AS pourcentage
FROM import
WHERE n47 <> 0;
```
On reste sur le même principe que les requêtes précédentes, avec la même base, ce qui rend la tâche plus simple.
On obtient les mêmes résultats à droite et à gauche, ce qui nous semble cohérent pour valider la requête.
Étant donné que l’on a arrondi ici le résultat, cela nous donne déjà un résultat exact grâce à l’arrondi.
Mais si nous n’avions pas arrondi, alors le résultat serait exact à deux décimales près.

### RQ6. Pareil mais ventilées

Ici, nous allons simplement effectuer la même requête, mais sur nos tables ventilées.
Cela nous permettra de vérifier que nos tables contiennent les données nécessaires et qu’elles sont complètes.
```sql
SELECT ROUND((nb_admis_avant_fin * 1.0 / nb_admis_total * 100)) AS total
FROM stats_admission
WHERE nb_admis_total <> 0;
```

Ici, la requête nous donne les mêmes résultats que précédemment, ce qui nous confirme qu’elle est correcte.

Nous avons choisi de n’afficher qu’une seule colonne au lieu de deux comme dans la requête précédente, car nous avons pensé qu’il était inutile d’afficher à nouveau la colonne `n76`, étant donné qu’elle n’est pas présente dans nos tables ventilées, car il s’agit d’une colonne calculée.

Tout ce qui peut être calculé n’a pas sa place dans une table, évidemment.

### RQ7. Calcul et Recalcul

On continue en suivant la même logique que pour les requêtes précédentes. Voici notre requête pour effectuer le recalcul de la `n81` :

```sql
SELECT n81,ROUND((n55 * 1.0 / n56) * 100 )AS total
FROM import
WHERE n56 <> 0;
```

On obtient bien les mêmes résultats sur les deux colonnes, ce qui valide notre requête. Nous avons bien réussi à effectuer le recalcul de la n81.

### RQ8. Pareil mais ventilées

Encore une fois, la même logique :
```sql
SELECT ROUND((nb_admis_boursiers * 1.0 / nb_admis_neoBachelier) * 100 )AS total
FROM stats_admission
WHERE nb_admis_neoBachelier <> 0;
```

On obtient bien les mêmes valeurs que précédemment, donc tout est bon !

#### Note
Nous avons finalement compris l’utilité de ces requêtes. Elles nous permettent de mieux appréhender la manière de construire des tables ventilées à partir de la table d’import.
Ces requêtes ont pour objectif de nous familiariser avec les différents calculs nécessaires à la structuration de ces tables, et de mettre en évidence l’importance des traitements de données dans leur conception.

Elles constituent également un outil de vérification. En cas d’erreur ou d’incohérence dans la conception des tables ventilées, elles nous aident à nous orienter et à identifier les problèmes.

Même si, à première vue, la table ou le dictionnaire peuvent paraître lourds en données et en informations, nous estimons qu’en réalité seule une partie est réellement exploitable et utile.

Il suffit de comprendre comment travailler une base de données pour identifier les informations pertinentes et les exploiter efficacement.

---

#### FIN

Voici donc la fin de notre rapport, qui marque la conclusion de notre travail.

Ce projet nous a permis d’apprendre à gérer une grande quantité de données, à mieux appréhender ces systèmes d’information, et à nous organiser afin de rendre le travail plus simple et plus efficace.

Selon nous, la partie la plus difficile a été la conception des tables ventilées. Il est en effet complexe de savoir vers quelle direction s’orienter sans expérience préalable. Cependant, après de longues discussions, nous avons abouti à un MCD que nous jugeons satisfaisant.

Nous sommes satisfaits de notre travail et estimons avoir répondu aux exigences demandées.
*Fin*
