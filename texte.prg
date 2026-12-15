&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : vue (pages à l'écran), curseur, sélection, saisie, commandes
&&
&& La page est dessinée sur une toile en mode « lecture » (1 pixel de scène = 1 pixel d'écran) ;
&& la toile reçoit directement le clavier (option clavier de wdlexis+) : texte tapé, touches et
&& collage du presse-papiers arrivent dans l'ordre par TXW.toile:frappes().

&& ------------------------------------------------------------------ construction

procedure TX_CONSTRUIRE(page)
  && ruban
  locale ruban = page:ajouter(ui.rangee())
  ruban.ancrage = "haut"
  ruban.marge = 3
  ruban.espacement = 2
  ICONE(ruban, "nouveau", "Nouveau", "Nouveau document de texte (Cmd+N)", @TX_CMD_NOUVEAU)
  ICONE(ruban, "ouvrir", "Ouvrir", "Ouvrir un document (Cmd+O)", @CMD_OUVRIR)
  ICONE(ruban, "enregistrer", "Enregistrer", "Enregistrer au format OpenDocument .odt (Cmd+S)", @TX_CMD_ENREGISTRER)
  ICONE(ruban, "imprimer", "Imprimer", "Imprimer : PDF prêt à imprimer (Cmd+P)", @TX_CMD_IMPRIMER)
  ICONE(ruban, "apercu", "Aperçu", "Aperçu avant impression", @TX_CMD_APERCU)
  SEPARE(ruban)
  TXW.style = ruban:ajouter(ui.combo())
  TX_STYLES()
  pour chaque n dans TXS.ordre_styles
    TXW.style:ajouter(n)
  suivant
  TXW.style.largeurfixe = 130
  TXW.style.infobulle = "Style du paragraphe"
  TXW.style.surselection = @TX_UI_STYLE
  TXW.police = ruban:ajouter(ui.combo())
  pour chaque p dans POLICES()
    TXW.police:ajouter(p)
  suivant
  TXW.police.largeurfixe = 138
  TXW.police.infobulle = "Police (familles du dossier ttf)"
  TXW.police.surselection = @TX_UI_POLICE
  TXW.taille = ruban:ajouter(ui.combo())
  pour chaque t dans TAILLES()
    TXW.taille:ajouter(t)
  suivant
  TXW.taille.largeurfixe = 72
  TXW.taille.infobulle = "Taille des caractères"
  TXW.taille.surselection = @TX_UI_TAILLE
  ICONE(ruban, "k-bold", "Gras", "Gras (Cmd+B)", @TX_CMD_GRAS)
  ICONE(ruban, "k-italic", "Italique", "Italique (Cmd+I)", @TX_CMD_ITALIQUE)
  OUTIL(ruban, "S̲", @TX_CMD_SOULIGNE, "Souligné (Cmd+U)")
  OUTIL(ruban, "S̶", @TX_CMD_BARRE, "Barré")
  OUTIL(ruban, "A", @TX_CMD_COULEUR, "Couleur du texte")
  OUTIL(ruban, "▬", @TX_CMD_SURLIGNE, "Surligner")
  SEPARE(ruban)
  ICONE(ruban, "k-alignl", "Gauche", "Aligner à gauche (Cmd+L)", @TX_CMD_AL_G)
  ICONE(ruban, "k-alignc", "Centrer", "Centrer (Cmd+E)", @TX_CMD_AL_C)
  ICONE(ruban, "k-alignr", "Droite", "Aligner à droite (Cmd+R)", @TX_CMD_AL_D)
  OUTIL(ruban, "≣", @TX_CMD_AL_J, "Justifier (Cmd+J)")
  ICONE(ruban, "k-list", "Puces", "Liste à puces", @TX_CMD_PUCES)
  ICONE(ruban, "k-olist", "Numéros", "Liste numérotée", @TX_CMD_NUMEROS)
  OUTIL(ruban, "⇤", @TX_CMD_RETRAIT_MOINS, "Diminuer le retrait")
  OUTIL(ruban, "⇥", @TX_CMD_RETRAIT_PLUS, "Augmenter le retrait")
  SEPARE(ruban)
  ICONE(ruban, "k-table", "Tableau", "Insérer un tableau", @TX_CMD_TABLEAU)
  ICONE(ruban, "k-image", "Image", "Insérer une image", @TX_CMD_IMAGE)
  ICONE(ruban, "k-link", "Lien", "Insérer un lien hypertexte", @TX_CMD_LIEN)
  ICONE(ruban, "k-undo", "Annuler", "Annuler (Cmd+Z)", @TX_CMD_ANNULER)
  ICONE(ruban, "k-redo", "Rétablir", "Rétablir (Cmd+Y)", @TX_CMD_RETABLIR)
  locale ressort = ruban:ajouter(ui.etiquette(""))
  ressort.poids = 1
  ICONE(ruban, "zoommoins", "Zoom −", "Réduire", @TX_CMD_ZOOM_MOINS)
  TXW.lblzoom = ruban:ajouter(ui.etiquette("100 %"))
  TXW.lblzoom.largeurfixe = 46
  ICONE(ruban, "zoomplus", "Zoom +", "Agrandir", @TX_CMD_ZOOM_PLUS)
  && barre d'information du document
  locale info = page:ajouter(ui.rangee())
  info.ancrage = "haut"
  info.marge = 2
  info.espacement = 8
  TXW.docs = info:ajouter(ui.combo())
  TXW.docs.largeurfixe = 260
  TXW.docs.infobulle = "Documents de texte ouverts"
  TXW.docs.surselection = @TX_UI_DOC
  TXW.info = info:ajouter(ui.etiquette(""))
  TXW.info.poids = 1
  TXW.info.couleur = "#94A3B8"
  && la page : la toile prend le focus au clic et reçoit le clavier (saisie directe)
  TXW.toile = page:ajouter(ui.toile{mode = "lecture", clavier = vrai})
  TXW.toile.ancrage = "centre"
  TXW.toile.sursaisie = @TX_CLAVIER
  TXW.toile.surtouchebas = @TX_CLAVIER
  TXW.toile.surboutonbas = @TX_SOURIS_BAS
  TXW.toile.surboutonhaut = @TX_SOURIS_HAUT
  TXW.toile.surdeplacement = @TX_SOURIS_DEPLACE
  TXW.toile.surdoubleclic = @TX_DOUBLECLIC
  TXW.toile.surclicdroit = @TX_CLIC_DROIT
  TXW.toile.surmolette = @TX_MOLETTE
  TXW.toile.surredimension = @TX_REDIM
  TXW.toile.surselection = @TX_MENU_CONTEXTE
  TXS.vue = {defil = 0, zoom = (REG.zoom_texte ou 100) / 100, w = 800, h = 600}
  TXS.marques = faux
  TXS.reperes = vrai
  TXS.version_styles = 0
  TXS.docs = {}
retourner

procedure SEPARE(r)
  locale s = r:ajouter(ui.etiquette("│"))
  s.couleur = "#475569"
retourner

&& ------------------------------------------------------------------ documents ouverts

procedure TX_OUVRIR_DOC(doc)
  inserer(TXS.docs, doc)
  TX_ACTIVER(doc)
  TX_LISTE_DOCS()
retourner

procedure TX_LISTE_DOCS()
  TXW.docs:vider()
  pour chaque d dans TXS.docs
    TXW.docs:ajouter(sisinon(d.modifie, "● ", "") + d.titre)
  suivant
  locale i = INDEX_DE(TXS.docs, TXS.doc)
  si i > 0
    TXS.liste_maj = vrai
    TXW.docs:selectionner(i)
    TXS.liste_maj = faux
  finsi
retourner

procedure TX_UI_DOC(ev)
  si TXS.liste_maj
    retourner
  finsi
  locale i = TXW.docs:selection()
  si i <> nul et i >= 1 et i <= #TXS.docs et TXS.docs[i] <> TXS.doc
    TX_ACTIVER(TXS.docs[i])
  finsi
retourner

procedure TX_ACTIVER(doc)
  TXS.doc = doc
  TXS.sel = {a = POS(1, 0), c = POS(1, 0)}
  TXS.xvoulu = nul
  TXS.frappe_style = nul
  TXS.vue.defil = 0
  TX_RECALCULER()
  TX_AFFICHER()
  TX_UI_ETAT()
  TITRE_FENETRE()
retourner

procedure TX_FERMER_DOC(doc)
  locale i = INDEX_DE(TXS.docs, doc)
  si i > 0
    retirer(TXS.docs, i)
  finsi
  si #TXS.docs = 0
    inserer(TXS.docs, TX_NOUVEAU("Sans titre"))
  finsi
  TX_ACTIVER(TXS.docs[min(max(i, 1), #TXS.docs)])
  TX_LISTE_DOCS()
retourner

&& ------------------------------------------------------------------ affichage

procedure TX_RECALCULER()
  locale t0 = systeme.horloge()
  TX_PAGINER(TXS.doc)
  TXS.duree = systeme.horloge() - t0
retourner

fonction TX_ECHELLE()
retourner TXS.vue.zoom * 1.3333

fonction TX_HAUT_PAGE(k)
  && ordonnée (pixels, avant défilement) du haut de la page k
  locale e = TX_ECHELLE()
retourner 20 + (k - 1) * (TXS.doc.geo.H * e + 24)

fonction TX_HAUTEUR_TOTALE()
  locale e = TX_ECHELLE()
retourner 40 + #TXS.doc.pages * (TXS.doc.geo.H * e + 24)

fonction TX_GAUCHE_PAGE()
  locale e = TX_ECHELLE()
retourner max(16, (TXS.vue.w - 14 - TXS.doc.geo.W * e) / 2)

procedure TX_AFFICHER()
  && dessine les pages visibles et la barre de défilement
  locale w = TXW.toile.largeur, h = TXW.toile.hauteur
  si w = nul ou w < 50
    w = 900
    h = 600
  finsi
  si TXS.dim_w <> w ou TXS.dim_h <> h
    TXW.toile:dimensions(w, h)
    TXS.dim_w = w
    TXS.dim_h = h
  finsi
  TXS.vue.w = w
  TXS.vue.h = h
  locale doc = TXS.doc
  si doc = nul
    retourner
  finsi
  locale e = TX_ECHELLE()
  locale totale = TX_HAUTEUR_TOTALE()
  TXS.vue.defil = BORNER(TXS.vue.defil, 0, max(0, totale - h))
  locale d = TXS.vue.defil
  locale x0 = TX_GAUCHE_PAGE()
  locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + w + "' height='" + h + "' viewBox='0 0 " + w + " " + h + "'>"}
  inserer(l, "<rect x='0' y='0' width='" + w + "' height='" + h + "' fill='" + sisinon(REG.sombre, "#3A404A", "#C9CED6") + "'/>")
  pour k = 1 a #doc.pages
    locale yt = TX_HAUT_PAGE(k) - d
    locale hp = doc.geo.H * e
    si yt + hp >= 0 et yt <= h
      inserer(l, "<rect x='" + F2(x0 + 3) + "' y='" + F2(yt + 4) + "' width='" + F2(doc.geo.W * e) + "' height='" + F2(hp) + "' fill='#000000' fill-opacity='0.25'/>")
      inserer(l, "<g transform='translate(" + F2(x0) + "," + F2(yt) + ") scale(" + chaine(arrondi(e * 10000) / 10000) + ")'>")
      inserer(l, TX_CORPS_VISIBLE(doc, k, (0 - yt) / e - 4, (h - yt) / e + 4))
      inserer(l, TX_SVG_SURCOUCHE(doc, k))
      inserer(l, "</g>")
    finsi
  suivant
  && barre de défilement
  si totale > h
    locale hb = max(30, h * h / totale)
    locale yb = (h - hb) * d / max(1, totale - h)
    inserer(l, "<rect x='" + (w - 10) + "' y='0' width='10' height='" + h + "' fill='#000000' fill-opacity='0.12'/>")
    inserer(l, "<rect x='" + (w - 9) + "' y='" + F2(yb) + "' width='8' height='" + F2(hb) + "' rx='4' fill='#94A3B8'/>")
  finsi
  inserer(l, "</svg>")
  TXW.toile:chargersvg(joindre(l, ""))
retourner

procedure TX_UI_ETAT()
  && barre d'information et ruban (police, taille, style au curseur)
  locale doc = TXS.doc
  locale c = TXS.sel.c
  locale t = TX_TROUVER_LIGNE(doc, c)
  locale pg = sisinon(t = nul, 1, t.page)
  locale bl = doc.blocs[c.b]
  locale txt = "Page " + pg + " / " + #doc.pages + " · " + PLURIEL(TX_NB_MOTS(doc), "mot") + " · " + doc.page.format + sisinon(doc.page.paysage, " paysage", "")
  si bl <> nul et bl.genre = "p"
    locale r = TX_STYLE_FRAPPE()
    TXS.maj_ruban = vrai
    COMBO_FIXER(TXW.style, TXS.ordre_styles, bl.style ou "Normal", "tx.style")
    COMBO_FIXER(TXW.police, POLICES(), TX_CAR(bl, r, "police"), "tx.police")
    COMBO_FIXER(TXW.taille, TAILLES(), "" + TX_CAR(bl, r, "taille"), "tx.taille")
    TXS.maj_ruban = faux
    txt = txt + " · " + (bl.style ou "Normal")
  sinonsi bl <> nul
    txt = txt + " · " + sisinon(bl.genre = "tableau", "tableau (double-clic pour le modifier)", sisinon(bl.genre = "image", "image (double-clic : propriétés)", bl.genre))
  finsi
  UI_TEXTE(TXW.info, "tx.info", txt)
  UI_TEXTE(TXW.lblzoom, "tx.zoom", arrondi(TXS.vue.zoom * 100) + " %")
  STATUT_DROITE(sisinon(doc.chemin <> nul, doc.chemin, "non enregistré") + sisinon(doc.modifie, " · modifié", ""))
retourner

fonction TX_EST_MOT(m)
  pour chaque c dans caracteres(m)
    si minuscule(c) <> majuscule(c) ou (c >= "0" et c <= "9")
      retourner vrai
    finsi
  suivant
retourner faux

fonction TX_NB_MOTS(doc)
  && nombre de mots ; compté une fois par version de paragraphe
  locale n = 0
  pour chaque b dans doc.blocs
    si b.genre = "p"
      si b.mots_v = nul ou b.mots_v <> b.v
        locale k = 0
        && espaces insécables comprises ; seuls comptent les mots qui ont une lettre ou un chiffre
        && (« : », « « » ou « — » isolés ne sont pas des mots)
        locale t = remplacertexte(remplacertexte(P_TXT(b), car(160), " "), car(8239), " ")
        pour chaque m dans decouper(t, " ")
          si TX_EST_MOT(m)
            k += 1
          finsi
        suivant
        b.mots = k
        b.mots_v = b.v
      finsi
      n += b.mots
    finsi
  suivant
retourner n

procedure TX_MONTRER_CURSEUR()
  && fait défiler pour que le curseur soit visible
  locale t = TX_TROUVER_LIGNE(TXS.doc, TXS.sel.c)
  si t = nul
    retourner
  finsi
  locale e = TX_ECHELLE()
  locale y = TX_HAUT_PAGE(t.page) + t.it.y * e
  locale hl = max(14, (t.it.h ou (t.it.l.h ou 14)) * e)
  si t.it.genre = "ligne"
    hl = t.it.l.h * e
  finsi
  si y < TXS.vue.defil + 10
    TXS.vue.defil = y - 30
  sinonsi y + hl > TXS.vue.defil + TXS.vue.h - 10
    TXS.vue.defil = y + hl - TXS.vue.h + 40
  finsi
  TX_ZONE_SAISIE(t.page)
retourner

procedure TX_ZONE_SAISIE(k)
  && position du curseur pour la fenêtre de composition du système (accents, méthodes de saisie) ;
  && transmise seulement quand elle change
  locale cpos = TX_POSITION_ECRAN(TXS.doc, TXS.sel.c, k)
  si cpos = nul
    retourner
  finsi
  locale e = TX_ECHELLE()
  locale x = arrondi(TX_GAUCHE_PAGE() + cpos.x * e)
  locale y = arrondi(TX_HAUT_PAGE(k) - TXS.vue.defil + cpos.y * e)
  locale h = max(8, arrondi(cpos.h * e))
  locale cle = x + "," + y + "," + h
  si cle = TXS.zone_saisie
    retourner
  finsi
  TXS.zone_saisie = cle
  essayer
    TXW.toile:zonesaisie(x, y, 2, h)
  capturer e
  finessayer
retourner

procedure TX_RAFRAICHIR(modif)
  && après une commande : (re)mise en page si modif, défilement, dessin, ruban
  si modif
    TXS.doc.modifie = vrai
    TXS.doc.version = (TXS.doc.version ou 0) + 1
    && frappe ou effacement dans un paragraphe dont le nombre de lignes ne change pas :
    && seules ses lignes sont recalculées, la pagination est conservée
    si TXS.bloc_modifie = nul ou non TX_MAJ_PARAGRAPHE(TXS.doc, TXS.bloc_modifie)
      TX_RECALCULER()
    finsi
  finsi
  TXS.bloc_modifie = nul
  TX_MONTRER_CURSEUR()
  TX_AFFICHER()
  TX_UI_ETAT()
  si modif et non TXS.titre_modifie
    TX_LISTE_DOCS()
    TXS.titre_modifie = vrai
  finsi
retourner

&& ------------------------------------------------------------------ annulation

procedure TX_MEMO(genre)
  && instantané avant modification (les frappes successives sont regroupées)
  locale doc = TXS.doc
  si genre = "frappe" et TXS.dernier_memo = "frappe"
    retourner
  finsi
  inserer(doc.annuler, {blocs = TX_COPIE_BLOCS(doc.blocs), sel = COPIE(TXS.sel), notes = COPIE(doc.notes)})
  si #doc.annuler > 100
    retirer(doc.annuler, 1)
  finsi
  doc.retablir = {}
  TXS.dernier_memo = genre
retourner

fonction TX_COPIE_BLOCS(blocs)
  && copie des blocs sans les caches de mise en page
  locale r = {}
  pour chaque b dans blocs
    locale c = {}
    pour chaque k, v dans b
      si k <> "CACHE" et k <> "FICHIER"
        c[k] = COPIE(v)
      finsi
    suivant
    c.donnees = b.donnees
    inserer(r, c)
  suivant
retourner r

procedure TX_CMD_ANNULER(ev)
  TXS.doc.page_v = TX_VERSION()
  locale doc = TXS.doc
  si #doc.annuler = 0
    STATUT("Rien à annuler.")
    retourner
  finsi
  inserer(doc.retablir, {blocs = TX_COPIE_BLOCS(doc.blocs), sel = COPIE(TXS.sel), notes = COPIE(doc.notes)})
  locale s = retirer(doc.annuler)
  doc.blocs = s.blocs
  doc.notes = s.notes
  TXS.sel = s.sel
  TXS.dernier_memo = nul
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_RETABLIR(ev)
  TXS.doc.page_v = TX_VERSION()
  locale doc = TXS.doc
  si #doc.retablir = 0
    STATUT("Rien à rétablir.")
    retourner
  finsi
  inserer(doc.annuler, {blocs = TX_COPIE_BLOCS(doc.blocs), sel = COPIE(TXS.sel), notes = COPIE(doc.notes)})
  locale s = retirer(doc.retablir)
  doc.blocs = s.blocs
  doc.notes = s.notes
  TXS.sel = s.sel
  TXS.dernier_memo = nul
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ édition élémentaire

fonction TX_STYLE_FRAPPE()
  && propriétés pour le texte tapé : celles réglées au ruban, sinon celles du caractère précédent
  si TXS.frappe_style <> nul
    retourner TXS.frappe_style
  finsi
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl = nul ou bl.genre <> "p"
    retourner {}
  finsi
  locale st = PROPS_SANS_TEXTE(P_PROPS_A(bl, TXS.sel.c.o))
  st.champ = nul
  st.note = nul
retourner st

procedure TX_SUPPRIMER_SELECTION()
  && retire le contenu sélectionné (texte et blocs) ; le curseur se place au début
  locale doc = TXS.doc
  si SEL_VIDE(TXS.sel)
    retourner
  finsi
  locale bd = SEL_BORNES(TXS.sel)
  locale d = bd.d, f = bd.z
  si d.b = f.b
    locale bl = doc.blocs[d.b]
    si bl.genre = "p"
      P_SUPPRIMER(bl, d.o, f.o)
    sinon
      retirer(doc.blocs, d.b)
      inserer(doc.blocs, TX_PARA("Normal", ""), d.b)
      d = POS(d.b, 0)
    finsi
  sinon
    locale premier = doc.blocs[d.b]
    locale dernier = doc.blocs[f.b]
    locale reste = nul
    si dernier.genre = "p"
      reste = P_EXTRAIRE(dernier, f.o, P_LONG(dernier))
    finsi
    pour k = f.b a d.b + 1 pas -1
      retirer(doc.blocs, k)
    suivant
    si premier.genre = "p"
      P_SUPPRIMER(premier, d.o, P_LONG(premier))
      si reste <> nul
        P_INSERER_RUNS(premier, d.o, reste)
      finsi
    sinon
      retirer(doc.blocs, d.b)
      locale np = TX_PARA("Normal", "")
      si reste <> nul
        np.runs = reste
        P_NORMALISER(np)
      finsi
      inserer(doc.blocs, np, d.b)
      d = POS(d.b, 0)
    finsi
  finsi
  TXS.sel = {a = d, c = d}
retourner

procedure TX_INSERER_TEXTE(texte)
  && insère du texte au curseur (sauts de ligne : nouveaux paragraphes)
  locale doc = TXS.doc
  TX_SUPPRIMER_SELECTION()
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  si bl.genre <> "p"
    && sur un objet : nouveau paragraphe après lui
    inserer(doc.blocs, TX_PARA("Normal", ""), c.b + 1)
    c = POS(c.b + 1, 0)
    bl = doc.blocs[c.b]
  finsi
  locale props = TX_STYLE_FRAPPE()
  locale lignes = decouper(remplacertexte(texte, car(13), ""), car(10))
  pour i = 1 a #lignes
    si i > 1
      TX_SCINDER()
      c = TXS.sel.c
      bl = doc.blocs[c.b]
    finsi
    si lignes[i] <> ""
      P_INSERER(bl, c.o, lignes[i], props)
      c = POS(c.b, c.o + #lignes[i])
      TXS.sel = {a = c, c = c}
    finsi
  suivant
  TXS.frappe_style = nul
retourner

procedure TX_SCINDER()
  && Entrée : coupe le paragraphe au curseur
  locale doc = TXS.doc
  TX_SUPPRIMER_SELECTION()
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  si bl.genre <> "p"
    inserer(doc.blocs, TX_PARA("Normal", ""), c.b + 1)
    TXS.sel = {a = POS(c.b + 1, 0), c = POS(c.b + 1, 0)}
    retourner
  finsi
  && Entrée sur un élément de liste vide : fin de la liste
  si bl.liste <> nul et P_LONG(bl) = 0
    bl.liste = nul
    bl.v = TX_VERSION()
    retourner
  finsi
  locale fin_ = P_EXTRAIRE(bl, c.o, P_LONG(bl))
  locale props = PROPS_SANS_TEXTE(P_PROPS_A(bl, c.o))
  P_SUPPRIMER(bl, c.o, P_LONG(bl))
  locale np = P_COPIE_VIDE(bl)
  locale st = TX_STYLES()[bl.style ou "Normal"]
  si c.o = P_LONG(bl) et st <> nul et st.suivant <> nul et st.suivant <> bl.style
    np = {genre = "p", style = st.suivant, runs = {}}
    props = {}
  finsi
  si #fin_ = 0
    locale r = COPIE(props)
    r.t = ""
    fin_ = {r}
  finsi
  np.runs = fin_
  P_NORMALISER(np)
  inserer(doc.blocs, np, c.b + 1)
  TXS.sel = {a = POS(c.b + 1, 0), c = POS(c.b + 1, 0)}
retourner

procedure TX_EFFACER_ARRIERE()
  locale doc = TXS.doc
  si non SEL_VIDE(TXS.sel)
    TX_SUPPRIMER_SELECTION()
    retourner
  finsi
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  si bl.genre <> "p"
    retirer(doc.blocs, c.b)
    si #doc.blocs = 0
      inserer(doc.blocs, TX_PARA("Normal", ""))
    finsi
    locale nb = max(1, c.b - 1)
    TXS.sel = {a = POS(nb, P_LONG(doc.blocs[nb])), c = POS(nb, P_LONG(doc.blocs[nb]))}
    retourner
  finsi
  si c.o > 0
    P_SUPPRIMER(bl, c.o - 1, c.o)
    TXS.sel = {a = POS(c.b, c.o - 1), c = POS(c.b, c.o - 1)}
    retourner
  finsi
  && début de paragraphe : d'abord retirer la puce ou le retrait, puis fusionner
  si bl.liste <> nul
    bl.liste = nul
    bl.v = TX_VERSION()
    retourner
  finsi
  si c.b = 1
    retourner
  finsi
  locale prec = doc.blocs[c.b - 1]
  si prec.genre <> "p"
    retirer(doc.blocs, c.b - 1)
    TXS.sel = {a = POS(c.b - 1, 0), c = POS(c.b - 1, 0)}
    retourner
  finsi
  locale n = P_LONG(prec)
  P_INSERER_RUNS(prec, n, bl.runs)
  retirer(doc.blocs, c.b)
  TXS.sel = {a = POS(c.b - 1, n), c = POS(c.b - 1, n)}
retourner

procedure TX_EFFACER_AVANT()
  locale doc = TXS.doc
  si non SEL_VIDE(TXS.sel)
    TX_SUPPRIMER_SELECTION()
    retourner
  finsi
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  si bl.genre <> "p"
    retirer(doc.blocs, c.b)
    si #doc.blocs = 0
      inserer(doc.blocs, TX_PARA("Normal", ""))
    finsi
    locale nb = min(c.b, #doc.blocs)
    TXS.sel = {a = POS(nb, 0), c = POS(nb, 0)}
    retourner
  finsi
  si c.o < P_LONG(bl)
    P_SUPPRIMER(bl, c.o, c.o + 1)
    retourner
  finsi
  si c.b >= #doc.blocs
    retourner
  finsi
  locale suiv = doc.blocs[c.b + 1]
  si suiv.genre <> "p"
    retirer(doc.blocs, c.b + 1)
    retourner
  finsi
  P_INSERER_RUNS(bl, c.o, suiv.runs)
  retirer(doc.blocs, c.b + 1)
retourner

&& ------------------------------------------------------------------ déplacements

fonction TX_LONG_BLOC(b)
  locale bl = TXS.doc.blocs[b]
  si bl = nul
    retourner 0
  finsi
retourner P_LONG(bl)

fonction TX_GAUCHE_POS(c, mot)
  si c.o > 0
    si mot
      locale txt = P_TXT(TXS.doc.blocs[c.b])
      locale o = c.o
      tantque o > 0 et souschaine(txt, o, 1) = " "
        o -= 1
      fintantque
      tantque o > 0 et souschaine(txt, o, 1) <> " "
        o -= 1
      fintantque
      retourner POS(c.b, o)
    finsi
    retourner POS(c.b, c.o - 1)
  finsi
  si c.b > 1
    retourner POS(c.b - 1, TX_LONG_BLOC(c.b - 1))
  finsi
retourner c

fonction TX_DROITE_POS(c, mot)
  locale n = TX_LONG_BLOC(c.b)
  si c.o < n
    si mot
      locale txt = P_TXT(TXS.doc.blocs[c.b])
      locale o = c.o
      tantque o < n et souschaine(txt, o + 1, 1) <> " "
        o += 1
      fintantque
      tantque o < n et souschaine(txt, o + 1, 1) = " "
        o += 1
      fintantque
      retourner POS(c.b, o)
    finsi
    retourner POS(c.b, c.o + 1)
  finsi
  si c.b < #TXS.doc.blocs
    retourner POS(c.b + 1, 0)
  finsi
retourner c

fonction TX_VERTICAL_POS(c, sens, saut)
  && ligne au-dessus (sens = -1) ou au-dessous (+1), à la même abscisse ; saut : pixels (page préc./suiv.)
  locale doc = TXS.doc
  locale t = TX_TROUVER_LIGNE(doc, c)
  si t = nul
    retourner c
  finsi
  locale e = TX_ECHELLE()
  locale pc = TX_POSITION_ECRAN(doc, c, t.page)
  locale x = sisinon(TXS.xvoulu <> nul, TXS.xvoulu, sisinon(pc = nul, t.it.x, pc.x))
  TXS.xvoulu = x
  locale yabs = TX_HAUT_PAGE(t.page) + (t.it.y + sisinon(t.it.genre = "ligne", t.it.l.h / 2, 4)) * e
  locale h = sisinon(t.it.genre = "ligne", t.it.l.h, 12) * e
  locale cible = yabs + sens * sisinon(saut <> nul, saut, h * 0.75 + 2)
  && cherche l'élément le plus proche dans le sens voulu
  locale meilleur = nul
  locale dist = 1e12
  pour k = 1 a #doc.pages
    locale ytop = TX_HAUT_PAGE(k)
    pour chaque it dans doc.pages[k].items
      si it.genre = "ligne" ou it.genre = "rang" ou it.genre = "image" ou it.genre = "filet" ou it.genre = "saut"
        locale hy = sisinon(it.genre = "ligne", it.l.h, it.h)
        locale ym = ytop + (it.y + hy / 2) * e
        locale ok = sisinon(sens < 0, ym < yabs - 1, ym > yabs + 1)
        si ok
          locale dd = abs(ym - cible)
          si saut = nul
            dd = abs(ym - yabs)
          finsi
          si dd < dist
            dist = dd
            meilleur = it
          finsi
        finsi
      finsi
    suivant
  suivant
  si meilleur = nul
    retourner sisinon(sens < 0, POS(1, 0), POS(#doc.blocs, TX_LONG_BLOC(#doc.blocs)))
  finsi
  si meilleur.genre <> "ligne"
    retourner POS(meilleur.b, 0)
  finsi
retourner POS(meilleur.b, TX_O_DANS_LIGNE(doc, doc.blocs[meilleur.b], meilleur.l, x - meilleur.x))

fonction TX_DEBUT_LIGNE(c, fin_)
  locale t = TX_TROUVER_LIGNE(TXS.doc, c)
  si t = nul ou t.it.genre <> "ligne"
    retourner c
  finsi
  si fin_
    locale ln = t.it.l
    locale o = ln.o1
    si #ln.m > 0 et (ln.m[#ln.m].genre = "esp" ou ln.m[#ln.m].genre = "nl") et o < TX_LONG_BLOC(c.b)
      o -= 1
    finsi
    retourner POS(c.b, o)
  finsi
retourner POS(c.b, t.it.l.o0)

procedure TX_DEPLACER(nouvelle, etendre)
  si etendre
    TXS.sel = {a = TXS.sel.a, c = nouvelle}
  sinon
    TXS.sel = {a = nouvelle, c = nouvelle}
  finsi
  TXS.frappe_style = nul
  TXS.dernier_memo = nul
retourner

&& ------------------------------------------------------------------ clavier

procedure TX_CLAVIER(ev)
  && sursaisie et surtouchebas de la toile : les gestionnaires pouvant s'exécuter dans le désordre,
  && on lit la file des frappes de la toile, qui garde l'ordre de saisie ; le premier gestionnaire
  && traite tout, les suivants la trouvent vide. Les caractères consécutifs sont insérés d'un coup.
  locale fs = {}
  essayer
    fs = TXW.toile:frappes()
  capturer e
    retourner
  finessayer
  locale tampon = {}
  pour chaque f dans fs
    si f.genre = "texte"
      inserer(tampon, f.texte)
    sinon
      si #tampon > 0
        TX_FRAPPE(joindre(tampon, ""), "frappe")
        tampon = {}
      finsi
      si f.genre = "collage"
        TX_COLLAGE(f.texte)
      sinon
        TX_TOUCHE({touche = f.touche, modificateurs = f.modificateurs, repetition = f.repetition, file = vrai})
      finsi
    finsi
  suivant
  si #tampon > 0
    TX_FRAPPE(joindre(tampon, ""), "frappe")
  finsi
retourner

procedure TX_FRAPPE(ajout, genre)
  && texte tapé (genre « frappe » : regroupé pour l'annulation) ou collé, inséré au curseur
  si ajout = nul ou ajout = ""
    retourner
  finsi
  TX_MEMO(genre ou "frappe")
  si SEL_VIDE(TXS.sel) et non contient(ajout, car(10)) et TXS.doc.blocs[TXS.sel.c.b].genre = "p"
    TXS.bloc_modifie = TXS.sel.c.b
  finsi
  TX_INSERER_TEXTE(ajout)
  TXS.xvoulu = nul
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_COLLAGE(t)
  && Cmd+V : texte du presse-papiers du système
  t = remplacertexte(t ou "", car(13) + car(10), car(10))
  t = remplacertexte(t, car(13), car(10))
  si t = ""
    retourner
  finsi
  si TXS.presse <> nul et t = TXS.presse.texte
    && collage d'un contenu copié dans Popcorn : mise en forme conservée
    TX_COLLER_INTERNE()
    retourner
  finsi
  TX_FRAPPE(t, "colle")
retourner

procedure TX_TOUCHE(ev)
  locale m = MODS(ev)
  locale t = ev.touche
  locale K = TOUCHES()
  si m.cmd
    faire cas
    cas t = 98
      TX_CMD_GRAS(nul)
    cas t = 105
      TX_CMD_ITALIQUE(nul)
    cas t = 117
      TX_CMD_SOULIGNE(nul)
    cas t = 122
      TX_CMD_ANNULER(nul)
    cas t = 121
      TX_CMD_RETABLIR(nul)
    cas t = 97
      TX_CMD_TOUT(nul)
    cas t = 99
      TX_CMD_COPIER(nul)
    cas t = 120
      TX_CMD_COUPER(nul)
    cas t = 108
      TX_CMD_AL_G(nul)
    cas t = 101
      TX_CMD_AL_C(nul)
    cas t = 114
      TX_CMD_AL_D(nul)
    cas t = 106
      TX_CMD_AL_J(nul)
    cas t = 102
      TX_CMD_RECHERCHER(nul)
    cas t = 104
      TX_CMD_REMPLACER(nul)
    cas t = 115
      TX_CMD_ENREGISTRER(nul)
    cas t = 112
      TX_CMD_IMPRIMER(nul)
    cas t = 110
      TX_CMD_NOUVEAU(nul)
    cas t = 111
      CMD_OUVRIR(nul)
    cas t = K.entree
      TX_CMD_SAUT_PAGE(nul)
    cas t = K.debut
      TX_DEPLACER(POS(1, 0), m.maj)
      TX_RAFRAICHIR(faux)
    cas t = K.fin
      TX_DEPLACER(POS(#TXS.doc.blocs, TX_LONG_BLOC(#TXS.doc.blocs)), m.maj)
      TX_RAFRAICHIR(faux)
    cas t = K.gauche
      TX_DEPLACER(TX_GAUCHE_POS(TXS.sel.c, vrai), m.maj)
      TX_RAFRAICHIR(faux)
    cas t = K.droite
      TX_DEPLACER(TX_DROITE_POS(TXS.sel.c, vrai), m.maj)
      TX_RAFRAICHIR(faux)
    cas t = 61 ou t = 43
      TX_CMD_ZOOM_PLUS(nul)
    cas t = 45
      TX_CMD_ZOOM_MOINS(nul)
    fincas
    && raccourcis communs (Cmd+K, Cmd+1..5, Cmd+Q...) : la touche remonte aussi à la fenêtre
    && (TOUCHE_FENETRE) ; inutile de les traiter ici quand elle vient de la file de la toile
    si non ev.file
      TOUCHE_GLOBALE(ev)
    finsi
    retourner
  finsi
  locale x_garde = faux
  faire cas
  cas t = K.retour
    TX_MEMO("efface")
    si SEL_VIDE(TXS.sel) et TXS.sel.c.o > 0 et TXS.doc.blocs[TXS.sel.c.b].genre = "p"
      TXS.bloc_modifie = TXS.sel.c.b
    finsi
    TX_EFFACER_ARRIERE()
    TX_RAFRAICHIR(vrai)
  cas t = K.suppr
    TX_MEMO("efface")
    si SEL_VIDE(TXS.sel) et TXS.doc.blocs[TXS.sel.c.b].genre = "p" et TXS.sel.c.o < P_LONG(TXS.doc.blocs[TXS.sel.c.b])
      TXS.bloc_modifie = TXS.sel.c.b
    finsi
    TX_EFFACER_AVANT()
    TX_RAFRAICHIR(vrai)
  cas t = K.entree ou t = K.pave_entree
    TX_MEMO("entree")
    si m.maj
      TX_INSERER_TEXTE_BRUT(car(10))
    sinon
      TX_SCINDER()
    finsi
    TX_RAFRAICHIR(vrai)
  cas t = K.tab
    si TXS.sel.c.b > 0 et TXS.doc.blocs[TXS.sel.c.b].liste <> nul et TXS.sel.c.o = 0
      si m.maj
        TX_CMD_RETRAIT_MOINS(nul)
      sinon
        TX_CMD_RETRAIT_PLUS(nul)
      finsi
    sinon
      TX_MEMO("frappe")
      TX_INSERER_TEXTE_BRUT(car(9))
      TX_RAFRAICHIR(vrai)
    finsi
    TXW.toile:focus()
  cas t = K.gauche
    si non SEL_VIDE(TXS.sel) et non m.maj
      TX_DEPLACER(SEL_BORNES(TXS.sel).d, faux)
    sinon
      TX_DEPLACER(TX_GAUCHE_POS(TXS.sel.c, faux), m.maj)
    finsi
    TX_RAFRAICHIR(faux)
  cas t = K.droite
    si non SEL_VIDE(TXS.sel) et non m.maj
      TX_DEPLACER(SEL_BORNES(TXS.sel).z, faux)
    sinon
      TX_DEPLACER(TX_DROITE_POS(TXS.sel.c, faux), m.maj)
    finsi
    TX_RAFRAICHIR(faux)
  cas t = K.haut
    locale np = TX_VERTICAL_POS(TXS.sel.c, -1, nul)
    TX_DEPLACER(np, m.maj)
    x_garde = vrai
    TX_RAFRAICHIR(faux)
  cas t = K.bas
    locale np = TX_VERTICAL_POS(TXS.sel.c, 1, nul)
    TX_DEPLACER(np, m.maj)
    x_garde = vrai
    TX_RAFRAICHIR(faux)
  cas t = K.pageh
    locale np = TX_VERTICAL_POS(TXS.sel.c, -1, TXS.vue.h * 0.9)
    TXS.vue.defil -= TXS.vue.h * 0.9
    TX_DEPLACER(np, m.maj)
    x_garde = vrai
    TX_RAFRAICHIR(faux)
  cas t = K.pageb
    locale np = TX_VERTICAL_POS(TXS.sel.c, 1, TXS.vue.h * 0.9)
    TXS.vue.defil += TXS.vue.h * 0.9
    TX_DEPLACER(np, m.maj)
    x_garde = vrai
    TX_RAFRAICHIR(faux)
  cas t = K.debut
    TX_DEPLACER(TX_DEBUT_LIGNE(TXS.sel.c, faux), m.maj)
    TX_RAFRAICHIR(faux)
  cas t = K.fin
    TX_DEPLACER(TX_DEBUT_LIGNE(TXS.sel.c, vrai), m.maj)
    TX_RAFRAICHIR(faux)
  cas t = K.echap
    TX_DEPLACER(TXS.sel.c, faux)
    TX_RAFRAICHIR(faux)
  cas t = K.f7
    TX_CMD_ORTHOGRAPHE(nul)
  autrement
    si non ev.file
      TOUCHE_GLOBALE(ev)
    finsi
  fincas
  si non x_garde
    TXS.xvoulu = nul
  finsi
retourner

procedure TX_INSERER_TEXTE_BRUT(c)
  && caractère inséré tel quel (tabulation, saut de ligne)
  TX_SUPPRIMER_SELECTION()
  locale p = TXS.doc.blocs[TXS.sel.c.b]
  si p.genre <> "p"
    retourner
  finsi
  P_INSERER(p, TXS.sel.c.o, c, TX_STYLE_FRAPPE())
  locale np = POS(TXS.sel.c.b, TXS.sel.c.o + 1)
  TXS.sel = {a = np, c = np}
retourner

&& ------------------------------------------------------------------ souris

fonction TX_POINT(ev)
  && position dans le document d'un point de la toile : {k (page), x, y (points)} ou nul
  locale sc = TXW.toile:versscene(ev.x, ev.y)
  locale sx = sc.x, sy = sc.y
  locale e = TX_ECHELLE()
  locale x0 = TX_GAUCHE_PAGE()
  locale doc = TXS.doc
  locale meilleur = 1
  pour k = 1 a #doc.pages
    locale yt = TX_HAUT_PAGE(k) - TXS.vue.defil
    si sy >= yt - 12
      meilleur = k
    finsi
  suivant
  locale yt = TX_HAUT_PAGE(meilleur) - TXS.vue.defil
retourner {k = meilleur, x = (sx - x0) / e, y = (sy - yt) / e, sx = sx, sy = sy}

fonction TX_POS_DU_POINT(pt)
  && position (bloc, décalage) la plus proche d'un point d'une page
  locale doc = TXS.doc
  locale page = doc.pages[pt.k]
  locale meilleur = nul
  locale dist = 1e12
  pour chaque it dans page.items
    si it.genre = "ligne" ou it.genre = "rang" ou it.genre = "image" ou it.genre = "filet" ou it.genre = "saut"
      locale h = sisinon(it.genre = "ligne", it.l.h, max(8, it.h))
      locale d = 0
      si pt.y < it.y
        d = it.y - pt.y
      sinonsi pt.y > it.y + h
        d = pt.y - it.y - h
      finsi
      && colonnes : la distance horizontale départage
      si pt.x < it.x - 20
        d += (it.x - pt.x) / 4
      finsi
      si d < dist
        dist = d
        meilleur = it
      finsi
    finsi
  suivant
  si meilleur = nul
    retourner POS(#doc.blocs, TX_LONG_BLOC(#doc.blocs))
  finsi
  si meilleur.genre <> "ligne"
    retourner POS(meilleur.b, 0)
  finsi
retourner POS(meilleur.b, TX_O_DANS_LIGNE(doc, doc.blocs[meilleur.b], meilleur.l, pt.x - meilleur.x))

procedure TX_SOURIS_BAS(ev)
  && le clic donne le focus à la toile (option clavier) : rien à faire ici
  si ev.bouton <> nul et ev.bouton <> "gauche" et ev.bouton <> "left"
    retourner
  finsi
  locale pt = TX_POINT(ev)
  && barre de défilement
  si pt.sx >= TXS.vue.w - 12
    TXS.glisse_barre = vrai
    fen.suivisouris = vrai
    TX_BARRE_VERS(pt.sy)
    retourner
  finsi
  locale m = MODS(ev)
  locale pos_ = TX_POS_DU_POINT(pt)
  TX_DEPLACER(pos_, m.maj)
  TXS.glisse = vrai
  fen.suivisouris = vrai
  TX_RAFRAICHIR(faux)
retourner

procedure TX_BARRE_VERS(sy)
  locale totale = TX_HAUTEUR_TOTALE()
  TXS.vue.defil = BORNER(sy / max(1, TXS.vue.h) * totale - TXS.vue.h / 2, 0, max(0, totale - TXS.vue.h))
  TX_AFFICHER()
retourner

procedure TX_SOURIS_DEPLACE(ev)
  si TXS.glisse_barre
    TX_BARRE_VERS(TX_POINT(ev).sy)
    retourner
  finsi
  si non TXS.glisse
    retourner
  finsi
  locale pt = TX_POINT(ev)
  locale pos_ = TX_POS_DU_POINT(pt)
  si non POS_EGALES(pos_, TXS.sel.c)
    TXS.sel = {a = TXS.sel.a, c = pos_}
    && défilement pendant la sélection
    si pt.sy < 10
      TXS.vue.defil -= 24
    sinonsi pt.sy > TXS.vue.h - 10
      TXS.vue.defil += 24
    finsi
    TX_AFFICHER()
  finsi
retourner

procedure TX_SOURIS_HAUT(ev)
  && fin du glisser : la position du relâchement fait foi (le dernier mouvement peut être
  && traité après le relâchement, ou pas du tout)
  si TXS.glisse et ev.x <> nul
    locale pos_ = TX_POS_DU_POINT(TX_POINT(ev))
    si pos_ <> nul et non POS_EGALES(pos_, TXS.sel.c)
      TXS.sel = {a = TXS.sel.a, c = pos_}
      TX_AFFICHER()
    finsi
  finsi
  TXS.glisse = faux
  TXS.glisse_barre = faux
  fen.suivisouris = faux
  TX_UI_ETAT()
  TXW.toile:focus()
retourner

procedure TX_DOUBLECLIC(ev)
  && double-clic : sélectionne le mot ; sur un tableau ou une image : propriétés
  locale c = TXS.sel.c
  locale bl = TXS.doc.blocs[c.b]
  si bl.genre = "tableau"
    TX_DIALOGUE_TABLEAU(c.b)
    retourner
  finsi
  si bl.genre = "image"
    TX_DIALOGUE_IMAGE(c.b)
    retourner
  finsi
  si bl.genre <> "p"
    retourner
  finsi
  locale txt = P_TXT(bl)
  locale a = c.o, b = c.o
  tantque a > 0 et non contient(" .,;:!?()«»\"'" + car(9) + car(160) + car(8239), souschaine(txt, a, 1))
    a -= 1
  fintantque
  tantque b < #txt et non contient(" .,;:!?()«»\"'" + car(9) + car(160) + car(8239), souschaine(txt, b + 1, 1))
    b += 1
  fintantque
  TXS.sel = {a = POS(c.b, a), c = POS(c.b, b)}
  TX_RAFRAICHIR(faux)
  TXW.toile:focus()
retourner

procedure TX_MOLETTE(ev)
  locale m = MODS(ev)
  si m.cmd
    si ev.dy > 0
      TX_CMD_ZOOM_PLUS(nul)
    sinon
      TX_CMD_ZOOM_MOINS(nul)
    finsi
    retourner
  finsi
  TXS.vue.defil -= (ev.dy ou 0) * 60
  TX_AFFICHER()
retourner

procedure TX_CLIC_DROIT(ev)
  && sur un mot souligné, les propositions d'orthographe viennent en tête (texte_ortho.prg)
  locale menu = ORTHO_MENU(ev)
  pour chaque x dans {"Couper", "Copier", "Coller", "-", "Police…", "Paragraphe…", "Puces et numérotation…", "Bordures et trame…", "-", "Insérer un lien…", "Insérer un tableau…", "Insérer une note de bas de page", "-", "Sélectionner tout"}
    inserer(menu, x)
  suivant
  TXW.toile:menucontextuel(menu)
retourner

procedure TX_MENU_CONTEXTE(ev)
  locale c = ev.texte
  si c = nul ou c = ""
    retourner
  finsi
  si ORTHO_MENU_CHOIX(c)
    retourner
  finsi
  EXECUTER_LIBELLE("texte", c)
retourner

&& ------------------------------------------------------------------ presse-papiers

procedure TX_CMD_COPIER(ev)
  si SEL_VIDE(TXS.sel)
    retourner
  finsi
  locale bd = SEL_BORNES(TXS.sel)
  locale doc = TXS.doc
  locale blocs = {}
  locale textes = {}
  pour b = bd.d.b a bd.z.b
    locale bl = doc.blocs[b]
    si bl.genre = "p"
      locale a = sisinon(b = bd.d.b, bd.d.o, 0)
      locale z = sisinon(b = bd.z.b, bd.z.o, P_LONG(bl))
      locale c = P_COPIE_VIDE(bl)
      c.runs = P_EXTRAIRE(bl, a, z)
      si #c.runs = 0
        c.runs = {{t = ""}}
      finsi
      inserer(blocs, c)
      inserer(textes, souschaine(P_TXT(bl), a + 1, z - a))
    sinon
      inserer(blocs, TX_COPIE_BLOCS({bl})[1])
      inserer(textes, sisinon(bl.genre = "tableau", TX_TABLEAU_TEXTE(bl), ""))
    finsi
  suivant
  TXS.presse = {blocs = blocs, texte = joindre(textes, car(10))}
  PRESSE_PAPIERS(TXS.presse.texte)
  STATUT("Copié : " + PLURIEL(#TXS.presse.texte, "caractère"))
retourner

procedure TX_CMD_COUPER(ev)
  si SEL_VIDE(TXS.sel)
    retourner
  finsi
  TX_CMD_COPIER(nul)
  TX_MEMO("couper")
  TX_SUPPRIMER_SELECTION()
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_COLLER(ev)
  && collage depuis le menu : presse-papiers du système (contenu copié dans Popcorn : mise en forme gardée)
  locale t = LIRE_PRESSE_PAPIERS()
  si t <> nul et t <> ""
    TX_COLLAGE(t)
  sinonsi TXS.presse <> nul
    TX_COLLER_INTERNE()
  finsi
  TXW.toile:focus()
retourner

procedure TX_COLLER_INTERNE()
  locale doc = TXS.doc
  TX_MEMO("colle")
  TX_SUPPRIMER_SELECTION()
  locale blocs = TXS.presse.blocs
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  si #blocs = 1 et blocs[1].genre = "p" et bl.genre = "p"
    P_INSERER_RUNS(bl, c.o, blocs[1].runs)
    locale n = 0
    pour chaque r dans blocs[1].runs
      n += #r.t
    suivant
    TXS.sel = {a = POS(c.b, c.o + n), c = POS(c.b, c.o + n)}
  sinon
    && plusieurs blocs : coupe le paragraphe et insère entre les deux moitiés
    TX_SCINDER()
    locale ins = TXS.sel.c.b
    locale k = ins
    pour chaque x dans TX_COPIE_BLOCS(blocs)
      inserer(doc.blocs, x, k)
      k += 1
    suivant
    TXS.sel = {a = POS(k, 0), c = POS(k, 0)}
  finsi
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_TOUT(ev)
  TXS.sel = {a = POS(1, 0), c = POS(#TXS.doc.blocs, TX_LONG_BLOC(#TXS.doc.blocs))}
  TX_RAFRAICHIR(faux)
retourner

&& ------------------------------------------------------------------ mise en forme des caractères

procedure TX_APPLIQUER_CAR(cle, valeur, bascule)
  && applique une propriété de caractère à la sélection (ou au texte qui sera tapé)
  locale doc = TXS.doc
  si SEL_VIDE(TXS.sel)
    locale st = COPIE(TX_STYLE_FRAPPE())
    si bascule
      locale bl = doc.blocs[TXS.sel.c.b]
      valeur = non (st[majuscule(cle)] = vrai ou (bl.genre = "p" et st[majuscule(cle)] = nul et TX_CAR(bl, nul, cle) = vrai))
    finsi
    st[majuscule(cle)] = valeur
    TXS.frappe_style = st
    TX_UI_ETAT()
    STATUT("Mise en forme appliquée au texte qui sera tapé.")
    retourner
  finsi
  TX_MEMO("format")
  locale bd = SEL_BORNES(TXS.sel)
  si bascule
    && bascule : si tout le premier caractère l'a, on l'enlève
    locale bl = doc.blocs[bd.d.b]
    si bl.genre = "p"
      locale r = P_PROPS_A(bl, bd.d.o + 1)
      valeur = non (TX_CAR(bl, r, cle) = vrai)
    finsi
  finsi
  pour b = bd.d.b a bd.z.b
    locale bl = doc.blocs[b]
    si bl.genre = "p"
      locale a = sisinon(b = bd.d.b, bd.d.o, 0)
      locale z = sisinon(b = bd.z.b, bd.z.o, P_LONG(bl))
      P_APPLIQUER(bl, a, z, cle, valeur)
    finsi
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_GRAS(ev)
  TX_APPLIQUER_CAR("g", vrai, vrai)
retourner
procedure TX_CMD_ITALIQUE(ev)
  TX_APPLIQUER_CAR("i", vrai, vrai)
retourner
procedure TX_CMD_SOULIGNE(ev)
  TX_APPLIQUER_CAR("s", vrai, vrai)
retourner
procedure TX_CMD_BARRE(ev)
  TX_APPLIQUER_CAR("b", vrai, vrai)
retourner
procedure TX_CMD_EXPOSANT(ev)
  TX_APPLIQUER_CAR("pos", "sup", faux)
retourner
procedure TX_CMD_INDICE(ev)
  TX_APPLIQUER_CAR("pos", "sub", faux)
retourner
procedure TX_CMD_PETITES_MAJ(ev)
  TX_APPLIQUER_CAR("maj", vrai, vrai)
retourner

procedure TX_CMD_COULEUR(ev)
  locale c = CHOISIR_COULEUR("Couleur du texte", "#000000")
  si c <> nul
    TX_APPLIQUER_CAR("coul", c, faux)
  finsi
retourner

procedure TX_CMD_SURLIGNE(ev)
  locale c = CHOISIR_COULEUR("Couleur de surlignage (Blanc : aucun)", "#FFF200")
  si c <> nul
    TX_APPLIQUER_CAR("fond", sisinon(c = "#FFFFFF", nul, c), faux)
  finsi
retourner

procedure TX_UI_POLICE(ev)
  UIW.cache["tx.police"] = nul
  si TXS.maj_ruban
    retourner
  finsi
  TX_APPLIQUER_CAR("police", COMBO_LIRE(TXW.police, POLICES()), faux)
  TXW.toile:focus()
retourner

procedure TX_UI_TAILLE(ev)
  UIW.cache["tx.taille"] = nul
  si TXS.maj_ruban
    retourner
  finsi
  locale t = NOMBRE_FR(COMBO_LIRE(TXW.taille, TAILLES()))
  si t <> nul et t >= 4 et t <= 200
    TX_APPLIQUER_CAR("taille", t, faux)
  finsi
  TXW.toile:focus()
retourner

procedure TX_CMD_EFFACER_FORMAT(ev)
  && rend aux caractères et au paragraphe la mise en forme de leur style
  locale doc = TXS.doc
  TX_MEMO("format")
  locale bd = SEL_BORNES(TXS.sel)
  pour b = bd.d.b a bd.z.b
    locale bl = doc.blocs[b]
    si bl.genre = "p"
      locale a = sisinon(b = bd.d.b, bd.d.o, 0)
      locale z = sisinon(b = bd.z.b, bd.z.o, P_LONG(bl))
      si SEL_VIDE(TXS.sel)
        a = 0
        z = P_LONG(bl)
      finsi
      pour chaque k dans {"police", "taille", "g", "i", "s", "b", "coul", "fond", "pos", "maj"}
        P_APPLIQUER(bl, a, z, k, nul)
      suivant
      pour chaque k dans {"AL", "RG", "RD", "R1", "AV", "AP", "IL", "BORD", "TRAME"}
        bl[k] = nul
      suivant
      bl.v = TX_VERSION()
    finsi
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_CASSE(ev)
  && Format > Modifier la casse : minuscules, MAJUSCULES, Première lettre en majuscule
  locale choix = DEMANDER_CHOIX("Modifier la casse", "Transformer la sélection en :", {"minuscules", "MAJUSCULES", "Première lettre des mots en majuscule", "Première lettre de la phrase"})
  si choix = nul ou SEL_VIDE(TXS.sel)
    retourner
  finsi
  TX_MEMO("format")
  locale bd = SEL_BORNES(TXS.sel)
  pour b = bd.d.b a bd.z.b
    locale bl = TXS.doc.blocs[b]
    si bl.genre = "p"
      locale a = sisinon(b = bd.d.b, bd.d.o, 0)
      locale z = sisinon(b = bd.z.b, bd.z.o, P_LONG(bl))
      locale pos_ = 0
      locale debut_mot = vrai
      pour chaque r dans bl.runs
        locale cs = caracteres(r.t)
        pour i = 1 a #cs
          locale o = pos_ + i - 1
          si o >= a et o < z
            si choix = 1
              cs[i] = minuscule(cs[i])
            sinonsi choix = 2
              cs[i] = majuscule(cs[i])
            sinonsi choix = 3
              cs[i] = sisinon(debut_mot, majuscule(cs[i]), minuscule(cs[i]))
            sinon
              cs[i] = sisinon(o = a, majuscule(cs[i]), minuscule(cs[i]))
            finsi
          finsi
          debut_mot = cs[i] = " " ou cs[i] = "-" ou cs[i] = "'"
        suivant
        r.t = joindre(cs, "")
        pos_ += #cs
      suivant
      bl.v = TX_VERSION()
    finsi
  suivant
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ mise en forme des paragraphes

fonction TX_PARAS_SELECTION()
  locale bd = SEL_BORNES(TXS.sel)
  locale r = {}
  pour b = bd.d.b a bd.z.b
    si TXS.doc.blocs[b].genre = "p"
      inserer(r, TXS.doc.blocs[b])
    finsi
  suivant
retourner r

procedure TX_APPLIQUER_PAR(cle, valeur)
  TX_MEMO("format")
  pour chaque p dans TX_PARAS_SELECTION()
    p[majuscule(cle)] = valeur
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_AL_G(ev)
  TX_APPLIQUER_PAR("al", "g")
retourner
procedure TX_CMD_AL_C(ev)
  TX_APPLIQUER_PAR("al", "c")
retourner
procedure TX_CMD_AL_D(ev)
  TX_APPLIQUER_PAR("al", "d")
retourner
procedure TX_CMD_AL_J(ev)
  TX_APPLIQUER_PAR("al", "j")
retourner

procedure TX_UI_STYLE(ev)
  UIW.cache["tx.style"] = nul
  si TXS.maj_ruban
    retourner
  finsi
  TX_APPLIQUER_STYLE(COMBO_LIRE(TXW.style, TXS.ordre_styles))
  TXW.toile:focus()
retourner

procedure TX_APPLIQUER_STYLE(nom)
  si TX_STYLES()[nom] = nul
    retourner
  finsi
  TX_MEMO("format")
  pour chaque p dans TX_PARAS_SELECTION()
    p.style = nom
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_LISTE(type_)
  TX_MEMO("format")
  locale paras = TX_PARAS_SELECTION()
  locale tous = vrai
  pour chaque p dans paras
    si p.liste = nul ou p.liste.type <> type_
      tous = faux
    finsi
  suivant
  pour chaque p dans paras
    si tous
      p.liste = nul
    sinon
      p.liste = {type = type_, niveau = sisinon(p.liste <> nul, p.liste.niveau, 1)}
    finsi
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_PUCES(ev)
  TX_LISTE("puce")
retourner
procedure TX_CMD_NUMEROS(ev)
  TX_LISTE("num")
retourner

procedure TX_RETRAIT(sens)
  TX_MEMO("format")
  pour chaque p dans TX_PARAS_SELECTION()
    si p.liste <> nul
      p.liste.niveau = BORNER((p.liste.niveau ou 1) + sens, 1, 6)
    sinon
      p.rg = max(0, TX_PAR(p, "rg") + sens * 35.43)
    finsi
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_RETRAIT_PLUS(ev)
  TX_RETRAIT(1)
retourner
procedure TX_CMD_RETRAIT_MOINS(ev)
  TX_RETRAIT(-1)
retourner

&& ------------------------------------------------------------------ zoom et affichage

procedure TX_CMD_ZOOM_PLUS(ev)
  TX_ZOOM(min(4, TXS.vue.zoom * 1.15))
retourner
procedure TX_CMD_ZOOM_MOINS(ev)
  TX_ZOOM(max(0.3, TXS.vue.zoom / 1.15))
retourner

procedure TX_ZOOM(z)
  locale ancien = TX_HAUTEUR_TOTALE()
  locale frac = TXS.vue.defil / max(1, ancien)
  TXS.vue.zoom = z
  REG.zoom_texte = arrondi(z * 100)
  TXS.vue.defil = frac * TX_HAUTEUR_TOTALE()
  TX_AFFICHER()
  TX_UI_ETAT()
retourner

procedure TX_CMD_ZOOM_LARGEUR(ev)
  TX_ZOOM(max(0.3, (TXS.vue.w - 60) / (TXS.doc.geo.W * 1.3333)))
retourner

procedure TX_CMD_ZOOM_PAGE(ev)
  TX_ZOOM(max(0.3, (TXS.vue.h - 50) / (TXS.doc.geo.H * 1.3333)))
retourner

procedure TX_CMD_ZOOM_100(ev)
  TX_ZOOM(1)
retourner

procedure TX_CMD_MARQUES(ev)
  TXS.marques = non TXS.marques
  TX_AFFICHER()
retourner

procedure TX_CMD_REPERES(ev)
  TXS.reperes = non TXS.reperes
  TX_AFFICHER()
retourner

procedure TX_REDIM(ev)
  si APP.espace = "texte"
    TX_AFFICHER()
  finsi
retourner
