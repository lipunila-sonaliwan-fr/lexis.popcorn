&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Tableur : classeurs et feuilles, affichage de la grille, saisie, sélection, clavier, souris

&& ------------------------------------------------------------------ modèle

fonction TB_NOUVELLE_FEUILLE(nom)
retourner {nom = nom, cel = {}, larg = {}, haut = {}, graphs = {}, figer = nul, quadrillage = vrai, ;
           sel = {r1 = 1, c1 = 1, r2 = 1, c2 = 1, r = 1, c = 1}, vue = {l0 = 1, c0 = 1}, ;
           page = {paysage = faux, entete = "", pied = "Page [page]", quadrillage = vrai, entetes = faux, ajuster = vrai}}

fonction TB_NOUVEAU(titre)
  locale cl = {genre = "tableur", titre = titre ou "Classeur", chemin = nul, modifie = faux, feuilles = {}, active = 1, noms = {}, annuler = {}, retablir = {}}
  inserer(cl.feuilles, TB_NOUVELLE_FEUILLE("Feuille1"))
retourner cl

fonction TB_F()
retourner TBS.cl.feuilles[TBS.cl.active]

fonction TB_CEL(f, r, c)
retourner f.cel[CLE(r, c)]

fonction TB_CEL_CREER(f, r, c)
  locale k = CLE(r, c)
  si f.cel[k] = nul
    f.cel[k] = {}
  finsi
retourner f.cel[k]

fonction TB_LARGEUR(f, c)
retourner (f.larg[c] ou 80)

fonction TB_HAUTEUR(f, r)
retourner (f.haut[r] ou 21)

fonction TB_ETENDUE(f)
  && dernière ligne et colonne utilisées
  locale rm = 0, cm = 0
  pour chaque k, cel dans f.cel
    si cel.val <> nul ou cel.f <> nul
      rm = max(rm, entier(k / 4096))
      cm = max(cm, k % 4096)
    finsi
  suivant
retourner {r = rm, c = cm}

