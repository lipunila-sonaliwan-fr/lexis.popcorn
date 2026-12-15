&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn : suite bureautique intégrée écrite en Lexis+ — traitement de texte, tableur,
&& base de données et calendrier, au format OpenDocument (ISO/IEC 26300).
&&
&&   wdlexisrt principal.prg [document.odt | classeur.ods | base.ods | agenda.ics …]
&&
&& Fichiers (le runtime les charge tous) :
&&   principal.prg      fenêtre, lanceur de tâches, espaces, menus, raccourcis
&&   commun.prg         dates, nombres à la française, réglages, historique
&&   interface.prg      boutons, formulaires, commandes, menus, palette (Cmd+K)
&&   odf.prg            XML, paquets OpenDocument (zip, manifeste, méta-données)
&&   texte_*.prg        traitement de texte (modèle, mise en page, édition, commandes, ODT,
&&                      orthographe avec lib/remede.lxb et le dictionnaire Remède)
&&   tableur*.prg       tableur (feuilles, formules, graphiques, ODS)
&&   base*.prg          base de données (liste, formulaire, filtres, états, ODS)
&&   calendrier.prg     calendrier (jour, semaine, mois, rappels, iCalendar)
ui = paquet("interface")
pub = paquet("publication")

REG = LIRE_REGLAGES()
UIW = {cache = {}}
APP = {espace = "accueil", commandes = {}}
TXW = {}
TXS = {}
TBW = {}
TBS = {}
BDW = {}
BDS = {}
CLW = {}
CLD = {}
ORTHO = {etat = "ferme", fautes = {}, ignores = {}}

fen = ui.fenetre{titre = "Popcorn", largeur = 1400, hauteur = 900, disposition = "bordure", sombre = REG.sombre, densite = "compacte", etat = REG.etat_fenetre ou "normale"}
fen.marge = 0
fen.espacement = 0
fen.surfermeture = @FERMETURE
fen.surtouchebas = @TOUCHE_FENETRE
si fichier.existe(fichier.joindre(systeme.dossierprogramme(), "popcorn.png"))
  ui.icone(fichier.joindre(systeme.dossierprogramme(), "popcorn.png"))
finsi

&& registre des commandes, puis une barre de menus par programme
COMMANDES_GENERALES()
TX_COMMANDES()
TB_COMMANDES()
BD_COMMANDES()
CL_COMMANDES()
CONSTRUIRE_MENUS(fen)

&& en-tête : marque · programmes · palette · thème
tete = fen:ajouter(ui.rangee())
tete.ancrage = "haut"
tete.marge = 4
tete.espacement = 2
marque = tete:ajouter(ui.etiquette("◆ Popcorn"))
marque.couleur = "#A5B4FC"
marque.largeurfixe = 84
UIW.boutons = {}
pour chaque e dans ESPACES()
  locale b = tete:ajouter(ui.bouton(e.libelle, {plat = vrai}))
  b.infobulle = e.aide + " (" + e.raccourci + ")"
  b.surclic = e.proc
  UIW.boutons[e.id] = b
suivant
ressort = tete:ajouter(ui.etiquette(""))
ressort.poids = 1
ICONE(tete, "ouvrir", "Ouvrir", "Ouvrir un document Popcorn ou OpenDocument (Cmd+O)", @CMD_OUVRIR)
ICONE(tete, "k-command", "Palette de commandes", "Toutes les commandes et les documents récents (Cmd+K)", @PALETTE)
UIW.theme = ICONE(tete, sisinon(REG.sombre, "k-sun", "k-moon"), "Thème", "Thème clair / sombre", @THEME_BASCULER)

&& barre d'état
pied = fen:ajouter(ui.rangee())
pied.ancrage = "bas"
pied.marge = 2
pied.espacement = 14
pied.hauteurfixe = 22
pied.fond = sisinon(REG.sombre, "#0B1020", "#E2E8F0")
UIW.etat = pied:ajouter(ui.etiquette("Prêt"))
UIW.etat.poids = 1
UIW.etat.couleur = "#94A3B8"
UIW.info = pied:ajouter(ui.etiquette(""))
UIW.info.couleur = "#64748B"
UIW.heure = pied:ajouter(ui.etiquette(""))
UIW.heure.couleur = "#64748B"

