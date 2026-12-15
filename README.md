```
   _._
 o|- -|o This file is licensed under CC BY-NC-SA 4.0 international license.
  ( l )  To view a copy of this license, visit http://creativecommons.org/licenses/by-nc-sa/4.0/
    =    Author: jean-marc "jihem" quere 2026
```

[![popcorn](popcorn.png)](https://lipunila.sonaliwan.fr)
# ◆ Popcorn

Suite bureautique intégrée écrite en **Lexis+**, dans l'esprit de Works (abandonné en 2009) : un **traitement de texte**, un **tableur**, une **base de données** et un **calendrier**, réunis par un lanceur de tâches, enregistrant au format **OpenDocument** (ISO/IEC 26300) et **iCalendar**.

```sh
wdlexisrt popcorn/principal.prg [document.odt | classeur.ods | base.ods | agenda.ics …]
```

Les documents vont par défaut dans `~/Popcorn/Documents` ; les réglages et le calendrier dans `~/Popcorn`.

## En une minute

| Raccourci | Action |
|:--|:--|
| Cmd+K | palette : toutes les commandes et les documents récents |
| Cmd+1 … Cmd+5 | Accueil, Traitement de texte, Tableur, Base de données, Calendrier |
| Cmd+N · Cmd+O · Cmd+S · Cmd+P | nouveau · ouvrir · enregistrer · imprimer (PDF) |
| Cmd+Z · Cmd+Y | annuler · rétablir |
| Cmd+B · Cmd+I · Cmd+U | gras · italique · souligné |
| Cmd+F · Cmd+H | rechercher · remplacer |
| F2 · F9 · Cmd+D · Cmd+R | tableur : modifier la cellule · recalculer · recopier vers le bas / la droite |

Sur Windows et Linux, Cmd correspond à Ctrl.

## Les quatre programmes

### ◆ Accueil — le lanceur de tâches
- **Modèles** prêts à remplir (données fictives) : lettre, télécopie, CV, note de service, rapport, bulletin sur deux colonnes ; budget familial, facture, tableau d'amortissement, suivi des dépenses, relevé de notes ; carnet d'adresses, inventaire du domicile, collection, recettes.
- **Historique** des documents (filtrable), **Projets** (tâches, échéances inscrites au calendrier, documents liés), **Aujourd'hui** (rendez-vous des sept prochains jours, tâches en cours, prochain jour férié).

![](captures/01.png)

### ¶ Traitement de texte
- Édition WYSIWYG page par page (zoom, largeur de page, page entière), marques de mise en forme ; on tape directement dans la page (accents, touches mortes et méthodes de saisie du système, collage Cmd+V du presse-papiers).
- Caractères : police, taille, gras, italique, souligné, barré, majuscules, exposant, indice, couleur, surlignage, casse.
- Paragraphes : alignements (dont justifié), retraits, retrait de première ligne et suspendu, espacements, interligne, lignes solidaires, bordure et trame ; puces et numérotation (6 niveaux, puces et formats au choix).
- Styles (Normal, Titre, Sous-titre, Titre 1 à 3, Citation, Code, Légende, Adresse…), modification et création de styles ; style standard en Poppins Light 12, titres en Poppins Medium et Bold, citation en Lora italique.
- Polices : toutes celles du dossier `ttf` (la liste se construit d'après son contenu) ; ligatures standard (fi, fl, ffi…) à l'écran et dans le PDF, crénage à l'écran, quand la police les comporte.
- Mise en page : formats A3, A4, A5, B5, Lettre US, Légal US, enveloppes DL et C5 ; portrait / paysage ; marges ; 1 à 4 colonnes ; en-tête et pied de page avec champs (page, pages, date, heure, titre, fichier, auteur), première page différente, numéro de départ.
- Insertions : saut de page, numéros de page, date et heure (texte ou champ), caractères spéciaux, notes de bas de page, liens hypertextes, images PNG / JPEG, tableaux (éditeur de cellules), lignes horizontales, plage du tableur, graphique du tableur.
- **Orthographe** (dictionnaire Remède, voir plus bas) : mots inconnus soulignés d'un trait ondulé rouge au fil de la frappe ; clic droit sur un mot souligné pour choisir une proposition, l'ignorer ou l'ajouter au dictionnaire personnel ; *Outils > Orthographe…* (F7) pour passer les fautes en revue (Remplacer, Tout remplacer, Ignorer, Tout ignorer, Ajouter au dictionnaire).
- Outils : rechercher / remplacer (casse, mot entier), atteindre une page, statistiques, **vérification et correction de la typographie française** (espaces insécables, guillemets, apostrophes), **publipostage** (champs de fusion de la base ouverte, aperçu, fusion vers PDF), **enveloppes**, **étiquettes** (planches Avery L7160, L7162, L7163, L7165, L7651).
- Fichiers : `.odt` et modèles `.ott` (lecture, écriture) ; export `.txt`, `.md`, `.html`, `.pdf` (signets d'après les titres) ; lecture `.txt`, `.md`, `.html`.

![](captures/02.png)

### ▦ Tableur
- Formules en français (`=SOMME(A1:A9;B2)`, `=SI(…;…;…)`), références relatives et absolues (`$A$1`), autres feuilles (`Feuille2!B3`), plages nommées, **120 fonctions** (mathématiques, statistiques, logiques, texte, dates, recherche, finances : VPM, VA, VC, NPM, TAUX, VAN, TRI, AMORLIN…), détection des références circulaires, codes d'erreur (#DIV/0!, #VALEUR!, #RÉF!, #NOM?, #N/A).
- Formats : standard, nombre, monétaire, pourcentage, scientifique, fraction, dates (courte, longue, mois et année, ISO), heures, texte ; décimales, milliers, négatifs en rouge ; police, alignement, bordures, trame ; mise en forme automatique.
- Édition : copier / couper / coller (formules ajustées), collage spécial (valeurs), collage de données tabulées d'autres applications, recopie, remplissage en série (nombres, jours, jours ouvrés, semaines, mois, années, noms de jours et de mois), somme automatique, insertion / suppression de lignes et colonnes, largeurs et hauteurs à la souris, ajustement au contenu.
- Tri sur trois clés, rechercher / remplacer, atteindre, volets figés, quadrillage, affichage des formules, feuilles multiples, calcul instantané de la sélection dans la barre d'état.
- **Graphiques** : colonnes, colonnes empilées, barres, lignes, aires, secteurs, anneau, nuage de points, radar ; titres, axes, légende, étiquettes ; export PNG et PDF, copie dans le traitement de texte.
- Fichiers : `.ods` et modèles `.ots` (formules traduites en OpenFormula), `.csv` ; impression et export PDF (mise en page, en-tête, pied, ajustement à la largeur).

![](captures/03.png)

### ☰ Base de données
- Vues **Liste** (saisie directe dans la grille), **Formulaire** (fiche par fiche), **État**, **Champs**.
- Types de champs : texte, nombre, monétaire, date, heure, oui/non, choix (liste de valeurs), numéro automatique, note.
- Recherche instantanée dans tous les champs, tri sur trois clés, **filtres** enregistrés (jusqu'à cinq critères reliés par ET / OU), marquage des fiches.
- **États** : choix des champs, tri, regroupement, totaux (somme, moyenne, minimum, maximum, nombre), export PDF.
- Liens avec les autres programmes : étiquettes, publipostage, anniversaires du carnet d'adresses dans le calendrier, copie vers le tableur.
- Fichiers : la base est un **classeur OpenDocument** (`.ods`) avec une feuille « Données » et une feuille « Champs » — lisible par tout tableur ; import et export CSV.

![](captures/04.png)

### ◷ Calendrier
- Vues Jour, Semaine (chevauchements côte à côte, ligne de l'heure actuelle) et Mois ; au clavier après un clic dans l'agenda : flèches (jour, semaine), Page préc. / suiv., T (aujourd'hui), 1 / 2 / 3 (vues), Entrée (nouveau rendez-vous).
- Rendez-vous horaires ou sur des journées entières (plusieurs jours), lieu, notes, huit catégories colorées.
- Répétitions quotidiennes, hebdomadaires, toutes les deux semaines, mensuelles et annuelles, avec date de fin ; suppression d'une seule occurrence.
- Rappels, jours fériés français (Pâques, Ascension, Pentecôte calculés), anniversaires de la base ouverte, recherche, impression de la vue et de l'agenda en PDF.
- Fichiers : stockage natif en **iCalendar** (RFC 5545) ; import et export `.ics`.

![](captures/05.png)

## Fichiers

- `principal.prg` : fenêtre, lanceur, espaces, menus, raccourcis ; `accueil.prg` : lanceur de tâches et projets.
- `commun.prg`, `interface.prg`, `odf.prg` : outils communs, formulaires et palette, paquets OpenDocument et XML.
- `texte_*.prg` (modèle, mise en page, édition, commandes, ODT), `tableur*.prg` (grille, moteur de calcul, commandes, graphiques, ODS), `base.prg`, `calendrier.prg`.
- `texte_ortho.prg` : orthographe ; `lib/remede.lxb` : [b]ibliothèque Lexis+](https://github.com/lipunila-sonaliwan-fr/lexis.lib.remedelexis) du dictionnaire [Remède](https://remede.camarm.fr) (fiches et correcteur).
- `exemples/` : documents produits par Popcorn (lettre, rapport, CV, budget, facture, relevé de notes, carnet d'adresses, inventaire, calendrier) ; toutes les données sont fictives.

## Limites connues

- **Polices** : les familles proposées sont celles du dossier `ttf` de wdlexis+ (livrées : Poppins, Poppins Light, Poppins Medium, Lora, DejaVu Sans Mono, JuliaMono, Go Noto Europe Americas) ; une police ajoutée à ce dossier apparaît au démarrage suivant. Seules les polices à contours TrueType (`.ttf`, ou `.otf` à table `glyf`) sont retenues, car le PDF les incorpore ; préférer les fichiers statiques aux polices variables (seule l'instance par défaut d'une police variable est utilisée). Une police absente d'un fichier ouvert est remplacée par l'équivalent de mêmes chasses s'il est installé (Calibri → Carlito, Cambria → Caladea, Times New Roman → Liberation Serif, Arial → Liberation Sans), sinon par la famille la plus proche. Les styles nommés de Popcorn (Normal, Titre 1…) sont ceux de l'application : un document enregistré avec une version précédente (Normal en Lora 11) s'ouvre donc en Poppins Light 12, la mise en forme directe étant conservée. Les ligatures contextuelles (`calt`) et facultatives (`dlig`) ne sont pas appliquées dans le PDF.

![](captures/orthographe.png)

- **Orthographe** : la vérification utilise la bibliothèque `lib/remede.lxb` et la base **Remède** `remede1.4.db` (845 318 entrées issues du Wiktionnaire, ≈ 720 Mo, non fournie avec Popcorn). La base est cherchée dans le dossier de Popcorn (ou son dossier `lib`), dans la variable d'environnement `REMEDE_DB` et dans le dossier des réglages de Popcorn ; sinon *Outils > Orthographe…* la demande, et *Outils > Choisir le dictionnaire Remède…* permet d'en changer. À la première vérification, un index (≈ 110 Mo, environ 30 s) est construit à côté de la base, ou dans le dossier des réglages si celui de la base est en lecture seule ; ensuite le soulignement est automatique (*Outils > Souligner les fautes d'orthographe* pour l'activer ou le désactiver). C'est un correcteur **lexical** : il signale les mots absents du dictionnaire, mais ni la grammaire ni les accords (« les enfant »), ni les homophones (« une foi »). Les paragraphes de style Code, les champs, les appels de note, les adresses web et courriels et les noms de fichier ou de domaine ne sont pas vérifiés, pas plus que le texte des cellules de tableau. Les mots ajoutés au dictionnaire personnel sont gardés dans les réglages (*Outils > Dictionnaire personnel…*) ; « Tout ignorer » vaut jusqu'à la fermeture de Popcorn. Pas de dictionnaire des synonymes dans l'interface (la bibliothèque fournit pourtant les fiches, synonymes compris).
- **Formats Microsoft** : les fichiers `.wps`, `.wks`, `.wdb`, `.doc`, `.docx`, `.xls`, `.xlsx` ne sont pas lus ; LibreOffice les convertit en OpenDocument. Le format `.odb` (bases HSQLDB / Firebird de LibreOffice Base) n'est pas pris en charge : la base de Popcorn est un classeur `.ods`.
- **Texte** : les cellules de tableau contiennent du texte simple ; les images sont placées entre les paragraphes (pas d'habillage) ; pas de suivi des modifications, de commentaires, de césure ni de saut de colonne ; les notes sont numérotées dans l'ordre de leur création ; le presse-papiers échange du texte brut avec les autres applications (la mise en forme est conservée à l'intérieur de Popcorn).
- **Tableur** : pas de références à des colonnes entières (`A:A`), de formules matricielles ni de mise en forme conditionnelle ; les graphiques, volets figés et réglages d'impression sont rangés dans une partie annexe du fichier `.ods` (`Popcorn/feuilles.json`) : les données et formules restent lisibles partout, mais LibreOffice n'affiche pas ces graphiques et les retire s'il réenregistre le fichier.
- **Calendrier** : les fuseaux horaires (`TZID`) sont ignorés, les heures UTC converties approximativement à l'heure de Paris ; les rappels ne s'affichent que si Popcorn est ouvert ; les règles de répétition avancées (`BYDAY`, `BYMONTHDAY`…) ne sont pas interprétées.
- **Clavier** : la saisie directe dans la page du traitement de texte et la navigation au clavier dans l'agenda reposent sur le mode « clavier » de la toile (`ui.toile{clavier = vrai}`, `toile:frappes()`) et sur `interface.pressepapiers` : il faut une version de wdlexis+ qui les comporte (postérieure à 2.2.6) ; avec une version plus ancienne, le texte tapé n'est pas reçu.
- **Impression** : Popcorn produit un PDF fidèle et l'ouvre dans le lecteur du système, qui imprime.
- Essais avec LibreOffice 24.2 : documents et classeurs produits par Popcorn, ouverts, convertis et réenregistrés par LibreOffice puis relus par Popcorn.
- Essais réalisés avec Microsoft Word 16.115.3 : documents et classeurs produits par Popcorn, ouverts, convertis et réenregistrés par Word puis relus ensuite par Popcorn.

## IMPORTANT
Le langage de programmation utilisé pour réaliser cette application est **Lexis+** (disponible pour Linux, macOS et Windows). Vous devez installer l'environnement de développement intégré (EDI / IDE) **[wdlexis+](https://github.com/lipunila-sonaliwan-fr/nim.wdlexis)** disponible sur GitHub pour pouvoir (re)compiler. Le dépôt de **wdlexis** comporte des versions prête à installer dans la section **[Releases](https://github.com/lipunila-sonaliwan-fr/nim.wdlexis/releases)**. La version minimale requise est **wdlexis+ (complet) postérieure à la v2.2.8** (mode clavier de la toile et presse-papiers `interface.pressepapiers`).

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