fonction TB_INTERPRETER(t)
  && texte saisi → {val, f, fmt (format déduit)}
  si t = nul ou t = ""
    retourner {}
  finsi
  si commencepar(t, "=") et #t > 1
    locale mt = majuscule(t)
    pour chaque fn dans {"=AUJOURDHUI(", "=DATE(", "=FIN.MOIS(", "=MOIS.DECALER(", "=TODAY(", "=EDATE(", "=EOMONTH("}
      si commencepar(mt, fn)
        retourner {f = t, fmt = {num = "date", style = "court"}}
      finsi
    suivant
    si commencepar(mt, "=MAINTENANT(") ou commencepar(mt, "=NOW(")
      retourner {f = t, fmt = {num = "date", style = "court"}}
    finsi
    retourner {f = t}
  finsi
  si commencepar(t, "'")
    retourner {val = souschaine(t, 2)}
  finsi
  locale s = rogner(t)
  locale ml = minuscule(s)
  si ml = "vrai"
    retourner {val = vrai}
  finsi
  si ml = "faux"
    retourner {val = faux}
  finsi
  && pourcentage
  si finitpar(s, "%")
    locale n = NOMBRE_FR(rogner(gauche(s, #s - 1)))
    si n <> nul
      retourner {val = n / 100, fmt = {num = "pourcent", dec = sisinon(contient(s, ","), #s - position(",", s) - 1 - sisinon(contient(s, " %"), 1, 0), 0)}}
    finsi
  finsi
  && monnaie
  si finitpar(s, "€") ou commencepar(s, "€")
    locale n = NOMBRE_FR(rogner(remplacertexte(s, "€", "")))
    si n <> nul
      retourner {val = n, fmt = {num = "monetaire", dec = 2}}
    finsi
  finsi
  && date et heure
  si contient(s, "/") et non contient(s, " ")
    locale d = LIRE_DATE(s)
    si d <> nul
      retourner {val = SERIE_DE_JOURS(d), fmt = {num = "date", style = "court"}}
    finsi
  finsi
  si contient(s, ":") et #s <= 8
    locale p = decouper(s, ":")
    locale h = nombre(p[1]), m = nombre(p[2]), sec = nombre(p[3] ou "0")
    si h <> nul et m <> nul et sec <> nul et m < 60
      retourner {val = (h * 3600 + m * 60 + sec) / 86400, fmt = {num = "heure", secondes = #p > 2}}
    finsi
  finsi
  locale n = NOMBRE_FR(s)
  si n <> nul
    retourner {val = n}
  finsi
retourner {val = t}

fonction TB_BRUT(cel)
  && contenu à éditer (barre de formule)
  si cel = nul
    retourner ""
  finsi
  si cel.f <> nul
    retourner cel.f
  finsi
  locale v = cel.val
  si v = nul
    retourner ""
  finsi
  si type(v) = "nombre"
    locale fm = cel.fmt ou {}
    si fm.num = "date"
      retourner DATE_FR(JOURS_DE_SERIE(v))
    finsi
    si fm.num = "heure"
      retourner TB_FORMATER(v, fm)
    finsi
    si fm.num = "pourcent"
      retourner FMT_NOMBRE(v * 100) + " %"
    finsi
    retourner FMT_NOMBRE(v)
  finsi
  si type(v) = "logique"
    retourner sisinon(v, "VRAI", "FAUX")
  finsi
  si NOMBRE_FR(v) <> nul ou commencepar(v, "=")
    retourner "'" + v
  finsi
retourner v

fonction TB_FORMATER(v, fm)
  && valeur → texte affiché selon le format
  si v = nul
    retourner ""
  finsi
  si EST_ERR(v)
    retourner v.err
  finsi
  si type(v) = "logique"
    retourner sisinon(v, "VRAI", "FAUX")
  finsi
  si type(v) <> "nombre"
    retourner chaine(v)
  finsi
  fm = fm ou {}
  locale n = fm.num ou "general"
  locale dec = fm.dec
  faire cas
  cas n = "nombre"
    retourner FMT_NOMBRE(v, dec ou 2, fm.milliers <> faux)
  cas n = "monetaire"
    retourner FMT_NOMBRE(v, sisinon(dec = nul, 2, dec), vrai) + car(160) + (fm.symbole ou "€")    && 1 234,50 € insécable
  cas n = "pourcent"
    retourner FMT_NOMBRE(v * 100, dec ou 0, faux) + " %"
  cas n = "scientifique"
    si v = 0
      retourner "0,00E+00"
    finsi
    locale ex = plancher(log(abs(v)) / log(10))
    locale m = v / 10 ^ ex
    retourner FMT_NOMBRE(m, dec ou 2) + "E" + sisinon(ex < 0, "-", "+") + Z2(abs(ex))
  cas n = "fraction"
    locale e = entier(v)
    locale r = abs(v - e)
    locale meilleur = {n = 0, d = 1}
    locale err_ = 1
    pour d = 1 a 16
      locale nn = arrondi(r * d)
      si abs(r - nn / d) < err_ - 1e-12
        err_ = abs(r - nn / d)
        meilleur = {n = nn, d = d}
      finsi
    suivant
    si meilleur.n = 0
      retourner "" + e
    finsi
    retourner sisinon(e <> 0, e + " ", sisinon(v < 0, "-", "")) + meilleur.n + "/" + meilleur.d
  cas n = "date"
    locale j = JOURS_DE_SERIE(v)
    si fm.style = "long"
      retourner DATE_LONGUE(j)
    finsi
    si fm.style = "mois"
      locale c = CIVIL(j)
      retourner NOMS_MOIS()[c.m] + " " + c.a
    finsi
    si fm.style = "iso"
      retourner ISO_DATE(j)
    finsi
    retourner DATE_FR(j)
  cas n = "heure"
    locale s = arrondi((v - plancher(v)) * 86400)
    locale t = Z2(entier(s / 3600)) + ":" + Z2(entier(s / 60) % 60)
    si fm.secondes
      t = t + ":" + Z2(s % 60)
    finsi
    retourner t
  cas n = "texte"
    retourner FMT_NOMBRE(v)
  fincas
retourner FMT_NOMBRE(v)

&& ------------------------------------------------------------------ construction

procedure TB_CONSTRUIRE(page)
  locale ruban = page:ajouter(ui.rangee())
  ruban.ancrage = "haut"
  ruban.marge = 3
  ruban.espacement = 2
  ICONE(ruban, "nouveau", "Nouveau", "Nouveau classeur", @TB_CMD_NOUVEAU)
  ICONE(ruban, "ouvrir", "Ouvrir", "Ouvrir (Cmd+O)", @CMD_OUVRIR)
  ICONE(ruban, "enregistrer", "Enregistrer", "Enregistrer en OpenDocument .ods (Cmd+S)", @TB_CMD_ENREGISTRER)
  ICONE(ruban, "imprimer", "Imprimer", "Imprimer : PDF (Cmd+P)", @TB_CMD_IMPRIMER)
  SEPARE(ruban)
  ICONE(ruban, "k-bold", "Gras", "Gras (Cmd+B)", @TB_CMD_GRAS)
  ICONE(ruban, "k-italic", "Italique", "Italique (Cmd+I)", @TB_CMD_ITALIQUE)
  OUTIL(ruban, "S̲", @TB_CMD_SOULIGNE, "Souligné (Cmd+U)")
  ICONE(ruban, "k-alignl", "Gauche", "Aligner à gauche", @TB_CMD_AL_G)
  ICONE(ruban, "k-alignc", "Centrer", "Centrer", @TB_CMD_AL_C)
  ICONE(ruban, "k-alignr", "Droite", "Aligner à droite", @TB_CMD_AL_D)
  SEPARE(ruban)
  OUTIL(ruban, "€", @TB_CMD_MONETAIRE, "Format monétaire")
  OUTIL(ruban, "%", @TB_CMD_POURCENT, "Format pourcentage")
  OUTIL(ruban, "1 000", @TB_CMD_MILLIERS, "Séparateur de milliers, 2 décimales")
  OUTIL(ruban, ",0→", @TB_CMD_DEC_PLUS, "Ajouter une décimale")
  OUTIL(ruban, "←,0", @TB_CMD_DEC_MOINS, "Retirer une décimale")
  OUTIL(ruban, "▦", @TB_CMD_BORDURES, "Bordures autour de la sélection")
  OUTIL(ruban, "▬", @TB_CMD_TRAME, "Couleur de fond")
  SEPARE(ruban)
  OUTIL(ruban, "Σ", @TB_CMD_SOMME_AUTO, "Somme automatique (Cmd+Maj+T)")
  OUTIL(ruban, "ƒx", @TB_CMD_FONCTION, "Insérer une fonction")
  OUTIL(ruban, "A→Z", @TB_CMD_TRI_CROISSANT, "Trier par ordre croissant")
  OUTIL(ruban, "Z→A", @TB_CMD_TRI_DECROISSANT, "Trier par ordre décroissant")
  OUTIL(ruban, "▥ Graphique", @TB_CMD_GRAPHIQUE, "Nouveau graphique")
  ICONE(ruban, "k-undo", "Annuler", "Annuler (Cmd+Z)", @TB_CMD_ANNULER)
  ICONE(ruban, "k-redo", "Rétablir", "Rétablir (Cmd+Y)", @TB_CMD_RETABLIR)
  locale ressort = ruban:ajouter(ui.etiquette(""))
  ressort.poids = 1
  ICONE(ruban, "zoommoins", "Zoom −", "Réduire", @TB_CMD_ZOOM_MOINS)
  TBW.lblzoom = ruban:ajouter(ui.etiquette("100 %"))
  TBW.lblzoom.largeurfixe = 46
  ICONE(ruban, "zoomplus", "Zoom +", "Agrandir", @TB_CMD_ZOOM_PLUS)
  && barre de formule
  locale bf = page:ajouter(ui.rangee())
  bf.ancrage = "haut"
  bf.marge = 3
  bf.espacement = 4
  TBW.classeurs = bf:ajouter(ui.combo())
  TBW.classeurs.largeurfixe = 170
  TBW.classeurs.infobulle = "Classeurs ouverts"
  TBW.classeurs.surselection = @TB_UI_CLASSEUR
  TBW.adresse = bf:ajouter(ui.saisie{indication = "A1"})
  TBW.adresse.largeurfixe = 80
  TBW.adresse.infobulle = "Adresse ou nom de plage : tapez B12 puis Entrée pour y aller"
  TBW.adresse.surtouchebas = @TB_ADRESSE_TOUCHE
  locale fx = bf:ajouter(ui.etiquette("ƒx"))
  fx.couleur = "#A5B4FC"
  TBW.saisie = bf:ajouter(ui.saisie{indication = "Tapez une valeur ou une formule (=SOMME(A1:A9)) — Entrée valide, Échap annule, F2 modifie"})
  TBW.saisie.poids = 1
  TBW.saisie.surchangement = @TB_SAISIE_CHANGE
  TBW.saisie.surtouchebas = @TB_TOUCHE
  && feuilles
  locale bas = page:ajouter(ui.rangee())
  bas.ancrage = "bas"
  bas.marge = 2
  bas.espacement = 4
  locale lf = bas:ajouter(ui.etiquette("Feuille"))
  lf.couleur = "#94A3B8"
  TBW.feuilles = bas:ajouter(ui.combo())
  TBW.feuilles.largeurfixe = 160
  TBW.feuilles.surselection = @TB_UI_FEUILLE
  OUTIL(bas, "+", @TB_CMD_FEUILLE_AJOUTER, "Nouvelle feuille")
  OUTIL(bas, "Renommer", @TB_CMD_FEUILLE_RENOMMER, "Renommer la feuille")
  OUTIL(bas, "Supprimer", @TB_CMD_FEUILLE_SUPPRIMER, "Supprimer la feuille")
  TBW.contenu = bas:ajouter(ui.etiquette(""))
  TBW.contenu.poids = 1
  TBW.contenu.couleur = "#94A3B8"
  TBW.calcul = bas:ajouter(ui.etiquette(""))
  TBW.calcul.couleur = "#A5B4FC"
  && grille
  TBW.toile = page:ajouter(ui.toile{mode = "lecture"})
  TBW.toile.ancrage = "centre"
  TBW.toile.surboutonbas = @TB_SOURIS_BAS
  TBW.toile.surboutonhaut = @TB_SOURIS_HAUT
  TBW.toile.surdeplacement = @TB_SOURIS_DEPLACE
  TBW.toile.surdoubleclic = @TB_DOUBLECLIC
  TBW.toile.surmolette = @TB_MOLETTE
  TBW.toile.surredimension = @TB_REDIM
  TBW.toile.surclicdroit = @TB_CLIC_DROIT
  TBW.toile.surselection = @TB_MENU_CONTEXTE
  TBS.classeurs = {}
  TBS.zoom = 1
  TBS.edition = faux
retourner

procedure TB_REDIM(ev)
  si APP.espace = "tableur"
    TB_AFFICHER()
  finsi
retourner

&& ------------------------------------------------------------------ classeurs ouverts

procedure TB_OUVRIR_CLASSEUR(cl)
  si cl = nul
    retourner
  finsi
  inserer(TBS.classeurs, cl)
  TB_ACTIVER(cl)
retourner

procedure TB_ACTIVER(cl)
  TBS.cl = cl
  TBS.edition = faux
  TB_RECALCULER(cl)
  TB_LISTES()
  TB_AFFICHER()
  TB_UI_ETAT()
  TITRE_FENETRE()
retourner

procedure TB_LISTES()
  TBS.maj_listes = vrai
  TBW.classeurs:vider()
  pour chaque c dans TBS.classeurs
    TBW.classeurs:ajouter(sisinon(c.modifie, "● ", "") + c.titre)
  suivant
  TBW.classeurs:selectionner(max(1, INDEX_DE(TBS.classeurs, TBS.cl)))
  TBW.feuilles:vider()
  pour chaque f dans TBS.cl.feuilles
    TBW.feuilles:ajouter(f.nom)
  suivant
  TBW.feuilles:selectionner(TBS.cl.active)
  TBS.maj_listes = faux
retourner

procedure TB_UI_CLASSEUR(ev)
  si TBS.maj_listes
    retourner
  finsi
  locale i = TBW.classeurs:selection()
  si i <> nul et TBS.classeurs[i] <> nul et TBS.classeurs[i] <> TBS.cl
    TB_ACTIVER(TBS.classeurs[i])
  finsi
retourner

procedure TB_UI_FEUILLE(ev)
  si TBS.maj_listes
    retourner
  finsi
  locale i = TBW.feuilles:selection()
  si i <> nul et i >= 1 et i <= #TBS.cl.feuilles
    TB_VALIDER_SAISIE()
    TBS.cl.active = i
    TB_AFFICHER()
    TB_UI_ETAT()
    TBW.saisie:focus()
  finsi
retourner

&& ------------------------------------------------------------------ géométrie de la grille

fonction TB_ECH()
retourner TBS.zoom

fonction TB_ENTETE_W()
retourner arrondi(44 * TBS.zoom)

fonction TB_ENTETE_H()
retourner arrondi(21 * TBS.zoom)

fonction TB_COLS_VISIBLES(f, largeur)
  && colonnes affichées : figées puis à partir de vue.c0 ; {c, x, w}
  locale l = {}
  locale x = TB_ENTETE_W()
  locale z = TBS.zoom
  locale fc = sisinon(f.figer <> nul, f.figer.c, 1)
  pour c = 1 a fc - 1
    locale w = TB_LARGEUR(f, c) * z
    inserer(l, {c = c, x = x, w = w})
    x += w
  suivant
  locale c = max(f.vue.c0, fc)
  tantque x < largeur et c < 4000
    locale w = TB_LARGEUR(f, c) * z
    inserer(l, {c = c, x = x, w = w})
    x += w
    c += 1
  fintantque
retourner l

fonction TB_LIGNES_VISIBLES(f, hauteur)
  locale l = {}
  locale y = TB_ENTETE_H()
  locale z = TBS.zoom
  locale fr = sisinon(f.figer <> nul, f.figer.r, 1)
  pour r = 1 a fr - 1
    locale h = TB_HAUTEUR(f, r) * z
    inserer(l, {r = r, y = y, h = h})
    y += h
  suivant
  locale r = max(f.vue.l0, fr)
  tantque y < hauteur et r < 1000000
    locale h = TB_HAUTEUR(f, r) * z
    inserer(l, {r = r, y = y, h = h})
    y += h
    r += 1
  fintantque
retourner l

fonction TB_COULEURS()
  si REG.sombre
    retourner {fond = "#FFFFFF", entete = "#2A2F3A", entete_sel = "#3B4A6B", texte_entete = "#CBD5E1", grille = "#D9DDE3", sel = "#2563EB", sel_fond = "#DBEAFE"}
  finsi
retourner {fond = "#FFFFFF", entete = "#EEF1F5", entete_sel = "#C7D7F5", texte_entete = "#334155", grille = "#D9DDE3", sel = "#2563EB", sel_fond = "#DBEAFE"}

&& ------------------------------------------------------------------ affichage

procedure TB_AFFICHER()
  si TBS.cl = nul
    retourner
  finsi
  locale w = TBW.toile.largeur, h = TBW.toile.hauteur
  si w = nul ou w < 50
    w = 900
    h = 600
  finsi
  si TBS.dim_w <> w ou TBS.dim_h <> h
    TBW.toile:dimensions(w, h)
    TBS.dim_w = w
    TBS.dim_h = h
  finsi
  TBS.vue_w = w
  TBS.vue_h = h
  locale f = TB_F()
  locale K = TB_COULEURS()
  locale z = TBS.zoom
  locale cols = TB_COLS_VISIBLES(f, w)
  locale lignes = TB_LIGNES_VISIBLES(f, h)
  TBS.cols = cols
  TBS.lignes = lignes
  locale hw = TB_ENTETE_W(), hh = TB_ENTETE_H()
  locale s = f.sel
  locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + w + "' height='" + h + "' viewBox='0 0 " + w + " " + h + "'>"}
  inserer(l, "<rect x='0' y='0' width='" + w + "' height='" + h + "' fill='" + K.fond + "'/>")
  && fonds de cellules et sélection
  locale xs = {}, ws = {}
  pour chaque c dans cols
    xs[c.c] = c.x
    ws[c.c] = c.w
  suivant
  locale ys = {}, hs = {}
  pour chaque r dans lignes
    ys[r.r] = r.y
    hs[r.r] = r.h
  suivant
  pour chaque r dans lignes
    pour chaque c dans cols
      locale cel = f.cel[CLE(r.r, c.c)]
      locale dans_sel = r.r >= s.r1 et r.r <= s.r2 et c.c >= s.c1 et c.c <= s.c2 et non (r.r = s.r et c.c = s.c)
      si cel <> nul et cel.fmt <> nul et cel.fmt.fond <> nul
        inserer(l, "<rect x='" + F2(c.x) + "' y='" + F2(r.y) + "' width='" + F2(c.w) + "' height='" + F2(r.h) + "' fill='" + cel.fmt.fond + "'/>")
      finsi
      si dans_sel
        inserer(l, "<rect x='" + F2(c.x) + "' y='" + F2(r.y) + "' width='" + F2(c.w) + "' height='" + F2(r.h) + "' fill='" + K.sel_fond + "' fill-opacity='0.75'/>")
      finsi
    suivant
  suivant
  && quadrillage
  si f.quadrillage
    pour chaque c dans cols
      inserer(l, "<line x1='" + F2(c.x + c.w) + "' y1='" + hh + "' x2='" + F2(c.x + c.w) + "' y2='" + h + "' stroke='" + K.grille + "' stroke-width='1'/>")
    suivant
    pour chaque r dans lignes
      inserer(l, "<line x1='" + hw + "' y1='" + F2(r.y + r.h) + "' x2='" + w + "' y2='" + F2(r.y + r.h) + "' stroke='" + K.grille + "' stroke-width='1'/>")
    suivant
  finsi
  && contenus
  pour chaque r dans lignes
    locale idx = 1
    pour chaque c dans cols
      locale cel = f.cel[CLE(r.r, c.c)]
      si cel <> nul
        TB_SVG_CELLULE(l, f, cel, r, c, cols, idx)
      finsi
      idx += 1
    suivant
  suivant
  && cellule active : sa place sert à la surcouche d'édition
  TBS.geo_active = nul
  si xs[s.c] <> nul et ys[s.r] <> nul
    TBS.geo_active = {x = xs[s.c], y = ys[s.r], w = ws[s.c], h = hs[s.r]}
  finsi
  && cadre de la sélection et cellule active
  locale x1 = nul, y1 = nul, x2 = nul, y2 = nul
  pour chaque c dans cols
    si c.c >= s.c1 et c.c <= s.c2
      si x1 = nul
        x1 = c.x
      finsi
      x2 = c.x + c.w
    finsi
  suivant
  pour chaque r dans lignes
    si r.r >= s.r1 et r.r <= s.r2
      si y1 = nul
        y1 = r.y
      finsi
      y2 = r.y + r.h
    finsi
  suivant
  si x1 <> nul et y1 <> nul
    inserer(l, "<rect x='" + F2(x1) + "' y='" + F2(y1) + "' width='" + F2(x2 - x1) + "' height='" + F2(y2 - y1) + "' fill='none' stroke='" + K.sel + "' stroke-width='2'/>")
    inserer(l, "<rect x='" + F2(x2 - 3) + "' y='" + F2(y2 - 3) + "' width='6' height='6' fill='" + K.sel + "' stroke='#FFFFFF' stroke-width='1'/>")
  finsi
  si xs[s.c] <> nul et ys[s.r] <> nul et non TBS.edition
    inserer(l, "<rect x='" + F2(xs[s.c] + 1) + "' y='" + F2(ys[s.r] + 1) + "' width='" + F2(ws[s.c] - 2) + "' height='" + F2(hs[s.r] - 2) + "' fill='none' stroke='" + K.sel + "' stroke-width='1'/>")
  finsi
  && en-têtes
  inserer(l, "<rect x='0' y='0' width='" + w + "' height='" + hh + "' fill='" + K.entete + "'/>")
  inserer(l, "<rect x='0' y='0' width='" + hw + "' height='" + h + "' fill='" + K.entete + "'/>")
  pour chaque c dans cols
    locale sel_ = c.c >= s.c1 et c.c <= s.c2
    si sel_
      inserer(l, "<rect x='" + F2(c.x) + "' y='0' width='" + F2(c.w) + "' height='" + hh + "' fill='" + K.entete_sel + "'/>")
    finsi
    inserer(l, "<line x1='" + F2(c.x + c.w) + "' y1='0' x2='" + F2(c.x + c.w) + "' y2='" + hh + "' stroke='#64748B' stroke-width='0.6'/>")
    inserer(l, "<text x='" + F2(c.x + c.w / 2) + "' y='" + F2(hh * 0.7) + "' font-family='Poppins' font-size='" + F2(11 * z) + "' text-anchor='middle' fill='" + K.texte_entete + "'>" + COL_NOM(c.c) + "</text>")
  suivant
  pour chaque r dans lignes
    locale sel_ = r.r >= s.r1 et r.r <= s.r2
    si sel_
      inserer(l, "<rect x='0' y='" + F2(r.y) + "' width='" + hw + "' height='" + F2(r.h) + "' fill='" + K.entete_sel + "'/>")
    finsi
    inserer(l, "<line x1='0' y1='" + F2(r.y + r.h) + "' x2='" + hw + "' y2='" + F2(r.y + r.h) + "' stroke='#64748B' stroke-width='0.6'/>")
    inserer(l, "<text x='" + F2(hw - 5) + "' y='" + F2(r.y + r.h * 0.7) + "' font-family='Poppins' font-size='" + F2(11 * z) + "' text-anchor='end' fill='" + K.texte_entete + "'>" + r.r + "</text>")
  suivant
  && volets figés
  si f.figer <> nul
    si f.figer.r > 1 et ys[f.figer.r - 1] <> nul
      locale yf = ys[f.figer.r - 1] + hs[f.figer.r - 1]
      inserer(l, "<line x1='0' y1='" + F2(yf) + "' x2='" + w + "' y2='" + F2(yf) + "' stroke='#475569' stroke-width='1.5'/>")
    finsi
    si f.figer.c > 1 et xs[f.figer.c - 1] <> nul
      locale xf = xs[f.figer.c - 1] + ws[f.figer.c - 1]
      inserer(l, "<line x1='" + F2(xf) + "' y1='0' x2='" + F2(xf) + "' y2='" + h + "' stroke='#475569' stroke-width='1.5'/>")
    finsi
  finsi
  && la grille est gardée : pendant la saisie, seule la surcouche d'édition est ajoutée (voir TB_AFFICHER_EDITION)
  TBS.svg_grille = joindre(l, "")
  TBW.toile:chargersvg(TBS.svg_grille + TB_SVG_EDITION() + "</svg>")
retourner

fonction TB_SVG_EDITION()
  && texte en cours de frappe, dessiné par-dessus la cellule active
  locale g = TBS.geo_active
  si non TBS.edition ou g = nul
    retourner ""
  finsi
  locale z = TBS.zoom
  locale K = TB_COULEURS()
  locale t = TBS.texte_edition ou ""
  locale wt = max(g.w, min(400, #t * 7 * z + 10))
retourner "<rect x='" + F2(g.x) + "' y='" + F2(g.y) + "' width='" + F2(wt) + "' height='" + F2(g.h) + "' fill='#FFFFFF' stroke='" + K.sel + "' stroke-width='2'/>" + ;
  "<text x='" + F2(g.x + 3) + "' y='" + F2(g.y + g.h * 0.72) + "' font-family='Poppins' font-size='" + F2(13 * z) + "' fill='#111827'>" + XESC(t) + "|</text>"

procedure TB_AFFICHER_EDITION()
  && frappe dans une cellule : on ne recalcule pas la grille, on ajoute la surcouche
  si TBS.svg_grille = nul
    TB_AFFICHER()
    retourner
  finsi
  TBW.toile:chargersvg(TBS.svg_grille + TB_SVG_EDITION() + "</svg>")
retourner

fonction TB_ALIGN_DEFAUT(v)
  si type(v) = "nombre"
    retourner "d"
  finsi
  si type(v) = "logique" ou EST_ERR(v)
    retourner "c"
  finsi
retourner "g"

procedure TB_SVG_CELLULE(l, f, cel, r, c, cols, idx)
  locale z = TBS.zoom
  locale fm = cel.fmt ou {}
  locale v = cel.val
  locale t = ""
  si TBS.formules et cel.f <> nul
    t = cel.f
    v = cel.f
  sinon
    t = TB_FORMATER(v, fm)
  finsi
  si t = ""
    && bordures seules
    TB_SVG_BORDURES(l, fm, r, c)
    retourner
  finsi
  locale taille = (fm.taille ou 10) * 1.3333 * z
  locale police = fm.police ou "Poppins"
  locale al = fm.al ou TB_ALIGN_DEFAUT(v)
  locale coul = fm.coul ou sisinon(EST_ERR(v), "#C00000", "#111827")
  si type(v) = "nombre" et v < 0 et fm.rouge
    coul = "#C00000"
  finsi
  locale larg = TB_MESURE_APPROX(t, police, taille, fm.g)
  locale dispo = c.w - 6
  si larg > dispo * 0.8
    && estimation trop large : mesure exacte (police réelle)
    essayer
      larg = pub.mesurer(t, police, taille, fm.g = vrai)
    capturer e
    finessayer
  finsi
  && un texte trop long déborde sur les cellules vides voisines ; un nombre devient ###
  si larg > dispo
    si type(v) = "nombre"
      locale lh = taille * 0.75
      essayer
        lh = pub.mesurer("#", police, taille, faux)
      capturer e
      finessayer
      t = REPETER("#", max(1, entier(dispo / max(1, lh))))
      larg = dispo
    sinonsi al = "g" et non fm.renvoi
      locale k = idx + 1
      tantque k <= #cols et larg > dispo
        locale voisine = f.cel[CLE(r.r, cols[k].c)]
        si voisine <> nul et (voisine.val <> nul ou voisine.f <> nul)
          sortir
        finsi
        dispo += cols[k].w
        k += 1
      fintantque
      si larg > dispo
        t = TB_TRONQUER(t, dispo, taille)
      finsi
    sinon
      t = TB_TRONQUER(t, dispo, taille)
    finsi
  finsi
  locale x = c.x + 3
  locale ancre = "start"
  si al = "d"
    x = c.x + c.w - 3
    ancre = "end"
  sinonsi al = "c"
    x = c.x + c.w / 2
    ancre = "middle"
  finsi
  locale y = r.y + r.h - max(3, (r.h - taille) / 2) - taille * 0.18
  si fm.valign = "h"
    y = r.y + taille + 2
  finsi
  locale st = " font-family='" + police + "' font-size='" + F2(taille) + "' fill='" + coul + "' text-anchor='" + ancre + "'"
  si fm.g
    st = st + " font-weight='bold'"
  finsi
  si fm.i
    st = st + " font-style='italic'"
  finsi
  inserer(l, "<text x='" + F2(x) + "' y='" + F2(y) + "'" + st + ">" + XESC(t) + "</text>")
  si fm.s
    locale xa = sisinon(ancre = "start", x, sisinon(ancre = "end", x - larg, x - larg / 2))
    inserer(l, "<line x1='" + F2(xa) + "' y1='" + F2(y + 2) + "' x2='" + F2(xa + larg) + "' y2='" + F2(y + 2) + "' stroke='" + coul + "' stroke-width='0.8'/>")
  finsi
  TB_SVG_BORDURES(l, fm, r, c)
retourner

procedure TB_SVG_BORDURES(l, fm, r, c)
  si fm.bord = nul
    retourner
  finsi
  locale b = fm.bord
  locale st = "' stroke='#111827' stroke-width='" + sisinon(b.epais, "2", "1") + "'/>"
  si b.h
    inserer(l, "<line x1='" + F2(c.x) + "' y1='" + F2(r.y) + "' x2='" + F2(c.x + c.w) + "' y2='" + F2(r.y) + st)
  finsi
  si b.b
    inserer(l, "<line x1='" + F2(c.x) + "' y1='" + F2(r.y + r.h) + "' x2='" + F2(c.x + c.w) + "' y2='" + F2(r.y + r.h) + st)
  finsi
  si b.g
    inserer(l, "<line x1='" + F2(c.x) + "' y1='" + F2(r.y) + "' x2='" + F2(c.x) + "' y2='" + F2(r.y + r.h) + st)
  finsi
  si b.d
    inserer(l, "<line x1='" + F2(c.x + c.w) + "' y1='" + F2(r.y) + "' x2='" + F2(c.x + c.w) + "' y2='" + F2(r.y + r.h) + st)
  finsi
retourner

fonction TB_MESURE_APPROX(t, police, taille, gras)
  && largeur estimée (pixels) : rapide, suffisante pour le débordement
  locale inf = POLICE_INFO(police) ou {}
  locale k = sisinon(inf.chassefixe, 0.6, sisinon(inf.empattements, 0.5, 0.56))
  si gras
    k = k + 0.04
  finsi
retourner #t * taille * k

fonction TB_TRONQUER(t, dispo, taille)
  locale n = max(1, entier(dispo / (taille * 0.56)))
  si #t <= n
    retourner t
  finsi
retourner gauche(t, n)

procedure TB_UI_ETAT()
  si TBS.cl = nul
    retourner
  finsi
  locale f = TB_F()
  locale s = f.sel
  UI_TEXTE(TBW.adresse, "tb.adresse", sisinon(s.r1 = s.r2 et s.c1 = s.c2, ADRESSE(s.r, s.c), ADRESSE(s.r1, s.c1) + ":" + ADRESSE(s.r2, s.c2)))
  locale cel = TB_CEL(f, s.r, s.c)
  locale brut = TB_BRUT(cel)
  si cel <> nul et EST_ERR(cel.val) et cel.message <> nul
    brut = brut + "   ⚠ " + cel.message
  finsi
  UI_TEXTE(TBW.contenu, "tb.contenu", ADRESSE(s.r, s.c) + " : " + sisinon(brut = "", "(vide)", brut))
  && calcul rapide sur la sélection (comme la barre d'état des tableurs)
  locale n = 0, somme = 0, nb = 0
  si (s.r2 - s.r1 + 1) * (s.c2 - s.c1 + 1) <= 20000
    pour r = s.r1 a s.r2
      pour c = s.c1 a s.c2
        locale x = TB_CEL(f, r, c)
        si x <> nul et x.val <> nul
          nb += 1
          si type(x.val) = "nombre"
            n += 1
            somme += x.val
          finsi
        finsi
      suivant
    suivant
  finsi
  UI_TEXTE(TBW.calcul, "tb.calcul", sisinon(n > 1, "Somme : " + FMT_NOMBRE(somme) + " · Moyenne : " + FMT_NOMBRE(arrondi(somme / n, 6)) + " · Nombre : " + n, sisinon(nb > 1, "Valeurs : " + nb, "")))
  UI_TEXTE(TBW.lblzoom, "tb.zoom", arrondi(TBS.zoom * 100) + " %")
  STATUT_DROITE(sisinon(TBS.cl.chemin <> nul, TBS.cl.chemin, "non enregistré") + sisinon(TBS.cl.modifie, " · modifié", ""))
retourner

&& ------------------------------------------------------------------ annulation

procedure TB_MEMO()
  locale cl = TBS.cl
  locale f = TB_F()
  inserer(cl.annuler, {feuille = cl.active, cel = TB_COPIE_CELLULES(f.cel), larg = COPIE(f.larg), haut = COPIE(f.haut), sel = COPIE(f.sel)})
  si #cl.annuler > 60
    retirer(cl.annuler, 1)
  finsi
  cl.retablir = {}
retourner

fonction TB_COPIE_CELLULES(cels)
  locale r = {}
  pour chaque k, c dans cels
    r[k] = {val = c.val, f = c.f, fmt = COPIE(c.fmt)}
  suivant
retourner r

procedure TB_RESTAURER(depuis, vers)
  locale cl = TBS.cl
  si #depuis = 0
    STATUT("Rien à " + sisinon(depuis = cl.annuler, "annuler", "rétablir") + ".")
    retourner
  finsi
  locale s = retirer(depuis)
  locale f = cl.feuilles[s.feuille]
  inserer(vers, {feuille = s.feuille, cel = TB_COPIE_CELLULES(f.cel), larg = COPIE(f.larg), haut = COPIE(f.haut), sel = COPIE(f.sel)})
  f.cel = s.cel
  f.larg = s.larg
  f.haut = s.haut
  f.sel = s.sel
  cl.active = s.feuille
  TB_MODIFIE()
retourner

procedure TB_CMD_ANNULER(ev)
  TB_RESTAURER(TBS.cl.annuler, TBS.cl.retablir)
retourner

procedure TB_CMD_RETABLIR(ev)
  TB_RESTAURER(TBS.cl.retablir, TBS.cl.annuler)
retourner

procedure TB_MODIFIE()
  && après toute modification : recalcul, affichage
  TBS.cl.modifie = vrai
  TB_RECALCULER(TBS.cl)
  TB_AFFICHER()
  TB_UI_ETAT()
  si non TBS.liste_marquee
    TB_LISTES()
    TBS.liste_marquee = vrai
  finsi
  TITRE_FENETRE()
retourner

&& ------------------------------------------------------------------ saisie

procedure TB_ECRIRE(f, r, c, texte)
  && place un contenu saisi dans une cellule (format déduit conservé si la cellule n'en a pas)
  locale i = TB_INTERPRETER(texte)
  locale cel = TB_CEL_CREER(f, r, c)
  cel.val = i.val
  cel.f = i.f
  cel.ast = nul
  cel.passe = nul
  cel.message = nul
  si i.fmt <> nul et (cel.fmt = nul ou cel.fmt.num = nul)
    si cel.fmt = nul
      cel.fmt = {}
    finsi
    pour chaque k, v dans i.fmt
      cel.fmt[k] = v
    suivant
  finsi
  si texte = "" et cel.fmt = nul
    f.cel[CLE(r, c)] = nul
  finsi
retourner

procedure TB_SAISIE_CHANGE(ev)
  si TBS.ignorer_saisie
    retourner
  finsi
  locale v = TBW.saisie.valeur ou ""
  && collage de plusieurs cellules (tabulations, lignes)
  si non TBS.edition et (contient(v, car(9)) ou contient(v, car(10)))
    TBS.ignorer_saisie = vrai
    TBW.saisie.valeur = ""
    TBS.ignorer_saisie = faux
    TB_COLLER_TEXTE(v)
    retourner
  finsi
  si v <> "" et non TBS.edition
    TBS.edition = vrai
  finsi
  TBS.texte_edition = v
  si TBS.edition
    TB_AFFICHER_EDITION()
  finsi
retourner

procedure TB_VALIDER_SAISIE()
  si non TBS.edition
    retourner
  finsi
  locale f = TB_F()
  locale v = TBW.saisie.valeur ou ""
  TB_MEMO()
  TB_ECRIRE(f, f.sel.r, f.sel.c, v)
  TBS.edition = faux
  TBS.ignorer_saisie = vrai
  TBW.saisie.valeur = ""
  TBS.ignorer_saisie = faux
  TB_MODIFIE()
  locale cel = TB_CEL(f, f.sel.r, f.sel.c)
  si cel <> nul et EST_ERR(cel.val) et cel.message <> nul
    STATUT("Formule : " + cel.message)
  finsi
retourner

procedure TB_ANNULER_SAISIE()
  TBS.edition = faux
  TBS.ignorer_saisie = vrai
  TBW.saisie.valeur = ""
  TBS.ignorer_saisie = faux
  TB_AFFICHER()
retourner

procedure TB_EDITER()
  && F2 / double-clic : le contenu de la cellule passe dans la barre de formule
  locale f = TB_F()
  TBS.ignorer_saisie = vrai
  TBW.saisie.valeur = TB_BRUT(TB_CEL(f, f.sel.r, f.sel.c))
  TBS.texte_edition = TB_BRUT(TB_CEL(f, f.sel.r, f.sel.c))
  TBS.ignorer_saisie = faux
  TBS.edition = vrai
  TBW.saisie:focus()
  TB_AFFICHER()
retourner

&& ------------------------------------------------------------------ déplacements

procedure TB_ALLER(r, c, etendre)
  locale f = TB_F()
  r = BORNER(r, 1, 1048576)
  c = BORNER(c, 1, 1024)
  si etendre
    f.sel.r1 = min(f.sel.ar ou f.sel.r, r)
    f.sel.r2 = max(f.sel.ar ou f.sel.r, r)
    f.sel.c1 = min(f.sel.ac ou f.sel.c, c)
    f.sel.c2 = max(f.sel.ac ou f.sel.c, c)
    f.sel.xr = r
    f.sel.xc = c
  sinon
    f.sel = {r1 = r, c1 = c, r2 = r, c2 = c, r = r, c = c, ar = r, ac = c}
  finsi
  TB_MONTRER(sisinon(etendre, f.sel.xr, r), sisinon(etendre, f.sel.xc, c))
  TB_AFFICHER()
  TB_UI_ETAT()
retourner

procedure TB_MONTRER(r, c)
  && fait défiler pour que la cellule soit visible
  locale f = TB_F()
  locale fr = sisinon(f.figer <> nul, f.figer.r, 1)
  locale fc = sisinon(f.figer <> nul, f.figer.c, 1)
  si r >= fr et r < f.vue.l0
    f.vue.l0 = r
  finsi
  si c >= fc et c < f.vue.c0
    f.vue.c0 = c
  finsi
  locale garde = 0
  tantque garde < 2000
    garde += 1
    locale ls = TB_LIGNES_VISIBLES(f, TBS.vue_h ou 600)
    locale derniere = ls[#ls]
    si r < fr ou r < derniere.r ou (r = derniere.r et derniere.y + derniere.h <= (TBS.vue_h ou 600))
      sortir
    finsi
    f.vue.l0 += 1
  fintantque
  garde = 0
  tantque garde < 2000
    garde += 1
    locale cs = TB_COLS_VISIBLES(f, TBS.vue_w ou 900)
    locale derniere = cs[#cs]
    si c < fc ou c < derniere.c ou (c = derniere.c et derniere.x + derniere.w <= (TBS.vue_w ou 900))
      sortir
    finsi
    f.vue.c0 += 1
  fintantque
retourner

fonction TB_BORD_DONNEES(f, r, c, dr, dc)
  && Cmd+flèche : jusqu'au bord du bloc de données
  locale occupe = TB_CEL(f, r, c) <> nul et TB_CEL(f, r, c).val <> nul
  locale suiv = TB_CEL(f, r + dr, c + dc)
  locale suiv_occupe = suiv <> nul et suiv.val <> nul
  locale etendue = TB_ETENDUE(f)
  locale lim = max(etendue.r, etendue.c) + 1
  si occupe et suiv_occupe
    tantque r + dr >= 1 et c + dc >= 1 et TB_CEL(f, r + dr, c + dc) <> nul et TB_CEL(f, r + dr, c + dc).val <> nul
      r += dr
      c += dc
    fintantque
    retourner {r = r, c = c}
  finsi
  r += dr
  c += dc
  tantque r >= 1 et c >= 1 et r <= lim et c <= lim et (TB_CEL(f, r, c) = nul ou TB_CEL(f, r, c).val = nul)
    r += dr
    c += dc
  fintantque
  si r < 1 ou c < 1 ou r > lim ou c > lim
    retourner {r = BORNER(r, 1, max(1, etendue.r)), c = BORNER(c, 1, max(1, etendue.c))}
  finsi
retourner {r = r, c = c}

&& ------------------------------------------------------------------ clavier

procedure TB_TOUCHE(ev)
  locale m = MODS(ev)
  locale t = ev.touche
  locale K = TOUCHES()
  locale f = TB_F()
  locale s = f.sel
  && en édition : Entrée, Tab, Échap ; flèches valident (sauf dans une formule)
  si TBS.edition
    faire cas
    cas t = K.entree ou t = K.pave_entree
      TB_VALIDER_SAISIE()
      TB_ALLER(s.r + sisinon(m.maj, -1, 1), s.c, faux)
    cas t = K.tab
      TB_VALIDER_SAISIE()
      TB_ALLER(s.r, s.c + sisinon(m.maj, -1, 1), faux)
      TBW.saisie:focus()
    cas t = K.echap
      TB_ANNULER_SAISIE()
    cas (t = K.haut ou t = K.bas) et non commencepar(TBW.saisie.valeur ou "", "=")
      TB_VALIDER_SAISIE()
      TB_ALLER(s.r + sisinon(t = K.haut, -1, 1), s.c, faux)
    fincas
    retourner
  finsi
  si m.cmd
    faire cas
    cas t = 98
      TB_CMD_GRAS(nul)
    cas t = 105
      TB_CMD_ITALIQUE(nul)
    cas t = 117
      TB_CMD_SOULIGNE(nul)
    cas t = 122
      TB_CMD_ANNULER(nul)
    cas t = 121
      TB_CMD_RETABLIR(nul)
    cas t = 99
      TB_CMD_COPIER(nul)
    cas t = 120
      TB_CMD_COUPER(nul)
    cas t = 97
      TB_CMD_TOUT(nul)
    cas t = 100
      TB_CMD_RECOPIER_BAS(nul)
    cas t = 114
      TB_CMD_RECOPIER_DROITE(nul)
    cas t = 102
      TB_CMD_RECHERCHER(nul)
    cas t = 104
      TB_CMD_REMPLACER(nul)
    cas t = 115
      TB_CMD_ENREGISTRER(nul)
    cas t = 112
      TB_CMD_IMPRIMER(nul)
    cas t = 110
      TB_CMD_NOUVEAU(nul)
    cas t = 111
      CMD_OUVRIR(nul)
    cas t = 116 et m.maj
      TB_CMD_SOMME_AUTO(nul)
    cas t = 103
      TB_CMD_ATTEINDRE(nul)
    cas t = K.haut ou t = K.bas ou t = K.gauche ou t = K.droite
      locale dr = sisinon(t = K.haut, -1, sisinon(t = K.bas, 1, 0))
      locale dc = sisinon(t = K.gauche, -1, sisinon(t = K.droite, 1, 0))
      locale p = TB_BORD_DONNEES(f, sisinon(m.maj, s.xr ou s.r, s.r), sisinon(m.maj, s.xc ou s.c, s.c), dr, dc)
      TB_ALLER(p.r, p.c, m.maj)
    cas t = K.debut
      TB_ALLER(1, 1, m.maj)
    cas t = K.fin
      locale e = TB_ETENDUE(f)
      TB_ALLER(max(1, e.r), max(1, e.c), m.maj)
    cas t = 61 ou t = 43
      TB_CMD_ZOOM_PLUS(nul)
    cas t = 45
      TB_CMD_ZOOM_MOINS(nul)
    fincas
    TOUCHE_GLOBALE(ev)
    retourner
  finsi
  locale xr = sisinon(m.maj, s.xr ou s.r, s.r)
  locale xc = sisinon(m.maj, s.xc ou s.c, s.c)
  faire cas
  cas t = K.haut
    TB_ALLER(xr - 1, xc, m.maj)
  cas t = K.bas
    TB_ALLER(xr + 1, xc, m.maj)
  cas t = K.gauche
    TB_ALLER(xr, xc - 1, m.maj)
  cas t = K.droite
    TB_ALLER(xr, xc + 1, m.maj)
  cas t = K.entree ou t = K.pave_entree
    TB_ALLER(s.r + sisinon(m.maj, -1, 1), s.c, faux)
  cas t = K.tab
    TB_ALLER(s.r, s.c + sisinon(m.maj, -1, 1), faux)
    TBW.saisie:focus()
  cas t = K.pageh
    TB_ALLER(xr - max(1, #TBS.lignes - 2), xc, m.maj)
  cas t = K.pageb
    TB_ALLER(xr + max(1, #TBS.lignes - 2), xc, m.maj)
  cas t = K.debut
    TB_ALLER(xr, 1, m.maj)
  cas t = K.suppr ou t = K.retour
    TB_CMD_EFFACER(nul)
  cas t = K.f2
    TB_EDITER()
  cas t = K.f9
    TB_RECALCULER(TBS.cl)
    TB_AFFICHER()
    STATUT("Classeur recalculé.")
  cas t = K.echap
    TB_ALLER(s.r, s.c, faux)
  autrement
    TOUCHE_GLOBALE(ev)
  fincas
retourner

procedure TB_ADRESSE_TOUCHE(ev)
  locale K = TOUCHES()
  si ev.touche <> K.entree et ev.touche <> K.pave_entree
    retourner
  finsi
  UIW.cache["tb.adresse"] = nul
  locale t = majuscule(rogner(TBW.adresse.valeur ou ""))
  locale p = decouper(t, ":")
  locale a = LIRE_ADRESSE(p[1])
  si a = nul et TBS.cl.noms[t] <> nul
    locale d = TBS.cl.noms[t]
    TB_ALLER(d.r1, d.c1, faux)
    TB_ALLER(d.r2, d.c2, vrai)
    TBW.saisie:focus()
    retourner
  finsi
  si a = nul
    STATUT("Adresse non reconnue : " + t)
    retourner
  finsi
  TB_ALLER(a.r, a.c, faux)
  si #p > 1 et LIRE_ADRESSE(p[2]) <> nul
    locale b = LIRE_ADRESSE(p[2])
    TB_ALLER(b.r, b.c, vrai)
  finsi
  TBW.saisie:focus()
retourner

&& ------------------------------------------------------------------ souris

fonction TB_POINT(ev)
  && cellule sous la souris : {r, c, zone = "cellule"|"col"|"ligne"|"coin", bord (redimension)}
  locale sc = TBW.toile:versscene(ev.x, ev.y)
  locale x = sc.x, y = sc.y
  locale hw = TB_ENTETE_W(), hh = TB_ENTETE_H()
  locale res = {r = nul, c = nul, zone = "cellule", x = x, y = y}
  pour chaque c dans TBS.cols ou {}
    si x >= c.x et x < c.x + c.w
      res.c = c.c
    finsi
    si y < hh et abs(x - (c.x + c.w)) <= 4
      res.bord_c = c.c
    finsi
  suivant
  pour chaque r dans TBS.lignes ou {}
    si y >= r.y et y < r.y + r.h
      res.r = r.r
    finsi
    si x < hw et abs(y - (r.y + r.h)) <= 3
      res.bord_r = r.r
    finsi
  suivant
  si x < hw et y < hh
    res.zone = "coin"
  sinonsi y < hh
    res.zone = "col"
  sinonsi x < hw
    res.zone = "ligne"
  finsi
retourner res

procedure TB_SOURIS_BAS(ev)
  TB_VALIDER_SAISIE()
  TBW.saisie:focus()
  locale p = TB_POINT(ev)
  locale m = MODS(ev)
  locale f = TB_F()
  fen.suivisouris = vrai
  si p.bord_c <> nul
    TB_MEMO()
    TBS.glisse = {genre = "largeur", c = p.bord_c, x0 = p.x, w0 = TB_LARGEUR(f, p.bord_c)}
    retourner
  finsi
  si p.bord_r <> nul
    TB_MEMO()
    TBS.glisse = {genre = "hauteur", r = p.bord_r, y0 = p.y, h0 = TB_HAUTEUR(f, p.bord_r)}
    retourner
  finsi
  faire cas
  cas p.zone = "coin"
    TB_CMD_TOUT(nul)
  cas p.zone = "col" et p.c <> nul
    si m.maj
      f.sel.c1 = min(f.sel.c, p.c)
      f.sel.c2 = max(f.sel.c, p.c)
    sinon
      f.sel = {r1 = 1, r2 = 1048576, c1 = p.c, c2 = p.c, r = f.vue.l0, c = p.c, ar = 1, ac = p.c}
    finsi
    f.sel.r1 = 1
    f.sel.r2 = 1048576
    TBS.glisse = {genre = "cols", c0 = p.c}
  cas p.zone = "ligne" et p.r <> nul
    si m.maj
      f.sel.r1 = min(f.sel.r, p.r)
      f.sel.r2 = max(f.sel.r, p.r)
    sinon
      f.sel = {r1 = p.r, r2 = p.r, c1 = 1, c2 = 1024, r = p.r, c = f.vue.c0, ar = p.r, ac = 1}
    finsi
    f.sel.c1 = 1
    f.sel.c2 = 1024
    TBS.glisse = {genre = "lignes", r0 = p.r}
  cas p.r <> nul et p.c <> nul
    TB_ALLER(p.r, p.c, m.maj)
    TBS.glisse = {genre = "cellules"}
    retourner
  fincas
  TB_AFFICHER()
  TB_UI_ETAT()
retourner

procedure TB_SOURIS_DEPLACE(ev)
  si TBS.glisse = nul
    retourner
  finsi
  locale p = TB_POINT(ev)
  locale f = TB_F()
  locale g = TBS.glisse
  faire cas
  cas g.genre = "largeur"
    f.larg[g.c] = max(12, arrondi(g.w0 + (p.x - g.x0) / TBS.zoom))
  cas g.genre = "hauteur"
    f.haut[g.r] = max(10, arrondi(g.h0 + (p.y - g.y0) / TBS.zoom))
  cas g.genre = "cellules" et p.r <> nul et p.c <> nul
    si p.r <> f.sel.xr ou p.c <> f.sel.xc
      TB_ALLER(p.r, p.c, vrai)
    finsi
    retourner
  cas g.genre = "cols" et p.c <> nul
    f.sel.c1 = min(g.c0, p.c)
    f.sel.c2 = max(g.c0, p.c)
  cas g.genre = "lignes" et p.r <> nul
    f.sel.r1 = min(g.r0, p.r)
    f.sel.r2 = max(g.r0, p.r)
  fincas
  TB_AFFICHER()
retourner

procedure TB_SOURIS_HAUT(ev)
  si TBS.glisse <> nul et (TBS.glisse.genre = "largeur" ou TBS.glisse.genre = "hauteur")
    TBS.cl.modifie = vrai
  finsi
  TBS.glisse = nul
  fen.suivisouris = faux
  TB_UI_ETAT()
  TBW.saisie:focus()
retourner

procedure TB_DOUBLECLIC(ev)
  locale p = TB_POINT(ev)
  si p.bord_c <> nul
    TB_AJUSTER_COLONNE(p.bord_c)
    retourner
  finsi
  si p.zone = "cellule"
    TB_EDITER()
  finsi
retourner

procedure TB_MOLETTE(ev)
  locale m = MODS(ev)
  locale f = TB_F()
  si m.cmd
    si ev.dy > 0
      TB_CMD_ZOOM_PLUS(nul)
    sinon
      TB_CMD_ZOOM_MOINS(nul)
    finsi
    retourner
  finsi
  locale d = entier(ev.dy ou 0) * 3
  si m.maj
    f.vue.c0 = max(1, f.vue.c0 - d)
  sinon
    f.vue.l0 = max(1, f.vue.l0 - d)
  finsi
  TB_AFFICHER()
retourner

procedure TB_CLIC_DROIT(ev)
  TBW.toile:menucontextuel("Couper", "Copier", "Coller", "Collage spécial (valeurs)", "Effacer le contenu", "-", "Insérer une ligne", "Insérer une colonne", "Supprimer la ligne", "Supprimer la colonne", "-", "Format des cellules…", "Trier…", "Nouveau graphique…")
retourner

procedure TB_MENU_CONTEXTE(ev)
  si ev.texte <> nul et ev.texte <> ""
    EXECUTER_LIBELLE("tableur", ev.texte)
  finsi
retourner

&& ------------------------------------------------------------------ zoom

procedure TB_CMD_ZOOM_PLUS(ev)
  TBS.zoom = min(3, arrondi(TBS.zoom * 1.15, 2))
  TB_AFFICHER()
  TB_UI_ETAT()
retourner

procedure TB_CMD_ZOOM_MOINS(ev)
  TBS.zoom = max(0.4, arrondi(TBS.zoom / 1.15, 2))
  TB_AFFICHER()
  TB_UI_ETAT()
retourner

procedure TB_CMD_ZOOM_100(ev)
  TBS.zoom = 1
  TB_AFFICHER()
  TB_UI_ETAT()
retourner