&& programmes
UIW.centre = fen:ajouter(ui.onglets())
UIW.centre.ancrage = "centre"
UIW.centre.surchangement = @CENTRE_CHANGE
UIW.pages = {}
pour chaque e dans ESPACES()
  UIW.pages[majuscule(e.id)] = UIW.centre:ajouterpage(e.onglet, "bordure")
suivant
CONSTRUIRE_ACCUEIL(UIW.pages.accueil)
TX_CONSTRUIRE(UIW.pages.texte)
TB_CONSTRUIRE(UIW.pages.tableur)
BD_CONSTRUIRE(UIW.pages.base)
CL_CONSTRUIRE(UIW.pages.calendrier)

&& documents de départ
TX_OUVRIR_DOC(TX_NOUVEAU("Document 1"))
TXS.compteur = 1
TB_OUVRIR_CLASSEUR(TB_NOUVEAU("Classeur 1"))
TBS.compteur = 1
CL_CHARGER()
BD_INITIALISER()

&& fichiers passés en argument
pour chaque a dans systeme.args
  si a <> nul et a <> "" et fichier.existe(a) et GENRE_DE_FICHIER(a) <> nul et EXTENSION(a) <> "prg"
    OUVRIR_FICHIER(a)
  finsi
suivant
si APP.espace = "accueil"
  OUVRIR_ESPACE(REG.espace ou "accueil")
finsi
ACCUEIL_RAFRAICHIR()
ui.minuterie(30000, @TIC, vrai)
ui.minuterie(400, @DEMARRAGE, faux)
ui.executer()

&& ------------------------------------------------------------------ espaces (programmes)

fonction ESPACES()
retourner {{id = "accueil", libelle = "Accueil", onglet = "◆ Accueil", aide = "Lanceur de tâches : modèles, programmes, projets, historique", raccourci = "Cmd+1", proc = @ESP_ACCUEIL}, ;
           {id = "texte", libelle = "¶ Texte", onglet = "¶ Traitement de texte", aide = "Traitement de texte (OpenDocument .odt)", raccourci = "Cmd+2", proc = @ESP_TEXTE}, ;
           {id = "tableur", libelle = "▦ Tableur", onglet = "▦ Tableur", aide = "Tableur et graphiques (OpenDocument .ods)", raccourci = "Cmd+3", proc = @ESP_TABLEUR}, ;
           {id = "base", libelle = "☰ Base", onglet = "☰ Base de données", aide = "Base de données : liste, formulaire, filtres, états", raccourci = "Cmd+4", proc = @ESP_BASE}, ;
           {id = "calendrier", libelle = "◷ Calendrier", onglet = "◷ Calendrier", aide = "Calendrier : rendez-vous, anniversaires, rappels (iCalendar .ics)", raccourci = "Cmd+5", proc = @ESP_CALENDRIER}}

procedure ESP_ACCUEIL(ev)
  OUVRIR_ESPACE("accueil")
retourner
procedure ESP_TEXTE(ev)
  OUVRIR_ESPACE("texte")
retourner
procedure ESP_TABLEUR(ev)
  OUVRIR_ESPACE("tableur")
retourner
procedure ESP_BASE(ev)
  OUVRIR_ESPACE("base")
retourner
procedure ESP_CALENDRIER(ev)
  OUVRIR_ESPACE("calendrier")
retourner

fonction INDEX_ESPACE(id)
  locale l = ESPACES()
  pour i = 1 a #l
    si l[i].id = id
      retourner i
    finsi
  suivant
retourner 1

procedure OUVRIR_ESPACE(id)
  APP.espace = id
  REG.espace = id
  si nombre(UIW.centre.valeur) <> INDEX_ESPACE(id)
    UIW.centre.valeur = INDEX_ESPACE(id)
  finsi
  pour chaque e dans ESPACES()
    locale b = UIW.boutons[e.id]
    si e.id = id
      b.couleur = "#A5B4FC"
      b.libelle = "● " + e.libelle
    sinon
      b.couleur = "#94A3B8"
      b.libelle = e.libelle
    finsi
  suivant
  pour chaque k, mb dans APP.barres
    mb.visible = faux
  suivant
  APP.barres[id].visible = vrai
  faire cas
  cas id = "accueil"
    ACCUEIL_RAFRAICHIR()
  cas id = "texte"
    TX_AFFICHER()
    TX_UI_ETAT()
    TXW.toile:focus()
  cas id = "tableur"
    TB_AFFICHER()
    TB_UI_ETAT()
    TBW.saisie:focus()
  cas id = "base"
    BD_RAFRAICHIR()
  cas id = "calendrier"
    CL_AFFICHER()
    CLW.toile:focus()
  fincas
  TITRE_FENETRE()
