&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : orthographe, avec la bibliothèque remede (lib/remede.lxb) et
&& le dictionnaire Remède (remede1.4.db, issu du Wiktionnaire).
&&
&&   - mots inconnus soulignés d'un trait ondulé rouge, au fil de la frappe (vérification par
&&    paragraphe, en tâche de fond, résultats gardés en cache tant que le paragraphe ne change pas)
&&   - clic droit sur un mot souligné : propositions, Ignorer, Ajouter au dictionnaire
&&   - Outils > Orthographe… (F7) : revue des fautes une à une (Remplacer, Tout remplacer,
&&     Ignorer, Tout ignorer, Ajouter au dictionnaire)
&&   - dictionnaire personnel gardé dans les réglages (REG.dico_perso)
&&
&& La base est cherchée dans : le réglage REG.remede, le dossier de Popcorn (ou son dossier lib),
&& la variable d'environnement REMEDE_DB, le dossier des réglages de Popcorn ; à défaut, la
&& commande Orthographe… la demande. Son index (≈ 110 Mo) est construit une fois, à la première
&& commande Orthographe… (≈ 30 s) ; ensuite le soulignement est automatique.
&&
&& État : ORTHO = {etat ("ferme", "ouverture", "pret", "absent", "erreur"), lib, fautes (cache :
&& texte du paragraphe -> fautes {o0, o1, mot}), ignores (session), ctx (menu contextuel), dlg}

fonction ORTHO_CANDIDATS()
  && emplacements possibles de remede1.4.db, dans l'ordre
  locale l = {}
  si (REG.remede ou "") <> ""
    inserer(l, REG.remede)
  finsi
  inserer(l, fichier.joindre(systeme.dossierprogramme(), "remede1.4.db"))
  inserer(l, fichier.joindre(systeme.dossierprogramme(), "lib", "remede1.4.db"))
  si (systeme.env("REMEDE_DB") ou "") <> ""
    inserer(l, systeme.env("REMEDE_DB"))
  finsi
  inserer(l, fichier.joindre(DOSSIER_ETABLI(), "remede1.4.db"))
retourner l

fonction ORTHO_BASE()
  pour chaque c dans ORTHO_CANDIDATS()
    si fichier.existe(c)
      retourner c
    finsi
  suivant
retourner nul

fonction ORTHO_INDEX_DE(base)
  && index construit par remede à côté de la base (sinon dans le dossier des réglages)
  locale ext = fichier.extension(base)
  locale sans = gauche(base, longueur(base) - longueur(ext) - sisinon(commencepar(ext, "."), 0, sisinon(ext = "", 0, 1)))
  locale a = sans + ".index.duckdb"
  si fichier.existe(a)
    retourner a
  finsi
  locale b = fichier.joindre(DOSSIER_ETABLI(), "remede.index.duckdb")
  si fichier.existe(b)
    retourner b
  finsi
retourner nul

