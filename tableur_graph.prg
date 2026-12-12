&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Tableur : graphiques (colonnes, colonnes empilées, barres, lignes, aires, secteurs, anneau,
&& nuage de points, radar), fenêtre de graphique, export PNG/PDF, copie dans le traitement de texte ;
&& modèles de classeurs et registre des commandes du tableur

fonction TB_TYPES_GRAPHIQUES()
retourner {"Colonnes", "Colonnes empilées", "Barres", "Lignes", "Aires", "Secteurs", "Anneau", "Nuage de points", "Radar"}

fonction TB_PALETTE_GRAPHIQUE()
retourner {"#2E75B6", "#ED7D31", "#70AD47", "#FFC000", "#7030A0", "#C00000", "#00B0F0", "#A5A5A5", "#264478", "#9E480E"}

procedure TB_CMD_GRAPHIQUE(ev)
  locale f = TB_F()
  locale z = TB_ZONE_COURANTE(f)
  FORMULAIRE("Nouveau graphique", { ;
    {cle = "plage", libelle = "Données", genre = "texte", valeur = ADRESSE(z.r1, z.c1) + ":" + ADRESSE(z.r2, z.c2)}, ;
    {cle = "type", libelle = "Type", genre = "combo", choix = TB_TYPES_GRAPHIQUES(), valeur = "Colonnes"}, ;
    {cle = "titre", libelle = "Titre", genre = "texte", valeur = ""}, ;
    {cle = "series", libelle = "Séries", genre = "radio", choix = {"En colonnes", "En lignes"}, valeur = 1}, ;
    {cle = "legende", libelle = "Légende", genre = "case", texte = "afficher la légende", valeur = vrai}, ;
    {cle = "quad", libelle = "Quadrillage", genre = "case", texte = "lignes horizontales", valeur = vrai}, ;
    {cle = "valeurs", libelle = "Étiquettes", genre = "case", texte = "afficher les valeurs", valeur = faux}, ;
    {cle = "tx", libelle = "Titre de l'axe horizontal", genre = "texte", valeur = ""}, ;
    {cle = "ty", libelle = "Titre de l'axe vertical", genre = "texte", valeur = ""} ;
  }, @TB_CMD_GRAPHIQUE_OK, 560, 470)
retourner