retourner

procedure CENTRE_CHANGE(ev)
  locale i = nombre(UIW.centre.valeur)
  locale e = ESPACES()[i]
  si e <> nul et e.id <> APP.espace
    OUVRIR_ESPACE(e.id)
  finsi
retourner

procedure TITRE_FENETRE()
  locale t = "Popcorn"
  faire cas
  cas APP.espace = "texte" et TXS.doc <> nul
    t = TXS.doc.titre + sisinon(TXS.doc.modifie, " •", "") + " — Popcorn Texte"
  cas APP.espace = "tableur" et TBS.cl <> nul
    t = TBS.cl.titre + sisinon(TBS.cl.modifie, " •", "") + " — Popcorn Tableur"
  cas APP.espace = "base" et BDS.base <> nul
    t = BDS.base.titre + sisinon(BDS.base.modifie, " •", "") + " — Popcorn Base de données"
  cas APP.espace = "calendrier"
    t = "Calendrier — Popcorn"
  fincas
  fen.titre = t
retourner

&& ------------------------------------------------------------------ ouverture de fichiers

procedure CMD_OUVRIR(ev)
  locale f = ui.ouvrirfichier{titre = "Ouvrir un document", dossier = DOSSIER_DOCUMENTS(), filtre = "Documents Popcorn et OpenDocument|*.odt;*.ott;*.ods;*.ots;*.ics;*.csv;*.txt;*.md;*.html|Texte|*.odt;*.ott;*.txt;*.md;*.html|Classeur|*.ods;*.ots;*.csv|Base de données|*.ods;*.csv|Calendrier|*.ics"}
  fen:premierplan()
  si f <> nul
    OUVRIR_FICHIER(f)
  finsi
retourner

procedure OUVRIR_FICHIER(f)
  essayer
    locale g = GENRE_DE_FICHIER(f)
    && une base de données Popcorn est un classeur ODS marqué « base »
    si g = "tableur" et EXTENSION(f) = "ods" et BD_EST_BASE(f)
      g = "base"
    finsi
    faire cas
    cas g = "texte"
      TX_OUVRIR_CHEMIN(f)
    cas g = "tableur"
      TB_OUVRIR_CHEMIN(f)
    cas g = "base"
      BD_OUVRIR_CHEMIN(f)
    cas g = "calendrier"
      CL_IMPORTER_ICS(f)
    cas EXTENSION(f) = "odb"
      ui.alerte("Les bases LibreOffice Base (.odb) ne sont pas prises en charge : exportez la table en .ods ou .csv, puis ouvrez-la dans Popcorn.", "information", "Popcorn")
    autrement
      ui.alerte("Format non reconnu : " + fichier.nom(f), "attention", "Popcorn")
    fincas
  capturer e
    ui.alerte("Ouverture impossible de « " + fichier.nom(f) + " » :" + car(10) + chaine(e), "stop", "Popcorn")
  finessayer
retourner

&& ------------------------------------------------------------------ clavier, thème, minuterie

procedure TOUCHE_FENETRE(ev)
  && la fenêtre reçoit aussi les touches des contrôles (elles remontent) : raccourcis communs
  TOUCHE_GLOBALE(ev)
retourner

procedure TOUCHE_GLOBALE(ev)
  locale m = MODS(ev)
  locale t = ev.touche
  && une même frappe peut remonter du contrôle à la fenêtre : on ne la traite qu'une fois
  locale h = systeme.horloge()
  si APP.derniere_touche = t et h - (APP.derniere_heure ou 0) < 0.05
    retourner
  finsi
  APP.derniere_touche = t
  APP.derniere_heure = h
  locale K = TOUCHES()
  si m.cmd
    faire cas
    cas t = 107
      PALETTE(nul)
    cas t >= 49 et t <= 53
      OUVRIR_ESPACE(ESPACES()[t - 48].id)
    cas t = 111 et APP.espace <> "texte" et APP.espace <> "tableur"
      CMD_OUVRIR(nul)
    cas t = 115 et APP.espace = "base"
      BD_CMD_ENREGISTRER(nul)
    cas t = 112 et APP.espace = "base"
      BD_CMD_IMPRIMER(nul)
    cas t = 110 et APP.espace = "base"
      BD_CMD_AJOUTER(nul)
    cas t = 102 et APP.espace = "base"
      BDW.recherche:focus()
    cas t = 110 et APP.espace = "calendrier"
      CL_CMD_NOUVEAU(nul)
    cas t = 112 et APP.espace = "calendrier"
      CL_CMD_IMPRIMER(nul)
    cas t = 102 et APP.espace = "calendrier"
      CLW.recherche:focus()
    cas t = 113
      CMD_QUITTER(nul)
    fincas
    retourner
  finsi
  si t = K.f1
    CMD_AIDE(nul)
  finsi