fonction ORTHO_PRET(demander)
  && Vrai si le dictionnaire est ouvert. demander = vrai (commande de l'utilisateur) : la base est
  && demandée si elle est introuvable, et l'index est construit s'il n'existe pas encore.
  && Sans demander (soulignement automatique), on n'ouvre qu'une base déjà indexée.
  si ORTHO.etat = "pret"
    retourner vrai
  finsi
  si ORTHO.etat = "ouverture"
    retourner faux
  finsi
  si (ORTHO.etat = "erreur" ou ORTHO.etat = "absent") et non demander
    retourner faux
  finsi
  locale chemin = ORTHO_BASE()
  si chemin = nul et demander
    ui.alerte("Popcorn vérifie l'orthographe avec le dictionnaire Remède (fichier remede1.4.db, issu du Wiktionnaire). Indiquez où se trouve ce fichier ; il sera retenu pour les prochaines fois.", "information", "Orthographe")
    chemin = ui.ouvrirfichier{titre = "Dictionnaire Remède (remede1.4.db)", filtre = "*.db"}
    fen:premierplan()
    si chemin <> nul et chemin <> ""
      REG.remede = chemin
      ECRIRE_REGLAGES()
    finsi
  finsi
  si chemin = nul ou chemin = ""
    ORTHO.etat = "absent"
    retourner faux
  finsi
  si non demander et ORTHO_INDEX_DE(chemin) = nul
    && première utilisation : l'index se construit à la demande (Outils > Orthographe…)
    retourner faux
  finsi
  ORTHO.etat = "ouverture"
  essayer
    si ORTHO.lib = nul
      ORTHO.lib = paquet("remede")
    finsi
    ouvrirbase(":memoire:")          && base DuckDB de travail : l'index du dictionnaire y est attaché
    locale info = nul
    essayer
      info = ORTHO.lib.ouvrir(chemin, {progression = @ORTHO_PROGRES})
    capturer e1
      && dossier de la base en lecture seule : index dans le dossier des réglages
      info = ORTHO.lib.ouvrir(chemin, {index = fichier.joindre(DOSSIER_ETABLI(), "remede.index.duckdb"), progression = @ORTHO_PROGRES})
    finessayer
    ORTHO.etat = "pret"
    ORTHO.fautes = {}
    STATUT("Orthographe : dictionnaire Remède prêt (" + FORMAT_ENTIER(info.mots) + " mots).")
  capturer e
    ORTHO.etat = "erreur"
    STATUT("Orthographe indisponible : " + e)
    si demander
      ui.alerte("Le dictionnaire Remède n'a pas pu être ouvert :" + car(10) + e, "erreur", "Orthographe")
    finsi
  finessayer
retourner ORTHO.etat = "pret"

procedure ORTHO_PROGRES(message, fraction)
  STATUT("Préparation du dictionnaire (une seule fois) : " + message + " " + arrondi(fraction * 100) + " %")
retourner

fonction FORMAT_ENTIER(n)
  && 845318 -> « 845 318 »
  locale s = chaine(entier(n))
  locale r = ""
  tantque longueur(s) > 3
    r = car(160) + droite(s, 3) + r
    s = gauche(s, longueur(s) - 3)
  fintantque
retourner s + r

fonction ORTHO_ACTIF()
  && soulignement : réglage actif et dictionnaire ouvert (ouverture discrète au premier besoin)
  si REG.ortho_auto = faux
    retourner faux
  finsi
  si ORTHO.etat = "pret"
    retourner vrai
  finsi
  si ORTHO.etat = "ferme"
    ORTHO.etat_essai = vrai
    ORTHO_PLANIFIER()
  finsi
retourner faux

&& ------------------------------------------------------------------ vérification des paragraphes

fonction ORTHO_SOURCE(bl)
  && texte du paragraphe ; champs et appels de note remplacés par des espaces (décalages gardés)
  locale l = {}
  pour chaque r dans bl.runs
    si r.champ <> nul ou r.note <> nul
      inserer(l, espace(#r.t))
    sinon
      inserer(l, r.t)
    finsi
  suivant
retourner joindre(l, "")

fonction ORTHO_MASQUER(t)
  && adresses web, courriels, noms de domaine et de fichier (exemple.fr, rapport.odt) remplacés
  && par des espaces : ce ne sont pas des mots
  si non contient(t, "@") et non contient(t, "://") et non contient(t, ".")
    retourner t
  finsi
  locale res = {}
  pour chaque morceau dans decouper(t, " ")
    si ORTHO_ADRESSE(minuscule(morceau))
      inserer(res, espace(longueur(morceau)))
    sinon
      inserer(res, morceau)
    finsi
  suivant
retourner joindre(res, " ")

fonction ORTHO_ADRESSE(m)
  si contient(m, "@") ou contient(m, "://") ou commencepar(m, "www.")
    retourner vrai
  finsi
  si non contient(m, ".")
    retourner faux
  finsi
  locale cs = caracteres(m)
  pour i = 2 a #cs - 1
    si cs[i] = "." et EST_LETTRE(cs[i - 1]) et EST_LETTRE(cs[i + 1])
      retourner vrai
    finsi
  suivant
retourner faux

fonction ORTHO_IGNORES()
  si ORTHO.liste_ignores = nul
    locale l = {}
    pour chaque m dans REG.dico_perso ou {}
      inserer(l, m)
    suivant
    pour chaque m dans ORTHO.ignores ou {}
      inserer(l, m)
    suivant
    ORTHO.liste_ignores = l
  finsi
retourner ORTHO.liste_ignores

fonction ORTHO_CALCULER(src)
  && fautes d'un texte de paragraphe : {o0, o1, mot} (décalages à partir de 0)
  locale res = {}
  si rogner(src) = ""
    retourner res
  finsi
  pour chaque e dans ORTHO.lib.verifier(ORTHO_MASQUER(src), {suggestions = 0, ignorer = ORTHO_IGNORES()})
    inserer(res, {o0 = e.debut - 1, o1 = e.debut - 1 + e.longueur, mot = e.mot})
  suivant
retourner res

fonction ORTHO_FAUTES_BLOC(bl, calculer)
  && fautes connues d'un paragraphe (cache) ; calculer = vrai : vérifie s'il le faut
  si bl = nul ou bl.genre <> "p" ou bl.style = "Code"
    retourner {}
  finsi
  locale src = ORTHO_SOURCE(bl)
  si src = ""
    retourner {}
  finsi
  locale f = ORTHO.fautes[src]
  si f = nul
    si calculer
      f = ORTHO_CALCULER(src)
      ORTHO.fautes[src] = f
    sinon
      ORTHO.attente = vrai
      ORTHO_PLANIFIER()
      retourner {}
    finsi
  finsi
retourner f

procedure ORTHO_REINIT()
  && les listes d'exceptions ont changé : tout est à revérifier
  ORTHO.liste_ignores = nul
  ORTHO.fautes = {}
  ORTHO.nb_fautes = 0
  ORTHO.attente = vrai
  ORTHO_PLANIFIER()
retourner

procedure ORTHO_PLANIFIER()
  si ORTHO.minuterie = nul
    ORTHO.minuterie = ui.minuterie(300, @ORTHO_TIC, vrai)
  finsi
retourner

procedure ORTHO_TIC(ev)
  && tâche de fond : ouvre le dictionnaire au premier besoin, vérifie les paragraphes en attente
  && (ceux des pages visibles d'abord), puis redessine
  si ORTHO.etat_essai = vrai
    ORTHO.etat_essai = faux
    ORTHO_PRET(faux)
    si ORTHO.etat = "pret"
      ORTHO.attente = vrai
    sinonsi ORTHO.etat = "ouverture"
      retourner
    sinon
      ORTHO.etat = sisinon(ORTHO.etat = "erreur", "erreur", "ferme_attente")
    finsi
  finsi
  si ORTHO.attente <> vrai ou ORTHO.etat <> "pret" ou REG.ortho_auto = faux
    retourner
  finsi
  locale doc = TXS.doc
  si doc = nul ou doc.pages = nul ou APP.espace <> "texte"
    retourner
  finsi
  ORTHO.attente = faux
  si (ORTHO.nb_fautes ou 0) > 5000
    ORTHO.fautes = {}
    ORTHO.nb_fautes = 0
  finsi
  locale t0 = systeme.horloge()
  locale nouveaux = 0
  locale reste = faux
  pour chaque b dans ORTHO_BLOCS_A_VOIR(doc)
    locale bl = doc.blocs[b]
    si bl <> nul et bl.genre = "p" et bl.style <> "Code"
      locale src = ORTHO_SOURCE(bl)
      si src <> "" et ORTHO.fautes[src] = nul
        si systeme.horloge() - t0 > 0.25
          reste = vrai
          sortir
        finsi
        ORTHO.fautes[src] = ORTHO_CALCULER(src)
        ORTHO.nb_fautes = (ORTHO.nb_fautes ou 0) + 1
        nouveaux += 1
      finsi
    finsi
  suivant
  ORTHO.attente = reste
  si nouveaux > 0 et TXS.doc = doc
    TX_AFFICHER()
  finsi
retourner

fonction ORTHO_BLOCS_A_VOIR(doc)
  && paragraphes des pages visibles, puis tous les autres
  locale vus = {}
  locale l = {}
  locale e = TX_ECHELLE()
  pour k = 1 a #doc.pages
    locale yt = TX_HAUT_PAGE(k) - TXS.vue.defil
    si yt + doc.geo.H * e >= 0 et yt <= TXS.vue.h
      pour chaque it dans doc.pages[k].items
        si it.genre = "ligne" et vus[it.b] <> vrai
          vus[it.b] = vrai
          inserer(l, it.b)
        finsi
      suivant
    finsi
  suivant
  pour b = 1 a #doc.blocs
    si vus[b] <> vrai
      inserer(l, b)
    finsi
  suivant
retourner l

&& ------------------------------------------------------------------ soulignement

procedure ORTHO_SVG(doc, page, l)
  && trait ondulé rouge sous les mots inconnus d'une page (appelé par TX_SVG_SURCOUCHE)
  si non ORTHO_ACTIF()
    retourner
  finsi
  locale vide = TXS.sel <> nul et SEL_VIDE(TXS.sel)
  locale c = sisinon(TXS.sel <> nul, TXS.sel.c, nul)
  pour chaque it dans page.items
    si it.genre = "ligne"
      locale bl = doc.blocs[it.b]
      locale ln = it.l
      pour chaque f dans ORTHO_FAUTES_BLOC(bl, faux)
        locale a = max(f.o0, ln.o0)
        locale z = min(f.o1, ln.o1)
        && le mot en cours de frappe (curseur à sa fin) n'est pas souligné
        si z > a et non (vide et c.b = it.b et c.o = f.o1)
          locale x1 = it.x + TX_X_DANS_LIGNE(doc, bl, ln, a)
          locale x2 = it.x + TX_X_DANS_LIGNE(doc, bl, ln, z)
          inserer(l, ORTHO_VAGUE(x1, x2, it.y + ln.base + 2.2))
        finsi
      suivant
    finsi
  suivant
retourner

fonction ORTHO_VAGUE(x1, x2, y)
  locale pts = {}
  locale x = x1
  locale haut = vrai
  tantque x < x2
    inserer(pts, F2(x) + "," + F2(sisinon(haut, y - 0.8, y + 0.8)))
    haut = non haut
    x = x + 1.6
  fintantque
  inserer(pts, F2(x2) + "," + F2(sisinon(haut, y - 0.8, y + 0.8)))
retourner "<polyline points='" + joindre(pts, " ") + "' fill='none' stroke='#E5484D' stroke-width='0.65'/>"

&& ------------------------------------------------------------------ menu contextuel

fonction ORTHO_MENU(ev)
  && éléments à placer en tête du menu contextuel si le clic droit tombe sur un mot souligné
  ORTHO.ctx = {}
  si non ORTHO_ACTIF() ou TXS.doc = nul
    retourner {}
  finsi
  locale pt = TX_POINT(ev)
  si pt = nul
    retourner {}
  finsi
  locale pos = TX_POS_DU_POINT(pt)
  si pos = nul
    retourner {}
  finsi
  locale bl = TXS.doc.blocs[pos.b]
  locale cible = nul
  pour chaque f dans ORTHO_FAUTES_BLOC(bl, vrai)
    si pos.o >= f.o0 et pos.o <= f.o1
      cible = {b = pos.b, o0 = f.o0, o1 = f.o1, mot = f.mot}
    finsi
  suivant
  si cible = nul
    retourner {}
  finsi
  && le mot est sélectionné, comme dans les autres traitements de texte
  TXS.sel = {a = POS(cible.b, cible.o0), c = POS(cible.b, cible.o1)}
  TX_AFFICHER()
  ORTHO.cible = cible
  locale items = {}
  locale props = ORTHO.lib.suggestions(cible.mot, 6)
  pour chaque s dans props
    inserer(items, s)
    ORTHO.ctx[s] = {action = "remplacer", valeur = s}
  suivant
  si #props = 0
    inserer(items, "(aucune proposition)")
    ORTHO.ctx["(aucune proposition)"] = {action = "rien"}
  finsi
  inserer(items, "-")
  locale li = "Ignorer « " + cible.mot + " »"
  locale la = "Ajouter « " + cible.mot + " » au dictionnaire"
  inserer(items, li)
  inserer(items, la)
  ORTHO.ctx[li] = {action = "ignorer"}
  ORTHO.ctx[la] = {action = "ajouter"}
  inserer(items, "-")
retourner items

fonction ORTHO_MENU_CHOIX(libelle)
  && vrai si le libellé choisi est une action d'orthographe (et l'exécute)
  si ORTHO.ctx = nul
    retourner faux
  finsi
  locale a = ORTHO.ctx[libelle]
  ORTHO.ctx = {}
  si a = nul
    retourner faux
  finsi
  faire cas
  cas a.action = "remplacer"
    ORTHO_REMPLACER(ORTHO.cible, a.valeur)
  cas a.action = "ignorer"
    ORTHO_IGNORER_TOUT(ORTHO.cible.mot)
  cas a.action = "ajouter"
    ORTHO_AJOUTER(ORTHO.cible.mot)
  fincas
retourner vrai

&& ------------------------------------------------------------------ actions

fonction ORTHO_REMPLACER(cible, nouveau)
  && remplace le mot visé (sa mise en forme est gardée) ; faux si le texte a changé entre-temps
  locale doc = TXS.doc
  locale bl = doc.blocs[cible.b]
  si bl = nul ou bl.genre <> "p" ou souschaine(P_TXT(bl), cible.o0 + 1, cible.o1 - cible.o0) <> cible.mot
    STATUT("Le texte a changé : relancez la vérification.")
    retourner faux
  finsi
  TX_MEMO("orthographe")
  locale props = PROPS_SANS_TEXTE(P_PROPS_A(bl, cible.o0 + 1))
  P_SUPPRIMER(bl, cible.o0, cible.o1)
  P_INSERER(bl, cible.o0, nouveau, props)
  locale fin_ = cible.o0 + longueur(nouveau)
  TXS.sel = {a = POS(cible.b, fin_), c = POS(cible.b, fin_)}
  TXS.bloc_modifie = cible.b
  TX_RAFRAICHIR(vrai)
retourner vrai

procedure ORTHO_IGNORER_TOUT(mot)
  && ignoré jusqu'à la fermeture de Popcorn
  si ORTHO.ignores = nul
    ORTHO.ignores = {}
  finsi
  inserer(ORTHO.ignores, mot)
  ORTHO_REINIT()
  TX_AFFICHER()
  STATUT("« " + mot + " » est ignoré jusqu'à la fermeture de Popcorn.")
retourner

procedure ORTHO_AJOUTER(mot)
  && dictionnaire personnel (gardé dans les réglages)
  si REG.dico_perso = nul
    REG.dico_perso = {}
  finsi
  si INDEX_DE(REG.dico_perso, mot) = 0
    inserer(REG.dico_perso, mot)
    trier(REG.dico_perso)
    ECRIRE_REGLAGES()
  finsi
  ORTHO_REINIT()
  TX_AFFICHER()
  STATUT("« " + mot + " » est ajouté au dictionnaire personnel.")
retourner

&& ------------------------------------------------------------------ commandes

procedure TX_CMD_ORTHO_AUTO(ev)
  REG.ortho_auto = REG.ortho_auto = faux
  ECRIRE_REGLAGES()
  si REG.ortho_auto
    si ORTHO.etat = "ferme_attente" ou ORTHO.etat = "absent"
      ORTHO.etat = "ferme"
    finsi
    ORTHO_REINIT()
    si ORTHO_BASE() = nul
      STATUT("Soulignement des fautes activé : indiquez le dictionnaire Remède avec Outils > Orthographe… (F7).")
    sinon
      STATUT("Soulignement des fautes d'orthographe activé.")
    finsi
  sinon
    STATUT("Soulignement des fautes d'orthographe désactivé.")
  finsi
  TX_AFFICHER()
retourner

procedure TX_CMD_CHOISIR_REMEDE(ev)
  locale chemin = ui.ouvrirfichier{titre = "Dictionnaire Remède (remede1.4.db)", filtre = "*.db"}
  fen:premierplan()
  si chemin = nul ou chemin = ""
    retourner
  finsi
  REG.remede = chemin
  ECRIRE_REGLAGES()
  si ORTHO.etat = "pret"
    ORTHO.lib.fermer()
  finsi
  ORTHO.etat = "ferme"
  si ORTHO_PRET(vrai)
    ORTHO_REINIT()
    TX_AFFICHER()
  finsi
retourner

procedure TX_CMD_DICO_PERSO(ev)
  FORMULAIRE("Dictionnaire personnel", ;
    {{genre = "info", libelle = "Mots acceptés par le correcteur, un par ligne (noms propres, termes techniques…)."}, ;
     {cle = "mots", libelle = "Mots", genre = "multiligne", hauteur = 260, valeur = joindre(REG.dico_perso ou {}, car(10))}}, ;
    @TX_DICO_PERSO_OK, 560, 400)
retourner

procedure TX_DICO_PERSO_OK(v)
  locale l = {}
  pour chaque m dans decouper(remplacertexte(v.mots ou "", car(13), ""), car(10))
    si rogner(m) <> "" et INDEX_DE(l, rogner(m)) = 0
      inserer(l, rogner(m))
    finsi
  suivant
  trier(l)
  REG.dico_perso = l
  ECRIRE_REGLAGES()
  ORTHO_REINIT()
  TX_AFFICHER()
  STATUT("Dictionnaire personnel : " + PLURIEL(#l, "mot") + ".")
retourner

&& ------------------------------------------------------------------ fenêtre Orthographe (F7)

procedure TX_CMD_ORTHOGRAPHE(ev)
  si TXS.doc = nul
    retourner
  finsi
  si non ORTHO_PRET(vrai)
    si ORTHO.etat = "absent"
      STATUT("Orthographe : dictionnaire Remède introuvable (Outils > Choisir le dictionnaire Remède…).")
    finsi
    retourner
  finsi
  si ORTHO.dlg <> nul
    essayer
      ORTHO.dlg.fen:fermer()
    capturer e
    finessayer
  finsi
  locale f = ui.fenetre{titre = "Orthographe — " + TXS.doc.titre, largeur = 800, hauteur = 460, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  f.surfermeture = @ORTHO_DLG_FERMETURE
  locale haut_ = f:ajouter(ui.panneau{disposition = "vertical", defilement = "automatique"})
  haut_.ancrage = "haut"
  haut_.marge = 6
  haut_.hauteurfixe = 170
  locale info = haut_:ajouter(ui.etiquette("Recherche…"))
  info.couleur = "#A5B4FC"
  locale ctx = haut_:ajouter(ui.markdown(""))
  ctx.hauteurfixe = 74
  locale r = haut_:ajouter(ui.rangee())
  r.espacement = 6
  locale lb = r:ajouter(ui.etiquette("Remplacer par :"))
  lb.largeurfixe = 130
  locale s = r:ajouter(ui.saisie{indication = "correction"})
  s.poids = 1
  locale l = f:ajouter(ui.liste())
  l.ancrage = "centre"
  l.surselection = @ORTHO_DLG_LISTE
  l.surdoubleclic = @ORTHO_DLG_REMPLACER
  locale bas_ = f:ajouter(ui.rangee())
  bas_.ancrage = "bas"
  bas_.marge = 6
  bas_.espacement = 4
  locale b1 = bas_:ajouter(ui.bouton("Remplacer", {defaut = vrai}))
  b1.surclic = @ORTHO_DLG_REMPLACER
  locale b2 = bas_:ajouter(ui.bouton("Tout remplacer"))
  b2.surclic = @ORTHO_DLG_TOUT_REMPLACER
  locale b3 = bas_:ajouter(ui.bouton("Ignorer"))
  b3.surclic = @ORTHO_DLG_IGNORER
  locale b4 = bas_:ajouter(ui.bouton("Tout ignorer"))
  b4.surclic = @ORTHO_DLG_TOUT_IGNORER
  locale b5 = bas_:ajouter(ui.bouton("Ajouter au dictionnaire"))
  b5.surclic = @ORTHO_DLG_AJOUTER
  locale ressort = bas_:ajouter(ui.etiquette(""))
  ressort.poids = 1
  locale b6 = bas_:ajouter(ui.bouton("Fermer", {annuler = vrai}))
  b6.surclic = @ORTHO_DLG_FERMER
  locale depart = SEL_BORNES(TXS.sel).d
  ORTHO.dlg = {fen = f, info = info, ctx = ctx, saisie = s, liste = l, boutons = {b1, b2, b3, b4, b5}, ;
               debut = POS(depart.b, depart.o), cur = POS(depart.b, depart.o), boucle = faux, cible = nul, props = {}, n = 0}
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_SUIVANTE()
  && cherche la faute suivante à partir de dlg.cur, jusqu'à la fin, puis du début jusqu'au point de départ
  locale d = ORTHO.dlg
  si d = nul
    retourner
  finsi
  locale doc = TXS.doc
  locale trouve_ = ORTHO_CHERCHER(doc, d.cur, sisinon(d.boucle, d.debut, nul))
  si trouve_ = nul et non d.boucle
    d.boucle = vrai
    d.cur = POS(1, 0)
    trouve_ = ORTHO_CHERCHER(doc, d.cur, d.debut)
  finsi
  si trouve_ = nul
    d.cible = nul
    d.info.valeur = sisinon(d.n = 0, "Aucune faute d'orthographe trouvée.", "Vérification terminée : " + PLURIEL(d.n, "mot inconnu", "mots inconnus") + " examiné" + sisinon(d.n > 1, "s", "") + ".")
    d.ctx.valeur = ""
    d.liste:vider()
    d.saisie.valeur = ""
    pour chaque b dans d.boutons
      b.actif = faux
    suivant
    STATUT("Vérification de l'orthographe terminée.")
    retourner
  finsi
  d.n += 1
  d.cible = trouve_
  && le mot dans le document : sélectionné et montré
  TXS.sel = {a = POS(trouve_.b, trouve_.o0), c = POS(trouve_.b, trouve_.o1)}
  TX_RAFRAICHIR(faux)
  d.props = ORTHO.lib.suggestions(trouve_.mot, 8)
  d.info.valeur = "Absent du dictionnaire : « " + trouve_.mot + " »"
  d.ctx.valeur = ORTHO_CONTEXTE_MD(doc.blocs[trouve_.b], trouve_)
  d.liste:vider()
  pour chaque p dans d.props
    d.liste:ajouter(p)
  suivant
  si #d.props > 0
    d.liste:selectionner(1)
    d.saisie.valeur = d.props[1]
  sinon
    d.liste:ajouter("(aucune proposition)")
    d.saisie.valeur = trouve_.mot
  finsi
  pour chaque b dans d.boutons
    b.actif = vrai
  suivant
retourner

fonction ORTHO_CHERCHER(doc, depuis, jusqua)
  && première faute à partir de depuis (et avant jusqua si donné) : {b, o0, o1, mot} ou nul
  pour b = depuis.b a #doc.blocs
    si jusqua <> nul et b > jusqua.b
      retourner nul
    finsi
    pour chaque f dans ORTHO_FAUTES_BLOC(doc.blocs[b], vrai)
      si (b > depuis.b ou f.o0 >= depuis.o) et (jusqua = nul ou b < jusqua.b ou f.o0 < jusqua.o)
        retourner {b = b, o0 = f.o0, o1 = f.o1, mot = f.mot}
      finsi
    suivant
  suivant
retourner nul

fonction ORTHO_CONTEXTE_MD(bl, f)
  && la phrase autour du mot, le mot en gras rouge
  locale t = P_TXT(bl)
  locale a = max(1, f.o0 + 1 - 70)
  locale z = min(longueur(t), f.o1 + 70)
  locale avant = souschaine(t, a, f.o0 + 1 - a)
  locale apres = souschaine(t, f.o1 + 1, z - f.o1)
retourner sisinon(a > 1, "…", "") + ORTHO_MD(avant) + "**" + ORTHO_MD(f.mot) + "**" + ORTHO_MD(apres) + sisinon(z < longueur(t), "…", "")

fonction ORTHO_MD(s)
  locale bs = car(92)
  locale r = remplacertexte(s, bs, bs + bs)
  pour chaque c dans {"*", "_", "[", "]", "`", "#", "<"}
    r = remplacertexte(r, c, bs + c)
  suivant
retourner r

procedure ORTHO_DLG_LISTE(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  locale i = d.liste:selection()
  si i <> nul et i >= 1 et i <= #d.props
    d.saisie.valeur = d.props[i]
  finsi
retourner

procedure ORTHO_DLG_REMPLACER(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  locale nouveau = d.saisie.valeur ou ""
  si nouveau = "" ou nouveau = d.cible.mot
    ORTHO_DLG_IGNORER(nul)
    retourner
  finsi
  locale c = d.cible
  si ORTHO_REMPLACER(c, nouveau)
    ORTHO_DLG_DECALER(c, longueur(nouveau) - (c.o1 - c.o0))
    d.cur = POS(c.b, c.o0 + longueur(nouveau))
  sinon
    d.cur = POS(c.b, c.o1)
  finsi
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_DECALER(c, delta)
  && le point de départ suit les remplacements faits avant lui dans le même paragraphe
  locale d = ORTHO.dlg
  si d.debut.b = c.b et d.debut.o > c.o0
    d.debut = POS(c.b, max(c.o0, d.debut.o + delta))
  finsi
retourner

procedure ORTHO_DLG_TOUT_REMPLACER(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  locale nouveau = d.saisie.valeur ou ""
  si nouveau = "" ou nouveau = d.cible.mot
    retourner
  finsi
  locale c = d.cible
  locale n = TX_TOUT_REMPLACER(c.mot, nouveau, vrai, vrai)
  STATUT("« " + c.mot + " » → « " + nouveau + " » : " + PLURIEL(n, "remplacement") + ".")
  d.cur = POS(c.b, c.o0 + longueur(nouveau))
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_IGNORER(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  d.cur = POS(d.cible.b, d.cible.o1)
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_TOUT_IGNORER(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  locale c = d.cible
  ORTHO_IGNORER_TOUT(c.mot)
  d.cur = POS(c.b, c.o1)
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_AJOUTER(ev)
  locale d = ORTHO.dlg
  si d = nul ou d.cible = nul
    retourner
  finsi
  locale c = d.cible
  ORTHO_AJOUTER(c.mot)
  d.cur = POS(c.b, c.o1)
  ORTHO_DLG_SUIVANTE()
retourner

procedure ORTHO_DLG_FERMER(ev)
  si ORTHO.dlg <> nul
    locale f = ORTHO.dlg.fen
    ORTHO.dlg = nul
    f:fermer()
  finsi
  RENDRE_FOCUS()
retourner

procedure ORTHO_DLG_FERMETURE(ev)
  ORTHO.dlg = nul
retourner
