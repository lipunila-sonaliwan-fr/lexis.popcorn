&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn : éléments d'interface partagés — boutons, barre d'état, formulaires (boîtes de dialogue),
&& registre des commandes, menus par programme, palette de commandes (Cmd+K)

fonction ICONE(conteneur, icone, libelle, aide, proc)
  locale b = conteneur:ajouter(ui.bouton(libelle, {icone = icone, bulle = aide}))
  b.surclic = proc
  b.largeurfixe = 30
retourner b

fonction OUTIL(conteneur, libelle, proc, aide)
  locale b = conteneur:ajouter(ui.bouton(libelle, {plat = vrai}))
  b.surclic = proc
  si aide <> nul
    b.infobulle = aide
  finsi
retourner b

procedure STATUT(texte)
  si UIW.etat <> nul
    UI_TEXTE(UIW.etat, "etat", texte)
  finsi
retourner

procedure STATUT_DROITE(texte)
  si UIW.info <> nul
    UI_TEXTE(UIW.info, "info", texte)
  finsi
retourner

procedure UI_TEXTE(ctrl, cle, texte)
  && une propriété d'un contrôle coûte un aller-retour avec l'interface : on ne la change que si elle diffère
  si UIW.cache = nul
    UIW.cache = {}
  finsi
  si UIW.cache[cle] <> texte
    UIW.cache[cle] = texte
    ctrl.valeur = texte
  finsi
retourner

procedure PRESSE_PAPIERS(texte)
  && copie dans le presse-papiers du système
  essayer
    ui.pressepapiers(texte)
  capturer e
  finessayer
retourner