procedure TB_CMD_GRAPHIQUE_OK(v)
  locale p = decouper(majuscule(v.plage ou ""), ":")
  locale a = LIRE_ADRESSE(p[1] ou "")
  locale b = LIRE_ADRESSE(p[2] ou p[1] ou "")
  si a = nul ou b = nul
    ui.alerte("Plage de données invalide (exemple : A1:C8).", "attention", "Graphique")
    retourner
  finsi
  locale f = TB_F()
  locale g = {nom = "Graphique " + (#f.graphs + 1), type = v.type, titre = v.titre, r1 = min(a.r, b.r), c1 = min(a.c, b.c), r2 = max(a.r, b.r), c2 = max(a.c, b.c), ;
              lignes = v.series = 2, legende = v.legende, quadrillage = v.quad, valeurs = v.valeurs, tx = v.tx, ty = v.ty}
  si v.contexte_ <> nul
    locale i = v.contexte_
    g.nom = f.graphs[i].nom
    f.graphs[i] = g
  sinon
    inserer(f.graphs, g)
  finsi
  TBS.cl.modifie = vrai
  TB_FENETRE_GRAPHIQUE(g)
retourner

procedure TB_CMD_GRAPHIQUES(ev)
  locale f = TB_F()
  si #f.graphs = 0
    STATUT("Aucun graphique sur cette feuille : sélectionnez des données puis « Nouveau graphique ».")
    retourner
  finsi
  locale items = {}
  pour chaque g dans f.graphs
    inserer(items, {libelle = "▥ " + g.nom, detail = g.type + " · " + ADRESSE(g.r1, g.c1) + ":" + ADRESSE(g.r2, g.c2) + sisinon((g.titre ou "") <> "", " · " + g.titre, ""), valeur = g})
  suivant
  QUICKPICK("Graphiques de la feuille « " + f.nom + " »", items, @TB_FENETRE_GRAPHIQUE)
retourner

fonction TB_DONNEES_GRAPHIQUE(f, g)
  && {categories = {…}, series = {{nom, valeurs}}}
  locale nl = g.r2 - g.r1 + 1, nc = g.c2 - g.c1 + 1
  locale M = {}
  pour i = 1 a nl
    locale rr = {}
    pour j = 1 a nc
      locale cel = TB_CEL(f, g.r1 + i - 1, g.c1 + j - 1)
      inserer(rr, sisinon(cel = nul, nul, cel.val))
    suivant
    inserer(M, rr)
  suivant
  si g.lignes
    && transposition : séries en lignes
    locale T = {}
    pour j = 1 a nc
      locale rr = {}
      pour i = 1 a nl
        inserer(rr, M[i][j])
      suivant
      inserer(T, rr)
    suivant
    M = T
    locale x = nl
    nl = nc
    nc = x
  finsi
  locale entete = nl > 1 et (type(M[1][nc]) = "chaine" ou (nc > 1 et type(M[1][2]) = "chaine"))
  locale cats_col = nc > 1 et type(M[sisinon(entete, 2, 1)][1]) <> "nombre"
  && une première colonne de dates ou de nombres sert d'abscisse aux nuages de points
  si g.type = "Nuage de points" et nc > 1
    cats_col = vrai
  finsi
  locale d = {categories = {}, series = {}}
  locale i0 = sisinon(entete, 2, 1)
  locale j0 = sisinon(cats_col, 2, 1)
  pour i = i0 a nl
    inserer(d.categories, sisinon(cats_col, M[i][1], i - i0 + 1))
  suivant
  pour j = j0 a nc
    locale s = {nom = sisinon(entete, TB_TXT(M[1][j]), "Série " + (j - j0 + 1)), valeurs = {}}
    si non entete et g.noms <> nul et g.noms[j - j0 + 1] <> nul
      s.nom = g.noms[j - j0 + 1]
    finsi
    pour i = i0 a nl
      locale v = M[i][j]
      inserer(s.valeurs, sisinon(type(v) = "nombre", v, nul))
    suivant
    inserer(d.series, s)
  suivant
retourner d

fonction TB_ECHELLE_AXE(mn, mx)
  && graduations « rondes »
  si mn = mx
    mx = mn + 1
  finsi
  locale etendue = mx - mn
  locale brut = etendue / 5
  locale p = 10 ^ plancher(log(brut) / log(10))
  locale pas = p
  pour chaque m dans {1, 2, 2.5, 5, 10}
    si m * p >= brut
      pas = m * p
      sortir
    finsi
  suivant
  retourner {min = plancher(mn / pas) * pas, max = plafond(mx / pas) * pas, pas = pas}

fonction TB_ETIQ(v)
  si type(v) = "nombre" et abs(v) >= 10000
    retourner FMT_NOMBRE(v, 0, vrai)
  finsi
retourner TB_TXT(v)

fonction TB_SVG_GRAPHIQUE(f, g, W, H)
  locale d = TB_DONNEES_GRAPHIQUE(f, g)
  locale pal = TB_PALETTE_GRAPHIQUE()
  locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + W + "' height='" + H + "' viewBox='0 0 " + W + " " + H + "'><rect width='" + W + "' height='" + H + "' fill='#FFFFFF'/>"}
  locale haut = 20
  si (g.titre ou "") <> ""
    inserer(l, "<text x='" + F2(W / 2) + "' y='30' font-family='Poppins' font-weight='bold' font-size='17' text-anchor='middle' fill='#1F2937'>" + XESC(g.titre) + "</text>")
    haut = 50
  finsi
  locale droite_ = W - 20
  si g.legende
    droite_ = W - 170
    locale y = haut + 10
    pour i = 1 a #d.series
      si g.type = "Secteurs" ou g.type = "Anneau"
        sortir
      finsi
      inserer(l, "<rect x='" + F2(droite_ + 20) + "' y='" + F2(y) + "' width='12' height='12' rx='2' fill='" + pal[(i - 1) % #pal + 1] + "'/>")
      inserer(l, "<text x='" + F2(droite_ + 38) + "' y='" + F2(y + 10.5) + "' font-family='Poppins' font-size='12' fill='#374151'>" + XESC(gauche(d.series[i].nom, 20)) + "</text>")
      y += 20
    suivant
  finsi
  locale n = #d.categories
  si n = 0 ou #d.series = 0
    inserer(l, "<text x='" + F2(W / 2) + "' y='" + F2(H / 2) + "' font-family='Poppins' font-size='14' text-anchor='middle' fill='#6B7280'>Aucune donnée numérique dans la plage</text></svg>")
    retourner joindre(l, "")
  finsi
  && secteurs et anneau : première série
  si g.type = "Secteurs" ou g.type = "Anneau"
    locale s = d.series[1]
    locale total = 0
    pour chaque v dans s.valeurs
      total += max(0, v ou 0)
    suivant
    locale cx = (20 + droite_) / 2, cy = (haut + H - 20) / 2
    locale R = min(droite_ - 20, H - haut - 30) / 2
    locale a = -pi() / 2
    pour i = 1 a n
      locale v = max(0, s.valeurs[i] ou 0)
      si total > 0 et v > 0
        locale da = 2 * pi() * v / total
        locale x1 = cx + R * cos(a), y1 = cy + R * sin(a)
        locale x2 = cx + R * cos(a + da), y2 = cy + R * sin(a + da)
        locale grand = sisinon(da > pi(), 1, 0)
        si da >= 2 * pi() - 1e-6
          inserer(l, "<circle cx='" + F2(cx) + "' cy='" + F2(cy) + "' r='" + F2(R) + "' fill='" + pal[(i - 1) % #pal + 1] + "'/>")
        sinon
          inserer(l, "<path d='M" + F2(cx) + "," + F2(cy) + " L" + F2(x1) + "," + F2(y1) + " A" + F2(R) + "," + F2(R) + " 0 " + grand + ",1 " + F2(x2) + "," + F2(y2) + " Z' fill='" + pal[(i - 1) % #pal + 1] + "' stroke='#FFFFFF' stroke-width='2'/>")
        finsi
        locale am = a + da / 2
        locale pc = arrondi(v / total * 100)
        inserer(l, "<text x='" + F2(cx + R * 0.68 * cos(am)) + "' y='" + F2(cy + R * 0.68 * sin(am) + 4) + "' font-family='Poppins' font-size='12' font-weight='bold' text-anchor='middle' fill='#FFFFFF'>" + sisinon(g.valeurs, TB_ETIQ(v), pc + " %") + "</text>")
        a += da
      finsi
    suivant
    si g.type = "Anneau"
      inserer(l, "<circle cx='" + F2(cx) + "' cy='" + F2(cy) + "' r='" + F2(R * 0.5) + "' fill='#FFFFFF'/>")
    finsi
    si g.legende
      locale y = haut + 10
      pour i = 1 a min(n, 18)
        inserer(l, "<rect x='" + F2(droite_ + 20) + "' y='" + F2(y) + "' width='12' height='12' rx='2' fill='" + pal[(i - 1) % #pal + 1] + "'/>")
        inserer(l, "<text x='" + F2(droite_ + 38) + "' y='" + F2(y + 10.5) + "' font-family='Poppins' font-size='12' fill='#374151'>" + XESC(gauche(TB_TXT(d.categories[i]), 20)) + "</text>")
        y += 20
      suivant
    finsi
    inserer(l, "</svg>")
    retourner joindre(l, "")
  finsi
  && radar
  si g.type = "Radar"
    locale cx = (20 + droite_) / 2, cy = (haut + H - 20) / 2
    locale R = min(droite_ - 60, H - haut - 60) / 2
    locale mx = 0
    pour chaque s dans d.series
      pour chaque v dans s.valeurs
        mx = max(mx, v ou 0)
      suivant
    suivant
    locale ech = TB_ECHELLE_AXE(0, mx)
    pour k = 1 a 5
      locale pts = {}
      pour i = 1 a n
        locale a = -pi() / 2 + 2 * pi() * (i - 1) / n
        inserer(pts, F2(cx + R * k / 5 * cos(a)) + "," + F2(cy + R * k / 5 * sin(a)))
      suivant
      inserer(l, "<polygon points='" + joindre(pts, " ") + "' fill='none' stroke='#E5E7EB' stroke-width='1'/>")
    suivant
    pour i = 1 a n
      locale a = -pi() / 2 + 2 * pi() * (i - 1) / n
      inserer(l, "<line x1='" + F2(cx) + "' y1='" + F2(cy) + "' x2='" + F2(cx + R * cos(a)) + "' y2='" + F2(cy + R * sin(a)) + "' stroke='#E5E7EB'/>")
      inserer(l, "<text x='" + F2(cx + (R + 16) * cos(a)) + "' y='" + F2(cy + (R + 16) * sin(a) + 4) + "' font-family='Poppins' font-size='11' text-anchor='middle' fill='#4B5563'>" + XESC(gauche(TB_TXT(d.categories[i]), 14)) + "</text>")
    suivant
    pour ks = 1 a #d.series
      locale pts = {}
      pour i = 1 a n
        locale a = -pi() / 2 + 2 * pi() * (i - 1) / n
        locale rr = R * (d.series[ks].valeurs[i] ou 0) / ech.max
        inserer(pts, F2(cx + rr * cos(a)) + "," + F2(cy + rr * sin(a)))
      suivant
      inserer(l, "<polygon points='" + joindre(pts, " ") + "' fill='" + pal[(ks - 1) % #pal + 1] + "' fill-opacity='0.25' stroke='" + pal[(ks - 1) % #pal + 1] + "' stroke-width='2'/>")
    suivant
    inserer(l, "</svg>")
    retourner joindre(l, "")
  finsi
  && axes cartésiens
  locale empile = g.type = "Colonnes empilées"
  locale mn = 0, mx = 0
  pour i = 1 a n
    locale pos_ = 0, neg = 0
    pour chaque s dans d.series
      locale v = s.valeurs[i]
      si v <> nul
        si empile
          si v >= 0
            pos_ += v
          sinon
            neg += v
          finsi
        sinon
          mn = min(mn, v)
          mx = max(mx, v)
        finsi
      finsi
    suivant
    si empile
      mn = min(mn, neg)
      mx = max(mx, pos_)
    finsi
  suivant
  && nuage : abscisses numériques
  locale xmn = 0, xmx = 1
  locale nuage = g.type = "Nuage de points"
  si nuage
    xmn = 1e300
    xmx = -1e300
    pour chaque c dans d.categories
      si type(c) = "nombre"
        xmn = min(xmn, c)
        xmx = max(xmx, c)
      finsi
    suivant
    si xmn > xmx
      xmn = 0
      xmx = n
    finsi
    mn = 1e300
    mx = -1e300
    pour chaque s dans d.series
      pour chaque v dans s.valeurs
        si v <> nul
          mn = min(mn, v)
          mx = max(mx, v)
        finsi
      suivant
    suivant
    si mn > mx
      mn = 0
      mx = 1
    finsi
  finsi
  locale ech = TB_ECHELLE_AXE(mn, mx)
  locale barres = g.type = "Barres"
  locale gx = 70 + sisinon((g.ty ou "") <> "", 18, 0)
  locale gy = haut + 10
  locale gw = droite_ - gx
  locale gh = H - gy - 50 - sisinon((g.tx ou "") <> "", 18, 0)
  && graduations de valeurs
  locale v = ech.min
  tantque v <= ech.max + ech.pas / 1000
    si barres
      locale x = gx + gw * (v - ech.min) / (ech.max - ech.min)
      si g.quadrillage
        inserer(l, "<line x1='" + F2(x) + "' y1='" + F2(gy) + "' x2='" + F2(x) + "' y2='" + F2(gy + gh) + "' stroke='#E5E7EB'/>")
      finsi
      inserer(l, "<text x='" + F2(x) + "' y='" + F2(gy + gh + 16) + "' font-family='Poppins' font-size='11' text-anchor='middle' fill='#6B7280'>" + TB_ETIQ(arrondi(v, 6)) + "</text>")
    sinon
      locale y = gy + gh - gh * (v - ech.min) / (ech.max - ech.min)
      si g.quadrillage
        inserer(l, "<line x1='" + F2(gx) + "' y1='" + F2(y) + "' x2='" + F2(gx + gw) + "' y2='" + F2(y) + "' stroke='#E5E7EB'/>")
      finsi
      inserer(l, "<text x='" + F2(gx - 6) + "' y='" + F2(y + 4) + "' font-family='Poppins' font-size='11' text-anchor='end' fill='#6B7280'>" + TB_ETIQ(arrondi(v, 6)) + "</text>")
    finsi
    v += ech.pas
  fintantque
  inserer(l, "<line x1='" + F2(gx) + "' y1='" + F2(gy + gh) + "' x2='" + F2(gx + gw) + "' y2='" + F2(gy + gh) + "' stroke='#9CA3AF'/>")
  inserer(l, "<line x1='" + F2(gx) + "' y1='" + F2(gy) + "' x2='" + F2(gx) + "' y2='" + F2(gy + gh) + "' stroke='#9CA3AF'/>")
  si (g.tx ou "") <> ""
    inserer(l, "<text x='" + F2(gx + gw / 2) + "' y='" + F2(H - 12) + "' font-family='Poppins' font-size='12' text-anchor='middle' fill='#374151'>" + XESC(g.tx) + "</text>")
  finsi
  si (g.ty ou "") <> ""
    inserer(l, "<text x='18' y='" + F2(gy + gh / 2) + "' font-family='Poppins' font-size='12' text-anchor='middle' fill='#374151' transform='rotate(-90 18 " + F2(gy + gh / 2) + ")'>" + XESC(g.ty) + "</text>")
  finsi
  locale ns = #d.series
  locale pas_cat = sisinon(barres, gh, gw) / n
  && étiquettes de catégories
  si non nuage
    locale saut = max(1, plafond(n * 60 / max(1, sisinon(barres, gh * 2, gw))))
    pour i = 1 a n
      si (i - 1) % saut = 0
        locale t = gauche(TB_TXT(d.categories[i]), 16)
        si barres
          inserer(l, "<text x='" + F2(gx - 6) + "' y='" + F2(gy + pas_cat * (i - 0.5) + 4) + "' font-family='Poppins' font-size='11' text-anchor='end' fill='#4B5563'>" + XESC(t) + "</text>")
        sinon
          inserer(l, "<text x='" + F2(gx + pas_cat * (i - 0.5)) + "' y='" + F2(gy + gh + 16) + "' font-family='Poppins' font-size='11' text-anchor='middle' fill='#4B5563'>" + XESC(t) + "</text>")
        finsi
      finsi
    suivant
  sinon
    locale ex = TB_ECHELLE_AXE(xmn, xmx)
    xmn = ex.min
    xmx = ex.max
    locale xv = ex.min
    tantque xv <= ex.max + ex.pas / 1000
      inserer(l, "<text x='" + F2(gx + gw * (xv - xmn) / (xmx - xmn)) + "' y='" + F2(gy + gh + 16) + "' font-family='Poppins' font-size='11' text-anchor='middle' fill='#6B7280'>" + TB_ETIQ(arrondi(xv, 6)) + "</text>")
      xv += ex.pas
    fintantque
  finsi
  locale vy = (ech.max - ech.min)
  locale zero_y = gy + gh - gh * (0 - ech.min) / vy
  locale zero_x = gx + gw * (0 - ech.min) / vy
  && tracés
  faire cas
  cas g.type = "Colonnes" ou g.type = "Barres"
    locale bw = pas_cat * 0.75 / ns
    pour ks = 1 a ns
      pour i = 1 a n
        locale v = d.series[ks].valeurs[i]
        si v <> nul
          locale coul = pal[(ks - 1) % #pal + 1]
          si barres
            locale y = gy + pas_cat * (i - 1) + pas_cat * 0.125 + bw * (ks - 1)
            locale x = gx + gw * (v - ech.min) / vy
            inserer(l, "<rect x='" + F2(min(x, zero_x)) + "' y='" + F2(y) + "' width='" + F2(abs(x - zero_x)) + "' height='" + F2(bw * 0.92) + "' fill='" + coul + "'/>")
            si g.valeurs
              inserer(l, "<text x='" + F2(max(x, zero_x) + 4) + "' y='" + F2(y + bw * 0.6) + "' font-family='Poppins' font-size='10' fill='#374151'>" + TB_ETIQ(v) + "</text>")
            finsi
          sinon
            locale x = gx + pas_cat * (i - 1) + pas_cat * 0.125 + bw * (ks - 1)
            locale y = gy + gh - gh * (v - ech.min) / vy
            inserer(l, "<rect x='" + F2(x) + "' y='" + F2(min(y, zero_y)) + "' width='" + F2(bw * 0.92) + "' height='" + F2(abs(y - zero_y)) + "' fill='" + coul + "'/>")
            si g.valeurs
              inserer(l, "<text x='" + F2(x + bw / 2) + "' y='" + F2(min(y, zero_y) - 4) + "' font-family='Poppins' font-size='10' text-anchor='middle' fill='#374151'>" + TB_ETIQ(v) + "</text>")
            finsi
          finsi
        finsi
      suivant
    suivant
  cas g.type = "Colonnes empilées"
    pour i = 1 a n
      locale haut_pos = 0, haut_neg = 0
      pour ks = 1 a ns
        locale v = d.series[ks].valeurs[i]
        si v <> nul et v <> 0
          locale base = sisinon(v >= 0, haut_pos, haut_neg)
          locale y0 = gy + gh - gh * (base - ech.min) / vy
          locale y1 = gy + gh - gh * (base + v - ech.min) / vy
          inserer(l, "<rect x='" + F2(gx + pas_cat * (i - 0.85)) + "' y='" + F2(min(y0, y1)) + "' width='" + F2(pas_cat * 0.7) + "' height='" + F2(abs(y1 - y0)) + "' fill='" + pal[(ks - 1) % #pal + 1] + "' stroke='#FFFFFF' stroke-width='0.5'/>")
          si v >= 0
            haut_pos += v
          sinon
            haut_neg += v
          finsi
        finsi
      suivant
    suivant
  cas g.type = "Lignes" ou g.type = "Aires" ou nuage
    pour ks = ns a 1 pas -1
      locale pts = {}
      locale coul = pal[(ks - 1) % #pal + 1]
      pour i = 1 a n
        locale v = d.series[ks].valeurs[i]
        si v <> nul
          locale x = sisinon(nuage, gx + gw * ((d.categories[i] ou 0) - xmn) / max(1e-12, xmx - xmn), gx + pas_cat * (i - 0.5))
          locale y = gy + gh - gh * (v - ech.min) / vy
          inserer(pts, {x = x, y = y, v = v})
        finsi
      suivant
      si #pts > 0
        locale chemin = {}
        pour chaque p dans pts
          inserer(chemin, F2(p.x) + "," + F2(p.y))
        suivant
        si g.type = "Aires"
          inserer(l, "<polygon points='" + F2(pts[1].x) + "," + F2(zero_y) + " " + joindre(chemin, " ") + " " + F2(pts[#pts].x) + "," + F2(zero_y) + "' fill='" + coul + "' fill-opacity='0.45' stroke='" + coul + "' stroke-width='2'/>")
        sinonsi non nuage
          inserer(l, "<polyline points='" + joindre(chemin, " ") + "' fill='none' stroke='" + coul + "' stroke-width='2.5' stroke-linejoin='round'/>")
        finsi
        pour chaque p dans pts
          si g.type <> "Aires"
            inserer(l, "<circle cx='" + F2(p.x) + "' cy='" + F2(p.y) + "' r='" + sisinon(nuage, "4.5", "3.5") + "' fill='" + coul + "' stroke='#FFFFFF' stroke-width='1'/>")
          finsi
          si g.valeurs
            inserer(l, "<text x='" + F2(p.x) + "' y='" + F2(p.y - 8) + "' font-family='Poppins' font-size='10' text-anchor='middle' fill='#374151'>" + TB_ETIQ(p.v) + "</text>")
          finsi
        suivant
      finsi
    suivant
  fincas
  inserer(l, "</svg>")
retourner joindre(l, "")

procedure TB_FENETRE_GRAPHIQUE(g)
  locale f = TB_F()
  locale fw = ui.fenetre{titre = g.nom + " — " + g.type + sisinon((g.titre ou "") <> "", " — " + g.titre, ""), largeur = 900, hauteur = 640, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  locale r = fw:ajouter(ui.rangee())
  r.ancrage = "haut"
  r.marge = 4
  r.espacement = 4
  TBS.graph_courant = {g = g, feuille = f, fen = fw}
  OUTIL(r, "Modifier…", @TB_GRAPH_MODIFIER, "Type, titre, données, légende")
  locale ty = r:ajouter(ui.combo())
  pour chaque t dans TB_TYPES_GRAPHIQUES()
    ty:ajouter(t)
  suivant
  COMBO_FIXER(ty, TB_TYPES_GRAPHIQUES(), g.type)
  ty.largeurfixe = 170
  ty.surselection = @TB_GRAPH_TYPE
  TBS.graph_courant.combo = ty
  OUTIL(r, "Exporter PNG…", @TB_GRAPH_PNG, "Image PNG")
  OUTIL(r, "Exporter PDF…", @TB_GRAPH_PDF, "PDF vectoriel")
  OUTIL(r, "Copier dans le traitement de texte", @TB_GRAPH_VERS_TEXTE, "Insère le graphique comme image dans le document de texte actif")
  OUTIL(r, "Supprimer", @TB_GRAPH_SUPPRIMER, "Supprimer ce graphique")
  locale t = fw:ajouter(ui.toile{mode = "galerie"})
  t.ancrage = "centre"
  TBS.graph_courant.toile = t
  t:chargerpages({TB_SVG_GRAPHIQUE(f, g, 860, 560)}, {colonnes = 1, ecart = 10})
retourner

procedure TB_GRAPH_RAFRAICHIR()
  locale gc = TBS.graph_courant
  gc.toile:chargerpages({TB_SVG_GRAPHIQUE(gc.feuille, gc.g, 860, 560)}, {colonnes = 1, ecart = 10})
retourner

procedure TB_GRAPH_TYPE(ev)
  locale gc = TBS.graph_courant
  gc.g.type = COMBO_LIRE(gc.combo, TB_TYPES_GRAPHIQUES())
  TBS.cl.modifie = vrai
  TB_GRAPH_RAFRAICHIR()
retourner

procedure TB_GRAPH_MODIFIER(ev)
  locale gc = TBS.graph_courant
  locale g = gc.g
  gc.fen:fermer()
  FORMULAIRE("Modifier « " + g.nom + " »", { ;
    {cle = "plage", libelle = "Données", genre = "texte", valeur = ADRESSE(g.r1, g.c1) + ":" + ADRESSE(g.r2, g.c2)}, ;
    {cle = "type", libelle = "Type", genre = "combo", choix = TB_TYPES_GRAPHIQUES(), valeur = g.type}, ;
    {cle = "titre", libelle = "Titre", genre = "texte", valeur = g.titre ou ""}, ;
    {cle = "series", libelle = "Séries", genre = "radio", choix = {"En colonnes", "En lignes"}, valeur = sisinon(g.lignes, 2, 1)}, ;
    {cle = "legende", libelle = "Légende", genre = "case", texte = "afficher la légende", valeur = g.legende}, ;
    {cle = "quad", libelle = "Quadrillage", genre = "case", texte = "lignes horizontales", valeur = g.quadrillage}, ;
    {cle = "valeurs", libelle = "Étiquettes", genre = "case", texte = "afficher les valeurs", valeur = g.valeurs}, ;
    {cle = "tx", libelle = "Titre de l'axe horizontal", genre = "texte", valeur = g.tx ou ""}, ;
    {cle = "ty", libelle = "Titre de l'axe vertical", genre = "texte", valeur = g.ty ou ""} ;
  }, @TB_CMD_GRAPHIQUE_OK, 560, 470, INDEX_DE(gc.feuille.graphs, g))
retourner

procedure TB_GRAPH_PNG(ev)
  locale gc = TBS.graph_courant
  locale c = ui.enregistrerfichier{titre = "Exporter le graphique", dossier = DOSSIER_DOCUMENTS(), nom = gc.g.nom + ".png", filtre = "PNG|*.png"}
  si c <> nul
    pub.png(TB_SVG_GRAPHIQUE(gc.feuille, gc.g, 860, 560), AVEC_EXTENSION(c, "png"), 1720)
    STATUT("Image écrite : " + c)
  finsi
retourner

procedure TB_GRAPH_PDF(ev)
  locale gc = TBS.graph_courant
  locale c = ui.enregistrerfichier{titre = "Exporter le graphique", dossier = DOSSIER_DOCUMENTS(), nom = gc.g.nom + ".pdf", filtre = "PDF|*.pdf"}
  si c <> nul
    pub.pdfsvg(AVEC_EXTENSION(c, "pdf"), {TB_SVG_GRAPHIQUE(gc.feuille, gc.g, 860, 560)}, {titre = gc.g.titre ou gc.g.nom})
    STATUT("PDF écrit : " + c)
  finsi
retourner

procedure TB_GRAPH_VERS_TEXTE(ev)
  locale gc = TBS.graph_courant
  locale d = fichier.joindre(fichier.dossiertemp(), "popcorn_images")
  si non fichier.existe(d)
    fichier.creerdossier(d)
  finsi
  locale c = fichier.joindre(d, "graphique-" + entier(horodatage()) + ".png")
  pub.png(TB_SVG_GRAPHIQUE(gc.feuille, gc.g, 860, 560), c, 1720)
  gc.fen:fermer()
  OUVRIR_ESPACE("texte")
  locale lc = TXS.doc.geo.lc ou 450
  TX_INSERER_BLOC({genre = "image", fichier = c, nom = fichier.nom(c), donnees = fichier.lireoctets(c), largeur = lc, hauteur = lc * 560 / 860, al = "c"})
  STATUT("Graphique inséré dans « " + TXS.doc.titre + " ».")
retourner

procedure TB_GRAPH_SUPPRIMER(ev)
  locale gc = TBS.graph_courant
  locale i = INDEX_DE(gc.feuille.graphs, gc.g)
  si i > 0
    retirer(gc.feuille.graphs, i)
  finsi
  gc.fen:fermer()
  TBS.cl.modifie = vrai
retourner

&& ------------------------------------------------------------------ modèles de classeurs

procedure TB_LIGNE(f, r, valeurs)
  pour i = 1 a #valeurs
    si valeurs[i] <> nul et valeurs[i] <> ""
      TB_ECRIRE(f, r, i, chaine(valeurs[i]))
    finsi
  suivant
retourner

procedure TB_STYLE_PLAGE(f, r1, c1, r2, c2, fm)
  pour r = r1 a r2
    pour c = c1 a c2
      locale cel = TB_CEL_CREER(f, r, c)
      si cel.fmt = nul
        cel.fmt = {}
      finsi
      pour chaque k, v dans fm
        cel.fmt[k] = COPIE(v)
      suivant
    suivant
  suivant
retourner

fonction TB_MODELE(nom)
  locale cl = TB_NOUVEAU(nom)
  locale f = cl.feuilles[1]
  locale titre = {G = vrai, TAILLE = 16, COUL = "#1F4E79", POLICE = "Poppins Medium"}
  locale ent = {G = vrai, FOND = "#1F4E79", COUL = "#FFFFFF", AL = "c"}
  locale euro = {NUM = "monetaire", DEC = 2}
  f.haut[1] = 30
  faire cas
  cas nom = "Budget familial"
    f.nom = "Budget"
    TB_LIGNE(f, 1, {"Budget familial " + CIVIL(AUJOURDHUI()).a})
    TB_STYLE_PLAGE(f, 1, 1, 1, 1, titre)
    TB_LIGNE(f, 3, {"Poste", "Janvier", "Février", "Mars", "Total", "Moyenne"})
    TB_STYLE_PLAGE(f, 3, 1, 3, 6, ent)
    TB_LIGNE(f, 4, {"Salaires", "2850", "2850", "2920"})
    TB_LIGNE(f, 5, {"Autres revenus", "120", "80", "150"})
    TB_LIGNE(f, 6, {"Total revenus"})
    TB_LIGNE(f, 8, {"Logement", "850", "850", "850"})
    TB_LIGNE(f, 9, {"Alimentation", "520", "480", "545"})
    TB_LIGNE(f, 10, {"Transports", "160", "140", "175"})
    TB_LIGNE(f, 11, {"Énergie", "130", "125", "110"})
    TB_LIGNE(f, 12, {"Loisirs", "150", "90", "210"})
    TB_LIGNE(f, 13, {"Épargne", "300", "300", "300"})
    TB_LIGNE(f, 14, {"Total dépenses"})
    TB_LIGNE(f, 16, {"Solde du mois"})
    pour c = 2 a 4
      locale L = COL_NOM(c)
      TB_ECRIRE(f, 6, c, "=SOMME(" + L + "4:" + L + "5)")
      TB_ECRIRE(f, 14, c, "=SOMME(" + L + "8:" + L + "13)")
      TB_ECRIRE(f, 16, c, "=" + L + "6-" + L + "14")
    suivant
    pour chaque r dans {4, 5, 6, 8, 9, 10, 11, 12, 13, 14, 16}
      TB_ECRIRE(f, r, 5, "=SOMME(B" + r + ":D" + r + ")")
      TB_ECRIRE(f, r, 6, "=MOYENNE(B" + r + ":D" + r + ")")
    suivant
    TB_STYLE_PLAGE(f, 4, 2, 16, 6, euro)
    TB_STYLE_PLAGE(f, 6, 1, 6, 6, {G = vrai, FOND = "#E2EFDA"})
    TB_STYLE_PLAGE(f, 14, 1, 14, 6, {G = vrai, FOND = "#FCE4D6"})
    TB_STYLE_PLAGE(f, 16, 1, 16, 6, {G = vrai, BORD = {H = vrai, B = vrai, EPAIS = vrai}})
    f.larg[1] = 150
    inserer(f.graphs, {nom = "Graphique 1", type = "Colonnes", titre = "Dépenses par poste", r1 = 8, c1 = 1, r2 = 13, c2 = 4, lignes = faux, legende = vrai, quadrillage = vrai, valeurs = faux, tx = "", ty = "€", noms = {"Janvier", "Février", "Mars"}})
    f.larg[2] = 95
    f.larg[3] = 95
    f.larg[4] = 95
    f.larg[5] = 100
    f.larg[6] = 100
  cas nom = "Facture"
    f.nom = "Facture"
    TB_LIGNE(f, 1, {"FACTURE"})
    TB_STYLE_PLAGE(f, 1, 1, 1, 1, titre)
    TB_LIGNE(f, 2, {"Atelier Exemple · 4 avenue du Port · 13002 Marseille"})
    TB_LIGNE(f, 4, {"N° de facture", "2026-042"})
    TB_LIGNE(f, 5, {"Date", DATE_FR(AUJOURDHUI())})
    TB_LIGNE(f, 6, {"Client", "Société Fictive"})
    TB_LIGNE(f, 8, {"Désignation", "Quantité", "Prix unitaire HT", "Montant HT"})
    TB_STYLE_PLAGE(f, 8, 1, 8, 4, ent)
    TB_LIGNE(f, 9, {"Conception graphique", "3", "450"})
    TB_LIGNE(f, 10, {"Impression (lot de 500)", "2", "180"})
    TB_LIGNE(f, 11, {"Livraison", "1", "35"})
    pour r = 9 a 14
      TB_ECRIRE(f, r, 4, "=SI(B" + r + "=\"\";\"\";B" + r + "*C" + r + ")")
    suivant
    TB_STYLE_PLAGE(f, 9, 3, 14, 4, euro)
    TB_LIGNE(f, 16, {"", "", "Total HT"})
    TB_ECRIRE(f, 16, 4, "=SOMME(D9:D14)")
    TB_LIGNE(f, 17, {"", "", "TVA (20 %)"})
    TB_ECRIRE(f, 17, 4, "=ARRONDI(D16*20%;2)")
    TB_LIGNE(f, 18, {"", "", "Total TTC"})
    TB_ECRIRE(f, 18, 4, "=D16+D17")
    TB_STYLE_PLAGE(f, 16, 4, 18, 4, euro)
    TB_STYLE_PLAGE(f, 18, 3, 18, 4, {G = vrai, BORD = {H = vrai, B = vrai, EPAIS = vrai}})
    TB_LIGNE(f, 20, {"Paiement à 30 jours. Données d'exemple fictives."})
    f.larg[1] = 200
    f.larg[2] = 90
    f.larg[3] = 130
    f.larg[4] = 110
  cas nom = "Tableau d'amortissement"
    f.nom = "Emprunt"
    TB_LIGNE(f, 1, {"Tableau d'amortissement"})
    TB_STYLE_PLAGE(f, 1, 1, 1, 1, titre)
    TB_LIGNE(f, 3, {"Capital emprunté", "150000"})
    TB_LIGNE(f, 4, {"Taux annuel", "3,2%"})
    TB_LIGNE(f, 5, {"Durée (années)", "20"})
    TB_LIGNE(f, 6, {"Mensualité"})
    TB_ECRIRE(f, 6, 2, "=-VPM(B4/12;B5*12;B3)")
    TB_LIGNE(f, 7, {"Coût total du crédit"})
    TB_ECRIRE(f, 7, 2, "=B6*B5*12-B3")
    TB_STYLE_PLAGE(f, 3, 2, 3, 2, euro)
    TB_STYLE_PLAGE(f, 6, 2, 7, 2, {NUM = "monetaire", DEC = 2, G = vrai})
    TB_STYLE_PLAGE(f, 4, 2, 4, 2, {NUM = "pourcent", DEC = 2})
    TB_LIGNE(f, 9, {"Mois", "Capital restant dû", "Intérêts", "Capital remboursé", "Mensualité"})
    TB_STYLE_PLAGE(f, 9, 1, 9, 5, ent)
    pour m = 1 a 24
      locale r = 9 + m
      TB_ECRIRE(f, r, 1, "" + m)
      si m = 1
        TB_ECRIRE(f, r, 2, "=$B$3")
      sinon
        TB_ECRIRE(f, r, 2, "=B" + (r - 1) + "-D" + (r - 1))
      finsi
      TB_ECRIRE(f, r, 3, "=ARRONDI(B" + r + "*$B$4/12;2)")
      TB_ECRIRE(f, r, 5, "=$B$6")
      TB_ECRIRE(f, r, 4, "=E" + r + "-C" + r)
    suivant
    TB_STYLE_PLAGE(f, 10, 2, 33, 5, euro)
    TB_LIGNE(f, 35, {"(24 premiers mois ; recopiez les lignes vers le bas — Cmd+D — pour la suite)"})
    f.larg[1] = 160
    pour c = 2 a 5
      f.larg[c] = 125
    suivant
    f.figer = {r = 10, c = 1}
  cas nom = "Suivi des dépenses"
    f.nom = "Dépenses"
    TB_LIGNE(f, 1, {"Suivi des dépenses"})
    TB_STYLE_PLAGE(f, 1, 1, 1, 1, titre)
    TB_LIGNE(f, 3, {"Date", "Libellé", "Catégorie", "Montant"})
    TB_STYLE_PLAGE(f, 3, 1, 3, 4, ent)
    locale lignes = {{"02/11", "Supermarché", "Alimentation", "64,20"}, {"03/11", "Plein d'essence", "Transports", "58"}, {"06/11", "Cinéma", "Loisirs", "21"}, ;
                     {"09/11", "Boulangerie", "Alimentation", "12,40"}, {"12/11", "Électricité", "Énergie", "74,90"}, {"15/11", "Marché", "Alimentation", "31,70"}, ;
                     {"18/11", "Train", "Transports", "46"}, {"22/11", "Livres", "Loisirs", "35,50"}, {"27/11", "Supermarché", "Alimentation", "88,10"}}
    pour i = 1 a #lignes
      TB_LIGNE(f, 3 + i, lignes[i])
    suivant
    TB_STYLE_PLAGE(f, 4, 4, 30, 4, euro)
    TB_LIGNE(f, 3, {"Date", "Libellé", "Catégorie", "Montant", "", "Catégorie", "Total"})
    TB_STYLE_PLAGE(f, 3, 6, 3, 7, ent)
    locale cats = {"Alimentation", "Transports", "Énergie", "Loisirs"}
    pour i = 1 a #cats
      TB_ECRIRE(f, 3 + i, 6, cats[i])
      TB_ECRIRE(f, 3 + i, 7, "=SOMME.SI($C$4:$C$30;F" + (3 + i) + ";$D$4:$D$30)")
    suivant
    TB_ECRIRE(f, 8, 6, "Total")
    TB_ECRIRE(f, 8, 7, "=SOMME(G4:G7)")
    TB_STYLE_PLAGE(f, 4, 7, 8, 7, euro)
    TB_STYLE_PLAGE(f, 8, 6, 8, 7, {G = vrai})
    f.larg[2] = 140
    f.larg[3] = 110
    f.larg[6] = 110
    inserer(f.graphs, {nom = "Graphique 1", type = "Secteurs", titre = "Répartition des dépenses", r1 = 3, c1 = 6, r2 = 7, c2 = 7, lignes = faux, legende = vrai, quadrillage = faux, valeurs = faux, tx = "", ty = ""})
  cas nom = "Relevé de notes"
    f.nom = "Notes"
    TB_LIGNE(f, 1, {"Relevé de notes — classe fictive"})
    TB_STYLE_PLAGE(f, 1, 1, 1, 1, titre)
    TB_LIGNE(f, 3, {"Élève", "Français", "Maths", "Histoire", "Anglais", "Moyenne", "Mention"})
    TB_LIGNE(f, 4, {"Coefficient", "3", "3", "2", "2"})
    TB_STYLE_PLAGE(f, 3, 1, 3, 7, ent)
    TB_STYLE_PLAGE(f, 4, 1, 4, 5, {I = vrai, COUL = "#595959"})
    locale eleves = {{"Alix", "14", "16,5", "12", "15"}, {"Bastien", "11", "9,5", "13", "12"}, {"Chloé", "17", "18", "15,5", "16"}, {"Dylan", "8,5", "12", "10", "9"}, {"Emma", "13", "14", "16", "18"}}
    pour i = 1 a #eleves
      locale r = 4 + i
      TB_LIGNE(f, r, eleves[i])
      TB_ECRIRE(f, r, 6, "=ARRONDI(SOMMEPROD(B" + r + ":E" + r + ";$B$4:$E$4)/SOMME($B$4:$E$4);2)")
      TB_ECRIRE(f, r, 7, "=SI(F" + r + ">=16;\"Très bien\";SI(F" + r + ">=14;\"Bien\";SI(F" + r + ">=12;\"Assez bien\";SI(F" + r + ">=10;\"Passable\";\"—\"))))")
    suivant
    TB_LIGNE(f, 11, {"Moyenne de la classe"})
    pour c = 2 a 6
      TB_ECRIRE(f, 11, c, "=ARRONDI(MOYENNE(" + COL_NOM(c) + "5:" + COL_NOM(c) + "9);2)")
    suivant
    TB_STYLE_PLAGE(f, 11, 1, 11, 6, {G = vrai, BORD = {H = vrai}})
    TB_STYLE_PLAGE(f, 5, 6, 11, 6, {NUM = "nombre", DEC = 2, G = vrai})
    f.larg[1] = 150
    f.larg[7] = 100
    inserer(f.graphs, {nom = "Graphique 1", type = "Barres", titre = "Moyennes", r1 = 5, c1 = 1, r2 = 9, c2 = 1, lignes = faux, legende = faux, quadrillage = vrai, valeurs = vrai, tx = "", ty = ""})
    f.graphs[1].c2 = 6
    f.graphs[1].c1 = 1
  autrement
    retourner cl
  fincas
retourner cl

&& ------------------------------------------------------------------ commandes

procedure TB_COMMANDES()
  locale T = "tableur"
  COMMANDE("tb.nouveau", "Fichier", "Nouveau classeur", T, "Cmd+N", @TB_CMD_NOUVEAU)
  COMMANDE("tb.ouvrir", "Fichier", "Ouvrir…", T, "Cmd+O", @CMD_OUVRIR)
  COMMANDE("tb.csv", "Fichier", "Importer un fichier CSV…", T, "", @TB_CMD_IMPORTER_CSV)
  COMMANDE("tb.enr", "Fichier", "Enregistrer", T, "Cmd+S", @TB_CMD_ENREGISTRER)
  COMMANDE("tb.enrsous", "Fichier", "Enregistrer sous… (ODS, modèle, CSV)", T, "", @TB_CMD_ENREGISTRER_SOUS)
  COMMANDE("tb.pdf", "Fichier", "Exporter la feuille en PDF…", T, "", @TB_CMD_EXPORTER_PDF)
  COMMANDE("tb.fermer", "Fichier", "Fermer le classeur", T, "", @TB_CMD_FERMER)
  COMMANDE("-", "Fichier", "-", T, "", nul)
  COMMANDE("tb.page", "Fichier", "Mise en page…", T, "", @TB_CMD_MISE_EN_PAGE)
  COMMANDE("tb.apercu", "Fichier", "Aperçu avant impression", T, "", @TB_CMD_APERCU)
  COMMANDE("tb.imprimer", "Fichier", "Imprimer…", T, "Cmd+P", @TB_CMD_IMPRIMER)
  COMMANDE("tb.annuler", "Édition", "Annuler", T, "Cmd+Z", @TB_CMD_ANNULER)
  COMMANDE("tb.retablir", "Édition", "Rétablir", T, "Cmd+Y", @TB_CMD_RETABLIR)
  COMMANDE("-", "Édition", "-", T, "", nul)
  COMMANDE("tb.couper", "Édition", "Couper", T, "Cmd+X", @TB_CMD_COUPER)
  COMMANDE("tb.copier", "Édition", "Copier", T, "Cmd+C", @TB_CMD_COPIER)
  COMMANDE("tb.coller", "Édition", "Coller", T, "Cmd+V", @TB_CMD_COLLER)
  COMMANDE("tb.collerv", "Édition", "Collage spécial (valeurs)", T, "", @TB_CMD_COLLER_VALEURS)
  COMMANDE("tb.effacer", "Édition", "Effacer le contenu", T, "Suppr", @TB_CMD_EFFACER)
  COMMANDE("tb.effacerf", "Édition", "Effacer la mise en forme", T, "", @TB_CMD_EFFACER_FORMAT)
  COMMANDE("-", "Édition", "-", T, "", nul)
  COMMANDE("tb.bas", "Édition", "Recopier vers le bas", T, "Cmd+D", @TB_CMD_RECOPIER_BAS)
  COMMANDE("tb.droite", "Édition", "Recopier vers la droite", T, "Cmd+R", @TB_CMD_RECOPIER_DROITE)
  COMMANDE("tb.serie", "Édition", "Remplissage en série…", T, "", @TB_CMD_SERIE)
  COMMANDE("tb.tout", "Édition", "Sélectionner tout", T, "Cmd+A", @TB_CMD_TOUT)
  COMMANDE("tb.chercher", "Édition", "Rechercher…", T, "Cmd+F", @TB_CMD_RECHERCHER)
  COMMANDE("tb.remplacer", "Édition", "Remplacer…", T, "Cmd+H", @TB_CMD_REMPLACER)
  COMMANDE("tb.atteindre", "Édition", "Atteindre…", T, "Cmd+G", @TB_CMD_ATTEINDRE)
  COMMANDE("tb.zplus", "Affichage", "Zoom avant", T, "Cmd+=", @TB_CMD_ZOOM_PLUS)
  COMMANDE("tb.zmoins", "Affichage", "Zoom arrière", T, "Cmd+-", @TB_CMD_ZOOM_MOINS)
  COMMANDE("tb.z100", "Affichage", "Zoom 100 %", T, "", @TB_CMD_ZOOM_100)
  COMMANDE("tb.quad", "Affichage", "Quadrillage", T, "", @TB_CMD_QUADRILLAGE)
  COMMANDE("tb.formules", "Affichage", "Afficher les formules", T, "", @TB_CMD_FORMULES)
  COMMANDE("tb.figer", "Affichage", "Figer / libérer les volets", T, "", @TB_CMD_FIGER)
  COMMANDE("tb.insl", "Insertion", "Insérer une ligne", T, "", @TB_CMD_INSERER_LIGNE)
  COMMANDE("tb.insc", "Insertion", "Insérer une colonne", T, "", @TB_CMD_INSERER_COLONNE)
  COMMANDE("tb.supl", "Insertion", "Supprimer la ligne", T, "", @TB_CMD_SUPPRIMER_LIGNE)
  COMMANDE("tb.supc", "Insertion", "Supprimer la colonne", T, "", @TB_CMD_SUPPRIMER_COLONNE)
  COMMANDE("-", "Insertion", "-", T, "", nul)
  COMMANDE("tb.fonction", "Insertion", "Fonction…", T, "", @TB_CMD_FONCTION)
  COMMANDE("tb.nom", "Insertion", "Nommer la plage…", T, "", @TB_CMD_NOMMER)
  COMMANDE("tb.feuille", "Insertion", "Nouvelle feuille", T, "", @TB_CMD_FEUILLE_AJOUTER)
  COMMANDE("tb.fmt", "Format", "Format des cellules…", T, "", @TB_CMD_FORMAT_CELLULES)
  COMMANDE("tb.auto", "Format", "Mise en forme automatique…", T, "", @TB_CMD_AUTOFORMAT)
  COMMANDE("tb.gras", "Format", "Gras", T, "Cmd+B", @TB_CMD_GRAS)
  COMMANDE("tb.ital", "Format", "Italique", T, "Cmd+I", @TB_CMD_ITALIQUE)
  COMMANDE("tb.soul", "Format", "Souligné", T, "Cmd+U", @TB_CMD_SOULIGNE)
  COMMANDE("tb.bord", "Format", "Bordure autour de la sélection", T, "", @TB_CMD_BORDURES)
  COMMANDE("tb.trame", "Format", "Couleur de fond…", T, "", @TB_CMD_TRAME)
  COMMANDE("-", "Format", "-", T, "", nul)
  COMMANDE("tb.larg", "Format", "Largeur de colonne…", T, "", @TB_CMD_LARGEUR)
  COMMANDE("tb.haut", "Format", "Hauteur de ligne…", T, "", @TB_CMD_HAUTEUR)
  COMMANDE("tb.ajust", "Format", "Ajuster la largeur au contenu", T, "", @TB_CMD_AJUSTER)
  COMMANDE("tb.trier", "Outils", "Trier…", T, "", @TB_CMD_TRIER)
  COMMANDE("tb.somme", "Outils", "Somme automatique", T, "Cmd+Maj+T", @TB_CMD_SOMME_AUTO)
  COMMANDE("tb.recalc", "Outils", "Recalculer", T, "F9", @TB_CMD_RECALCULER)
  COMMANDE("tb.graph", "Graphique", "Nouveau graphique…", T, "", @TB_CMD_GRAPHIQUE)
  COMMANDE("tb.graphs", "Graphique", "Graphiques de la feuille…", T, "", @TB_CMD_GRAPHIQUES)
  COMMANDE("tb.ctx1", "-", "Format des cellules…", T, "", @TB_CMD_FORMAT_CELLULES)
  COMMANDE("tb.ctx2", "-", "Nouveau graphique…", T, "", @TB_CMD_GRAPHIQUE)
retourner

procedure TB_CMD_RECALCULER(ev)
  TB_RECALCULER(TBS.cl)
  TB_AFFICHER()
  STATUT("Classeur recalculé.")
retourner