retourner

procedure THEME_BASCULER(ev)
  REG.sombre = non REG.sombre
  fen:fixertheme("natif", REG.sombre, "compacte")
  pied.fond = sisinon(REG.sombre, "#0B1020", "#E2E8F0")
  ECRIRE_REGLAGES()
  si APP.espace = "texte"
    TX_AFFICHER()
  sinonsi APP.espace = "tableur"
    TB_AFFICHER()
  sinonsi APP.espace = "calendrier"
    CL_AFFICHER()
  finsi
retourner

procedure TIC(ev)
  UIW.heure.valeur = DATE_LONGUE(AUJOURDHUI()) + " · " + gauche(heure(), 5)
  CL_VERIFIER_RAPPELS()
retourner

procedure DEMARRAGE(ev)
  TIC(nul)
  si APP.espace = "texte"
    TX_AFFICHER()
  finsi
retourner

procedure FERMETURE(ev)
  pour chaque d dans TXS.docs ou {}
    si d.modifie
      si ui.confirmer("Le document « " + d.titre + " » a été modifié. L'enregistrer ?", "question")
        TX_ACTIVER(d)
        TX_CMD_ENREGISTRER(nul)
      finsi
    finsi
  suivant
  pour chaque c dans TBS.classeurs ou {}
    si c.modifie
      si ui.confirmer("Le classeur « " + c.titre + " » a été modifié. L'enregistrer ?", "question")
        TB_ACTIVER(c)
        TB_CMD_ENREGISTRER(nul)
      finsi
    finsi
  suivant
  si BDS.base <> nul et BDS.base.modifie
    si ui.confirmer("La base « " + BDS.base.titre + " » a été modifiée. L'enregistrer ?", "question")
      BD_CMD_ENREGISTRER(nul)
    finsi
  finsi
  CL_ENREGISTRER()
  ECRIRE_REGLAGES()
retourner

&& ------------------------------------------------------------------ commandes générales

procedure COMMANDES_GENERALES()
  COMMANDE("g.ouvrir", "Fichier", "Ouvrir…", "accueil", "Cmd+O", @CMD_OUVRIR)
  COMMANDE("g.nvtexte", "Fichier", "Nouveau document de texte", "accueil", "", @TX_CMD_NOUVEAU)
  COMMANDE("g.nvclasseur", "Fichier", "Nouveau classeur", "accueil", "", @TB_CMD_NOUVEAU)
  COMMANDE("g.nvbase", "Fichier", "Nouvelle base de données…", "accueil", "", @BD_CMD_NOUVELLE)
  COMMANDE("g.quitter", "Fichier", "Quitter", "tous", "Cmd+Q", @CMD_QUITTER)
  COMMANDE("g.acc", "Fenêtre", "Accueil (lanceur de tâches)", "tous", "Cmd+1", @ESP_ACCUEIL)
  COMMANDE("g.tx", "Fenêtre", "Traitement de texte", "tous", "Cmd+2", @ESP_TEXTE)
  COMMANDE("g.tb", "Fenêtre", "Tableur", "tous", "Cmd+3", @ESP_TABLEUR)
  COMMANDE("g.bd", "Fenêtre", "Base de données", "tous", "Cmd+4", @ESP_BASE)
  COMMANDE("g.cl", "Fenêtre", "Calendrier", "tous", "Cmd+5", @ESP_CALENDRIER)
  COMMANDE("-", "Fenêtre", "-", "tous", "", nul)
  COMMANDE("g.palette", "Fenêtre", "Palette de commandes", "tous", "Cmd+K", @PALETTE)
  COMMANDE("g.theme", "Fenêtre", "Thème clair / sombre", "tous", "", @THEME_BASCULER)
  COMMANDE("g.reglages", "Outils", "Options de Popcorn...", "tous", "", @CMD_OPTIONS)
  COMMANDE("g.aide", "Aide", "Aide de Popcorn", "tous", "F1", @CMD_AIDE)
  COMMANDE("g.formats", "Aide", "Formats de fichier et compatibilité", "tous", "", @CMD_AIDE_FORMATS)
  COMMANDE("g.apropos", "Aide", "À propos de Popcorn", "tous", "", @CMD_APROPOS)