fonction LIRE_PRESSE_PAPIERS()
  && contenu du presse-papiers du système (nul s'il est inaccessible)
  locale t = nul
  essayer
    t = ui.pressepapiers()
  capturer e
    t = nul
  finessayer
retourner t

fonction CHOISIR_COULEUR(titre, defaut)
  locale c = nul
  essayer
    c = ui.couleur(defaut)
  capturer e
    c = ui.demander(titre + " (#RRGGBB) :", defaut)
  finessayer
  fen:premierplan()
  si c = nul ou c = ""
    retourner nul
  finsi
  si non commencepar(c, "#")
    c = "#" + c
  finsi
retourner majuscule(c)

&& ------------------------------------------------------------------ formulaires

&& champs : liste de {cle, libelle, genre (texte, multiligne, nombre, combo, radio, case, couleur, info, date), valeur, choix, aide}
&& rappel : procédure appelée avec la table des valeurs quand on valide (OK)

procedure FORMULAIRE(titre, champs, rappel, largeur, hauteur, contexte)
  locale f = ui.fenetre{titre = titre, largeur = largeur ou 520, hauteur = hauteur ou (110 + #champs * 40), disposition = "bordure", parent = fen, modale = vrai, sombre = REG.sombre, densite = "compacte"}
  locale corps = f:ajouter(ui.panneau{disposition = "vertical", defilement = "vertical"})
  corps.ancrage = "centre"
  locale ctrls = {}
  pour chaque c dans champs
    si c.genre = "titre"
      locale t = corps:ajouter(ui.etiquette(c.libelle))
      t.couleur = "#A5B4FC"
    sinonsi c.genre = "info"
      locale t = corps:ajouter(ui.etiquette(c.libelle))
      t.couleur = "#94A3B8"
    sinon
      locale r = corps:ajouter(ui.rangee())
      r.espacement = 6
      locale lb = r:ajouter(ui.etiquette(c.libelle))
      lb.largeurfixe = 190
      locale ct = nul
      faire cas
      cas c.genre = "combo"
        ct = r:ajouter(ui.combo())
        pour chaque x dans c.choix
          ct:ajouter(x)
        suivant
        si c.valeur <> nul
          COMBO_FIXER(ct, c.choix, chaine(c.valeur))
        finsi
      cas c.genre = "radio"
        ct = r:ajouter(RADIO(c.choix))
        ct.horizontal = vrai
        ct.valeur = "" + (c.valeur ou 1)
      cas c.genre = "case"
        ct = r:ajouter(ui.cases(c.texte ou ""))
        ct:cocher(1, c.valeur = vrai)
      cas c.genre = "multiligne"
        ct = r:ajouter(ui.saisie{multiligne = vrai, texte = chaine(c.valeur ou "")})
        ct.hauteurfixe = c.hauteur ou 90
      cas c.genre = "couleur"
        ct = r:ajouter(ui.bouton(c.valeur ou "#000000", {plat = vrai}))
        ct.fond = c.valeur ou "#000000"
        ct.couleur = "#FFFFFF"
        ct.surclic = @FORM_COULEUR
      autrement
        ct = r:ajouter(ui.saisie{texte = sisinon(c.valeur = nul, "", chaine(c.valeur)), indication = c.aide ou ""})
      fincas
      ct.poids = 1
      si c.aide <> nul et c.genre <> "texte"
        ct.infobulle = c.aide
      finsi
      inserer(ctrls, {champ = c, ctrl = ct})
    finsi
  suivant
  locale bas = f:ajouter(ui.rangee())
  bas.ancrage = "bas"
  bas.marge = 6
  locale ressort = bas:ajouter(ui.etiquette(""))
  ressort.poids = 1
  locale bok = bas:ajouter(ui.bouton("OK", {defaut = vrai}))
  locale ban = bas:ajouter(ui.bouton("Annuler", {annuler = vrai}))
  bok.surclic = @FORM_OK
  ban.surclic = @FORM_ANNULER
  APP.form = {fen = f, ctrls = ctrls, rappel = rappel, contexte = contexte}
retourner

procedure FORM_COULEUR(ev)
  locale b = ev.id
  locale c = CHOISIR_COULEUR("Couleur", b.libelle)
  si APP.form <> nul
    APP.form.fen:premierplan()
  finsi
  si c <> nul
    b.libelle = c
    b.fond = c
  finsi
retourner

procedure FORM_ANNULER(ev)
  si APP.form <> nul
    APP.form.fen:fermer()
    APP.form = nul
  finsi
  RENDRE_FOCUS()
retourner

procedure FORM_OK(ev)
  si APP.form = nul
    retourner
  finsi
  locale v = {}
  pour chaque x dans APP.form.ctrls
    locale c = x.champ
    locale ct = x.ctrl
    locale val = nul
    faire cas
    cas c.genre = "case"
      val = ct:coche(1)
    cas c.genre = "radio"
      val = nombre(chaine(ct.valeur)) ou 1
    cas c.genre = "combo"
      val = COMBO_LIRE(ct, c.choix)
    cas c.genre = "couleur"
      val = ct.libelle
    cas c.genre = "nombre"
      val = NOMBRE_FR(ct.valeur)
      si val = nul
        val = c.valeur
      finsi
    autrement
      val = ct.valeur
    fincas
    v[majuscule(c.cle)] = val
  suivant
  locale rappel = APP.form.rappel
  locale ctx = APP.form.contexte
  APP.form.fen:fermer()
  APP.form = nul
  v.contexte_ = ctx
  appeler(rappel, v)
  RENDRE_FOCUS()
retourner

procedure RENDRE_FOCUS()
  && le focus revient à la page (texte) ou à la barre de formule (tableur) du programme courant
  essayer
    fen:premierplan()
    si APP.espace = "texte"
      TXW.toile:focus()
    sinonsi APP.espace = "tableur"
      TBW.saisie:focus()
    finsi
  capturer e
  finessayer
retourner

&& ------------------------------------------------------------------ fenêtre de texte (aide, rapports)

procedure FENETRE_MARKDOWN(titre, md, largeur, hauteur)
  locale f = ui.fenetre{titre = titre, largeur = largeur ou 720, hauteur = hauteur ou 560, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  locale m = f:ajouter(ui.markdown(md))
  m.ancrage = "centre"
retourner

&& ------------------------------------------------------------------ commandes

procedure COMMANDE(id, menu, libelle, programme, raccourci, proc)
  && programme : texte, tableur, base, calendrier, accueil ou tous
  inserer(APP.commandes, {id = id, menu = menu, libelle = libelle, programme = programme, raccourci = raccourci ou "", proc = proc})
retourner

procedure EXECUTER_LIBELLE(programme, libelle)
  pour chaque c dans APP.commandes
    si c.libelle = libelle et (c.programme = programme ou c.programme = "tous")
      appeler(c.proc, nul)
      retourner
    finsi
  suivant
  pour chaque c dans APP.commandes
    si c.libelle = libelle
      appeler(c.proc, nul)
      retourner
    finsi
  suivant
retourner

procedure CONSTRUIRE_MENUS(conteneur)
  && une barre de menus par programme (celle du programme actif est visible)
  APP.barres = {}
  locale ordre = {"Fichier", "Édition", "Affichage", "Insertion", "Format", "Tableau", "Outils", "Données", "Graphique", "Enregistrement", "Calendrier", "Fenêtre", "Aide"}
  pour chaque prog dans {"accueil", "texte", "tableur", "base", "calendrier"}
    locale mb = conteneur:ajouter(ui.barremenu())
    pour chaque nom dans ordre
      pour chaque c dans APP.commandes
        si c.menu = nom et (c.programme = prog ou c.programme = "tous")
          si c.libelle = "-"
            mb:ajouter(nom, "-")
          sinon
            mb:ajouter(nom, c.libelle + sisinon(c.raccourci <> "", "    " + c.raccourci, ""))
          finsi
        finsi
      suivant
    suivant
    mb.surselection = @MENU_CHOIX
    mb.visible = prog = "accueil"
    APP.barres[prog] = mb
  suivant
retourner

procedure MENU_CHOIX(ev)
  locale choix = ev.texte
  si ev.chemin <> nul
    choix = ev.chemin[#ev.chemin]
  finsi
  si choix = nul
    retourner
  finsi
  && retire le raccourci affiché
  locale p = position("    ", choix)
  si p > 0
    choix = gauche(choix, p - 1)
  finsi
  EXECUTER_LIBELLE(APP.espace, choix)
retourner

&& ------------------------------------------------------------------ palette (Cmd+K)

procedure PALETTE(ev)
  locale items = {}
  pour chaque c dans APP.commandes
    si c.libelle <> "-" et (c.programme = APP.espace ou c.programme = "tous")
      inserer(items, {libelle = "› " + c.libelle, detail = NOM_GENRE(c.programme) + " · " + c.menu + sisinon(c.raccourci <> "", " · " + c.raccourci, ""), valeur = c})
    finsi
  suivant
  pour chaque c dans APP.commandes
    si c.libelle <> "-" et c.programme <> APP.espace et c.programme <> "tous"
      inserer(items, {libelle = "› " + c.libelle, detail = NOM_GENRE(c.programme) + " · " + c.menu, valeur = c})
    finsi
  suivant
  pour chaque h dans REG.historique ou {}
    inserer(items, {libelle = ICONE_GENRE(h.genre) + " " + h.titre, detail = "récent · " + h.chemin, valeur = {fichier = h.chemin}})
  suivant
  QUICKPICK("Palette — commandes et documents récents (Cmd+K)", items, @PALETTE_CHOIX)
retourner

procedure PALETTE_CHOIX(v)
  si v.fichier <> nul
    OUVRIR_FICHIER(v.fichier)
    retourner
  finsi
  si v.programme <> APP.espace et v.programme <> "tous"
    OUVRIR_ESPACE(v.programme)
  finsi
  appeler(v.proc, nul)
retourner

procedure QUICKPICK(titre, items, proc)
  si APP.qp <> nul et APP.qp.fen <> nul
    essayer
      APP.qp.fen:fermer()
    capturer e
    finessayer
  finsi
  locale f = ui.fenetre{titre = titre, largeur = 680, hauteur = 460, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  && un seul gestionnaire de touches, sur la fenêtre : les touches de la saisie et de la
  && liste lui parviennent par propagation (un gestionnaire sur chacun les traiterait 2 ou 3 fois)
  f.surtouchebas = @QP_TOUCHE
  locale s = f:ajouter(ui.saisie{indication = "Tapez pour filtrer — Entrée pour valider, Échap pour fermer"})
  s.ancrage = "haut"
  s.surchangement = @QP_FILTRER
  locale l = f:ajouter(ui.liste())
  l.ancrage = "centre"
  l.surdoubleclic = @QP_VALIDER
  APP.qp = {fen = f, saisie = s, liste = l, items = items, proc = proc, visibles = {}}
  QP_FILTRER(nul)
  s:focus()
retourner

procedure QP_FILTRER(ev)
  locale q = minuscule(rogner(APP.qp.saisie.valeur ou ""))
  APP.qp.liste:vider()
  APP.qp.visibles = {}
  locale mots = decouper(q, " ")
  pour chaque it dans APP.qp.items
    locale h = minuscule(it.libelle + " " + (it.detail ou ""))
    locale ok = vrai
    pour chaque m dans mots
      si m <> "" et non contient(h, m)
        ok = faux
      finsi
    suivant
    si ok
      APP.qp.liste:ajouter(it.libelle + sisinon((it.detail ou "") = "", "", "      " + it.detail))
      inserer(APP.qp.visibles, it)
      si #APP.qp.visibles >= 300
        sortir
      finsi
    finsi
  suivant
  si #APP.qp.visibles > 0
    APP.qp.liste:selectionner(1)
  finsi
retourner

procedure QP_TOUCHE(ev)
  si APP.qp = nul
    retourner
  finsi
  locale K = TOUCHES()
  && dans la liste, les flèches déplacent déjà la sélection (comportement de la liste)
  locale depuis_liste = (ev.id = APP.qp.liste)
  faire cas
  cas ev.touche = K.echap
    APP.qp.fen:fermer()
    APP.qp = nul
    RENDRE_FOCUS()
  cas ev.touche = K.entree ou ev.touche = K.pave_entree
    QP_VALIDER(nul)
  cas ev.touche = K.bas et non depuis_liste
    locale i = APP.qp.liste:selection() ou 0
    si i < #APP.qp.visibles
      APP.qp.liste:selectionner(i + 1)
    finsi
  cas ev.touche = K.haut et non depuis_liste
    locale i = APP.qp.liste:selection() ou 2
    si i > 1
      APP.qp.liste:selectionner(i - 1)
    finsi
  fincas
retourner

procedure QP_VALIDER(ev)
  si APP.qp = nul
    retourner
  finsi
  locale i = APP.qp.liste:selection()
  si i = nul ou i < 1 ou i > #APP.qp.visibles
    retourner
  finsi
  locale it = APP.qp.visibles[i]
  locale proc = APP.qp.proc
  APP.qp.fen:fermer()
  APP.qp = nul
  appeler(proc, it.valeur)
  RENDRE_FOCUS()
retourner

fonction RADIO(ch)
  faire cas
  cas #ch = 2
    retourner ui.radio(ch[1], ch[2])
  cas #ch = 3
    retourner ui.radio(ch[1], ch[2], ch[3])
  cas #ch = 4
    retourner ui.radio(ch[1], ch[2], ch[3], ch[4])
  cas #ch = 5
    retourner ui.radio(ch[1], ch[2], ch[3], ch[4], ch[5])
  fincas
retourner ui.radio(ch[1], ch[2], ch[3], ch[4], ch[5], ch[6])

fonction COMBO_LIRE(ct, items)
  && la valeur d'une liste déroulante est l'indice (à partir de 1) de l'élément choisi
  locale i = nombre(chaine(ct.valeur ou ""))
  si i = nul ou i < 1
    retourner ""
  finsi
retourner items[i] ou ""

procedure COMBO_FIXER(ct, items, texte, cle)
  locale i = INDEX_DE(items, texte)
  si i > 0
    si cle <> nul
      UI_TEXTE(ct, cle, "" + i)
    sinon
      ct.valeur = "" + i
    finsi
  finsi
retourner