retourner

procedure CMD_QUITTER(ev)
  FERMETURE(nul)
  systeme.quitter()
retourner

procedure CMD_OPTIONS(ev)
  FORMULAIRE("Options de Popcorn", { ;
    {cle = "auteur", libelle = "Nom de l'auteur", genre = "texte", valeur = REG.auteur ou ""}, ;
    {cle = "dossier", libelle = "Dossier des documents", genre = "texte", valeur = DOSSIER_DOCUMENTS()}, ;
    {cle = "feries", libelle = "Calendrier", genre = "case", texte = "afficher les jours fériés français", valeur = REG.feries <> faux}, ;
    {cle = "rappels", libelle = "Rappels", genre = "case", texte = "afficher les rappels des rendez-vous", valeur = REG.rappels <> faux}, ;
    {cle = "sombre", libelle = "Thème", genre = "case", texte = "sombre", valeur = REG.sombre = vrai} ;
  }, @CMD_OPTIONS_OK, 620, 300)
retourner

procedure CMD_OPTIONS_OK(v)
  REG.auteur = v.auteur
  si rogner(v.dossier ou "") <> ""
    REG.dossier = v.dossier
  finsi
  REG.feries = v.feries
  REG.rappels = v.rappels
  si v.sombre <> REG.sombre
    THEME_BASCULER(nul)
  finsi
  ECRIRE_REGLAGES()
  CL_AFFICHER()
retourner

procedure CMD_APROPOS(ev)
  FENETRE_MARKDOWN("À propos de Popcorn", "# ◆ Popcorn v1.0.2" + car(10) + car(10) +
    "Suite bureautique intégrée de l'univers **Lexis+** dans l'esprit de *Works* :\\" + car(10) +
    "- Traitement de texte\\" + car(10) +
    "- Tableur,\\" + car(10) +
    "- Base de données et\\" + car(10) +
    "- Calendrier." + car(10) + car(10) + ;
    "Formats natifs **OpenDocument** (ISO/IEC 26300) :\\" + car(10) +
    "- `.odt`, `.ods` et `.ics` (calendrier)\\" + car(10) +
    "- Polices : celles du dossier ttf (" + taille(POLICES()) + ")" + car(10) + car(10) +
    "Écrit entièrement en **Lexis+**" + car(10) + car(10) +
    "- Tous droits réservés 2026 - Jean-Marc QUÉRÉ\\" + car(10) +
    "- ⛶ https://sonaliwan.fr  ✉ metalab (at) sonaliwan.fr\\" + car(10) +
    "- SIRET 13033319800013" + car(10), 560, 380)
retourner

procedure CMD_AIDE(ev)
  locale f = fichier.joindre(systeme.dossierprogramme(), "README.md")
  si fichier.existe(f)
    FENETRE_MARKDOWN("Aide de Popcorn", fichier.lire(f), 860, 720)
  sinon
    CMD_APROPOS(nul)
  finsi
retourner

procedure CMD_AIDE_FORMATS(ev)
  FENETRE_MARKDOWN("Formats de fichier", "## Formats de fichier" + car(10) + car(10) + ;
    "| Programme | Lecture | Écriture |" + car(10) + "|---|---|---|" + car(10) + ;
    "| Traitement de texte | .odt, .ott, .txt, .md, .html | .odt, .ott, .txt, .md, .html, .pdf |" + car(10) + ;
    "| Tableur | .ods, .ots, .csv | .ods, .ots, .csv, .pdf |" + car(10) + ;
    "| Base de données | .ods (base Popcorn ou tableau simple), .csv | .ods, .csv, .pdf (états) |" + car(10) + ;
    "| Calendrier | .ics | .ics, .pdf |" + car(10) + car(10) + ;
    "Les fichiers .wps, .wks et .wdb de Microsoft Works ne sont pas lus : convertissez-les d'abord en OpenDocument (LibreOffice les ouvre)." + car(10) + ;
    "La base de données est enregistrée dans un classeur OpenDocument (.ods) : une feuille « Données », une feuille « Champs ». Le format .odb (base HSQLDB/Firebird de LibreOffice Base) n'est pas pris en charge." + car(10), 720, 420)
retourner
