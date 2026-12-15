&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : mise en page (lignes, pages, colonnes, tableaux, images,
&& en-têtes et pieds de page, notes de bas de page) et rendu SVG (écran, aperçu, PDF)
&&   Unité : le point typographique (1/72 de pouce). Les mesures de texte viennent du même
&&   moteur que l'affichage et le PDF (publication.mesurer) : l'écran montre la page imprimée.

fonction TX_MESURE(texte, police, taille, gras)
  si texte = ""
    retourner 0
  finsi
retourner pub.mesurer(texte, police, taille, gras = vrai)

fonction TX_TAILLE_EFF(p, r)
  locale t = TX_CAR(p, r, "taille")
  locale ps = TX_CAR(p, r, "pos")
  si ps = "sup" ou ps = "sub"
    t = t * 0.65
  finsi
retourner t

fonction TX_TEXTE_RUN(r, t)
  && texte affiché (petites majuscules : majuscules)
  si r <> nul et r.maj
    retourner majuscule(t)
  finsi
retourner t

&& ------------------------------------------------------------------ morceaux d'un paragraphe

fonction TX_MORCEAUX(doc, p)
  && découpe le paragraphe en morceaux mesurés : mot, esp (espace), tab, nl (saut de ligne), champ, note
  locale l = {}
  locale o = 0
  pour chaque r dans p.runs
    locale police = TX_CAR(p, r, "police")
    locale taille = TX_TAILLE_EFF(p, r)
    locale gras = TX_CAR(p, r, "g")
    si r.champ <> nul ou r.note <> nul
      locale aff = TX_TEXTE_CHAMP(doc, r, nul)
      inserer(l, {o = o, n = #r.t, texte = aff, genre = sisinon(r.note <> nul, "note", "champ"), w = TX_MESURE(aff, police, sisinon(r.note <> nul, taille * 0.65, taille), gras), r = r, taille = taille})
      o += #r.t
    sinon
      locale cs = caracteres(r.t)
      locale mot = {}
      locale debut = o
      pour chaque c dans cs
        si c = " " ou c = car(9) ou c = car(10)
          si #mot > 0
            locale tm = joindre(mot, "")
            inserer(l, {o = debut, n = #mot, texte = tm, genre = "mot", w = TX_MESURE(TX_TEXTE_RUN(r, tm), police, taille, gras), r = r, taille = taille})
            mot = {}
          finsi
          si c = " "
            inserer(l, {o = o, n = 1, texte = " ", genre = "esp", w = TX_MESURE(" ", police, taille, gras), r = r, taille = taille})
          sinonsi c = car(9)
            inserer(l, {o = o, n = 1, texte = "", genre = "tab", w = 0, r = r, taille = taille})
          sinon
            inserer(l, {o = o, n = 1, texte = "", genre = "nl", w = 0, r = r, taille = taille})
          finsi
          o += 1
          debut = o
        sinon
          inserer(mot, c)
          o += 1
        finsi
      suivant
      si #mot > 0
        locale tm = joindre(mot, "")
        inserer(l, {o = debut, n = #mot, texte = tm, genre = "mot", w = TX_MESURE(TX_TEXTE_RUN(r, tm), police, taille, gras), r = r, taille = taille})
      finsi
    finsi
  suivant
retourner l

fonction TX_TEXTE_CHAMP(doc, r, page)
  && texte d'un champ (numéro de page, date…) ou d'un appel de note
  si r.note <> nul
    retourner "" + r.note
  finsi
  locale c = r.champ
  faire cas
  cas c = "page"
    retourner sisinon(page = nul, "1", "" + page.num)
  cas c = "pages"
    retourner sisinon(page = nul, "99", "" + (doc.nbpages ou 1))
  cas c = "date"
    retourner DATE_FR(AUJOURDHUI())
  cas c = "datelongue"
    retourner DATE_LONGUE(AUJOURDHUI())
  cas c = "heure"
    retourner gauche(heure(), 5)
  cas c = "fichier"
    retourner doc.titre ou ""
  cas c = "auteur"
    retourner doc.props.auteur ou ""
  cas c = "titre"
    retourner sisinon(doc.props.titre <> "", doc.props.titre, doc.titre)
  cas commencepar(c, "fusion:")
    locale nom = souschaine(c, 8)
    si TXS.fusion <> nul
      locale v = TXS.fusion[nom]
      si v <> nul
        retourner chaine(v)
      finsi
    finsi
    retourner "«" + nom + "»"
  fincas
retourner "?"

&& ------------------------------------------------------------------ lignes d'un paragraphe

fonction TX_INDENT_LISTE(p)
  si p.liste = nul
    retourner 0
  finsi
retourner 18 * (p.liste.niveau ou 1)

fonction TX_LIGNES(doc, p, largeur)
  && lignes du paragraphe pour une largeur de colonne (mise en cache)
  si p.cache <> nul et p.cache_v = p.v et p.cache_l = largeur et p.cache_s = TXS.version_styles
    retourner p.cache
  finsi
  locale morceaux = TX_MORCEAUX(doc, p)
  locale rg = TX_PAR(p, "rg"), rd = TX_PAR(p, "rd"), r1 = TX_PAR(p, "r1")
  locale il = TX_PAR(p, "il")
  locale ind = TX_INDENT_LISTE(p)
  locale lignes = {}
  locale cur = nul
  locale premiere = vrai
  locale tdef = TX_TAILLE_EFF(p, P_PROPS_A(p, 0))
  && fonctions internes simulées : nouvelle ligne
  cur = {m = {}, w = 0, x0 = rg + ind + r1, dispo = largeur - rg - rd - ind - r1, force = faux}
  locale i = 1
  tantque i <= #morceaux
    locale m = morceaux[i]
    si m.genre = "nl"
      inserer(cur.m, m)
      cur.force = vrai
      inserer(lignes, cur)
      cur = {m = {}, w = 0, x0 = rg + ind, dispo = largeur - rg - rd - ind, force = faux}
      i += 1
      boucler
    finsi
    si m.genre = "esp"
      inserer(cur.m, m)
      cur.w += m.w
      i += 1
      boucler
    finsi
    si m.genre = "tab"
      && taquet suivant tous les 1,25 cm depuis le retrait gauche
      locale pas_ = 35.43
      locale x = cur.w + (cur.x0 - rg - ind)
      locale prochain = (plancher(x / pas_) + 1) * pas_
      m = COPIE_MORCEAU(m)
      m.w = prochain - x
      si cur.w + m.w > cur.dispo et #cur.m > 0
        inserer(lignes, cur)
        cur = {m = {}, w = 0, x0 = rg + ind, dispo = largeur - rg - rd - ind, force = faux}
        m.w = pas_
      finsi
      inserer(cur.m, m)
      cur.w += m.w
      i += 1
      boucler
    finsi
    && unité insécable : morceaux consécutifs sans espace
    locale j = i
    locale uw = 0
    tantque j <= #morceaux et (morceaux[j].genre = "mot" ou morceaux[j].genre = "champ" ou morceaux[j].genre = "note")
      uw += morceaux[j].w
      j += 1
    fintantque
    locale wsans = TX_LARGEUR_SANS_ESPACES(cur)
    si wsans + (cur.w - wsans) + uw > cur.dispo et TX_A_CONTENU(cur)
      inserer(lignes, cur)
      cur = {m = {}, w = 0, x0 = rg + ind, dispo = largeur - rg - rd - ind, force = faux}
    finsi
    si uw > cur.dispo et j = i + 1 et m.genre = "mot"
      && mot plus long que la ligne : coupé par caractères
      locale reste = m
      tantque reste <> nul
        locale k = TX_COUPE_MOT(reste, cur.dispo - cur.w)
        si k >= #caracteres(reste.texte)
          inserer(cur.m, reste)
          cur.w += reste.w
          reste = nul
        sinon
          si k = 0 et #cur.m = 0
            k = 1
          finsi
          si k > 0
            locale a = TX_SOUS_MORCEAU(reste, 0, k)
            inserer(cur.m, a)
            cur.w += a.w
            reste = TX_SOUS_MORCEAU(reste, k, nul)
          finsi
          inserer(lignes, cur)
          cur = {m = {}, w = 0, x0 = rg + ind, dispo = largeur - rg - rd - ind, force = faux}
        finsi
      fintantque
      i = j
      boucler
    finsi
    pour k = i a j - 1
      inserer(cur.m, morceaux[k])
      cur.w += morceaux[k].w
    suivant
    i = j
  fintantque
  inserer(lignes, cur)
  && métriques et alignement
  locale al = TX_PAR(p, "al")
  pour n = 1 a #lignes
    locale li = lignes[n]
    locale asc = 0, desc = 0
    pour chaque m dans li.m
      asc = max(asc, m.taille * 0.95)
      desc = max(desc, m.taille * 0.3)
    suivant
    si asc = 0
      asc = tdef * 0.95
      desc = tdef * 0.3
    finsi
    li.h = (asc + desc) * il
    li.base = asc + (li.h - asc - desc) / 2
    && début et fin (positions dans le paragraphe)
    si #li.m > 0
      li.o0 = li.m[1].o
      locale dm = li.m[#li.m]
      li.o1 = dm.o + dm.n
    sinon
      li.o0 = sisinon(n > 1, lignes[n - 1].o1, 0)
      li.o1 = li.o0
    finsi
    locale wl = TX_LARGEUR_SANS_ESPACES(li)
    locale decal = 0
    locale extra = 0
    locale derniere = n = #lignes ou li.force
    si al = "c"
      decal = (li.dispo - wl) / 2
    sinonsi al = "d"
      decal = li.dispo - wl
    sinonsi al = "j" et non derniere
      locale nesp = 0
      locale dernier_utile = TX_DERNIER_UTILE(li)
      pour k = 1 a dernier_utile
        si li.m[k].genre = "esp"
          nesp += 1
        finsi
      suivant
      si nesp > 0
        extra = (li.dispo - wl) / nesp
      finsi
    finsi
    locale x = li.x0 + max(0, decal)
    locale du = TX_DERNIER_UTILE(li)
    li.px = {}
    pour k = 1 a #li.m
      locale m = li.m[k]
      inserer(li.px, x)
      x += m.w
      si m.genre = "esp" et k <= du
        x += extra
      finsi
    suivant
    li.extra = extra
  suivant
  && retrait de première ligne : les lignes suivantes partent de rg
  p.cache = lignes
  p.cache_v = p.v
  p.cache_l = largeur
  p.cache_s = TXS.version_styles
retourner lignes

fonction COPIE_MORCEAU(m)
retourner {o = m.o, n = m.n, texte = m.texte, genre = m.genre, w = m.w, r = m.r, taille = m.taille}

fonction TX_A_CONTENU(li)
  pour chaque m dans li.m
    si m.genre <> "esp"
      retourner vrai
    finsi
  suivant
retourner faux

fonction TX_DERNIER_UTILE(li)
  locale k = #li.m
  tantque k >= 1 et (li.m[k].genre = "esp" ou li.m[k].genre = "nl")
    k -= 1
  fintantque
retourner k

fonction TX_LARGEUR_SANS_ESPACES(li)
  locale w = 0
  locale k = TX_DERNIER_UTILE(li)
  pour i = 1 a k
    w += li.m[i].w
  suivant
retourner w

fonction TX_COUPE_MOT(m, dispo)
  && nombre de caractères du mot qui tiennent dans la largeur
  locale cs = caracteres(m.texte)
  locale police = TX_CAR(TXS.p_courant ou TX_PARA(), m.r, "police")
  locale gras = m.r.g = vrai
  locale k = 0
  pour i = 1 a #cs
    si TX_MESURE(gauche(m.texte, i), m.r.police ou police, m.taille, gras) > dispo
      retourner k
    finsi
    k = i
  suivant
retourner k

fonction TX_SOUS_MORCEAU(m, a, b)
  locale cs = caracteres(m.texte)
  si b = nul
    b = #cs
  finsi
  locale t = {}
  pour i = a + 1 a b
    inserer(t, cs[i])
  suivant
  locale tx = joindre(t, "")
  locale police = m.r.police ou POLICE_STANDARD()
retourner {o = m.o + a, n = b - a, texte = tx, genre = "mot", w = TX_MESURE(tx, police, m.taille, m.r.g = vrai), r = m.r, taille = m.taille}

&& ------------------------------------------------------------------ pages

fonction TX_GEOMETRIE(doc)
  locale pg = doc.page
  locale W = pg.largeur, H = pg.hauteur
  si pg.paysage
    W = pg.hauteur
    H = pg.largeur
  finsi
  locale zone = W - pg.marges.gauche - pg.marges.droite
  locale nc = max(1, pg.colonnes ou 1)
  locale lc = (zone - (nc - 1) * (pg.ecart ou 18)) / nc
retourner {W = W, H = H, zone = zone, nc = nc, lc = lc, haut = pg.marges.haut, bas = H - pg.marges.bas, gauche = pg.marges.gauche}

procedure TX_PAGINER(doc)
  && répartit les blocs dans les pages : doc.pages = {{num, items}}
  locale g = TX_GEOMETRIE(doc)
  locale pages = {}
  locale page = {num = (doc.page.numero_debut ou 1), items = {}, notes = {}}
  inserer(pages, page)
  locale col = 1
  locale y = g.haut
  locale bas = g.bas
  locale compteurs = {0, 0, 0, 0, 0, 0}
  locale liste_prec = faux
  locale reserve_notes = 0
  pour b = 1 a #doc.blocs
    locale bl = doc.blocs[b]
    locale xcol = g.gauche + (col - 1) * (g.lc + (doc.page.ecart ou 18))
    si bl.genre = "saut" ou (bl.genre = "p" et bl.saut et b > 1)
      && saut de page
      si bl.genre = "saut"
        inserer(page.items, {genre = "saut", b = b, x = xcol, y = y, w = g.lc, h = 0})
      finsi
      page = {num = page.num + 1, items = {}, notes = {}}
      inserer(pages, page)
      col = 1
      y = g.haut
      reserve_notes = 0
      xcol = g.gauche
      si bl.genre = "saut"
        boucler
      finsi
    finsi
    si bl.genre = "filet"
      inserer(page.items, {genre = "filet", b = b, x = xcol, y = y + 6, w = g.lc, h = 12})
      y += 12
      boucler
    finsi
    si bl.genre = "image"
      locale iw = min(bl.largeur ou 200, g.lc)
      locale ih = (bl.hauteur ou 150) * iw / (bl.largeur ou 200)
      si y + ih > bas - reserve_notes et y > g.haut
        TX_SUIVANTE(pages, g, doc)
        page = pages[#pages]
        col = page.col
        y = g.haut
        reserve_notes = 0
        xcol = g.gauche + (col - 1) * (g.lc + (doc.page.ecart ou 18))
      finsi
      locale ix = xcol
      si bl.al = "c"
        ix = xcol + (g.lc - iw) / 2
      sinonsi bl.al = "d"
        ix = xcol + g.lc - iw
      finsi
      inserer(page.items, {genre = "image", b = b, x = ix, y = y + 4, w = iw, h = ih})
      y += ih + 10
      boucler
    finsi
    si bl.genre = "tableau"
      locale rangs = TX_MISE_TABLEAU(doc, bl, g.lc)
      y += 4
      pour ri = 1 a #rangs.lignes
        locale rh = rangs.lignes[ri].h
        si y + rh > bas - reserve_notes et y > g.haut + 4
          TX_SUIVANTE(pages, g, doc)
          page = pages[#pages]
          col = page.col
          y = g.haut
          reserve_notes = 0
          xcol = g.gauche + (col - 1) * (g.lc + (doc.page.ecart ou 18))
        finsi
        inserer(page.items, {genre = "rang", b = b, r = ri, x = xcol, y = y, w = rangs.largeur, h = rh, t = rangs})
        y += rh
      suivant
      y += 8
      boucler
    finsi
    && paragraphe
    TXS.p_courant = bl
    locale lignes = TX_LIGNES(doc, bl, g.lc)
    locale av = TX_PAR(bl, "av"), ap = TX_PAR(bl, "ap")
    si y > g.haut
      y += av
    finsi
    && numérotation des listes
    locale marque = nul
    si bl.liste <> nul
      locale niv = BORNER(bl.liste.niveau ou 1, 1, 6)
      si non liste_prec
        compteurs = {0, 0, 0, 0, 0, 0}
      finsi
      compteurs[niv] += 1
      pour k = niv + 1 a 6
        compteurs[k] = 0
      suivant
      si bl.liste.type = "num"
        marque = TX_MARQUE_NUM(compteurs[niv], niv, bl.liste.format)
      sinon
        marque = bl.liste.puce ou sisinon(niv % 3 = 1, "•", sisinon(niv % 3 = 2, "◦", "▪"))
      finsi
      liste_prec = vrai
    sinon
      liste_prec = faux
    finsi
    locale debut_para = y
    locale premier_item = nul
    pour li = 1 a #lignes
      locale ln = lignes[li]
      locale hnotes = 0
      pour chaque m dans ln.m
        si m.genre = "note"
          hnotes += TX_HAUTEUR_NOTE(doc, m.r.note, g.lc)
        finsi
      suivant
      si y + ln.h > bas - reserve_notes - hnotes et y > g.haut
        && colonne ou page suivante
        si col < g.nc
          col += 1
          y = g.haut
        sinon
          TX_SUIVANTE(pages, g, doc)
          page = pages[#pages]
          col = 1
          y = g.haut
          reserve_notes = 0
        finsi
        xcol = g.gauche + (col - 1) * (g.lc + (doc.page.ecart ou 18))
      finsi
      locale it = {genre = "ligne", b = b, li = li, x = xcol, y = y, l = ln, col = col}
      si li = 1 et marque <> nul
        it.marque = marque
      finsi
      inserer(page.items, it)
      pour chaque m dans ln.m
        si m.genre = "note"
          inserer(page.notes, m.r.note)
          reserve_notes += TX_HAUTEUR_NOTE(doc, m.r.note, g.lc)
        finsi
      suivant
      y += ln.h
    suivant
    && bordure et trame du paragraphe
    si bl.bord ou TX_PAR(bl, "trame") <> 0 et TX_PAR(bl, "trame") <> faux
      inserer(page.items, {genre = "cadre", b = b, x = xcol + TX_PAR(bl, "rg") - 3, y = debut_para - 2, w = g.lc - TX_PAR(bl, "rg") - TX_PAR(bl, "rd") + 6, h = y - debut_para + 4, bord = bl.bord, trame = TX_PAR(bl, "trame")}, 1)
    finsi
    y += ap
  suivant
  doc.pages = pages
  doc.nbpages = #pages
  doc.geo = g
retourner

procedure TX_SUIVANTE(pages, g, doc)
  inserer(pages, {num = pages[#pages].num + 1, items = {}, notes = {}, col = 1})
retourner

fonction TX_MARQUE_NUM(n, niv, fmt)
  si fmt = "a" ou (fmt = nul et niv = 2)
    retourner car(96 + ((n - 1) % 26) + 1) + ")"
  finsi
  si fmt = "i" ou (fmt = nul et niv = 3)
    retourner minuscule(TX_ROMAIN(n)) + "."
  finsi
  si fmt = "I"
    retourner TX_ROMAIN(n) + "."
  finsi
  si fmt = "A"
    retourner car(64 + ((n - 1) % 26) + 1) + "."
  finsi
retourner n + "."

fonction TX_ROMAIN(n)
  locale v = {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1}
  locale s = {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"}
  locale r = ""
  pour i = 1 a #v
    tantque n >= v[i]
      r = r + s[i]
      n -= v[i]
    fintantque
  suivant
retourner r

fonction TX_HAUTEUR_NOTE(doc, id, largeur)
  locale p = doc.notes[id]
  si p = nul
    retourner 0
  finsi
  locale h = 0
  pour chaque l dans TX_LIGNES(doc, p, largeur - 14)
    h += l.h
  suivant
retourner h + 4

&& ------------------------------------------------------------------ tableaux

fonction TX_MISE_TABLEAU(doc, t, largeur)
  && hauteurs des rangées ; cellules : textes (retour à la ligne)
  si t.cache <> nul et t.cache_v = t.v et t.cache_l = largeur
    retourner t.cache
  finsi
  locale nc = #t.cellules[1]
  locale fr = t.largeurs
  si fr = nul ou #fr <> nc
    fr = {}
    pour i = 1 a nc
      inserer(fr, 1 / nc)
    suivant
  finsi
  locale wcols = {}
  pour i = 1 a nc
    inserer(wcols, largeur * fr[i])
  suivant
  locale taille = t.taille ou 10
  locale police = t.police ou POLICE_STANDARD()
  locale lignes = {}
  pour r = 1 a #t.cellules
    locale hmax = taille * 1.3 + 8
    locale cels = {}
    pour c = 1 a nc
      locale gras = (r = 1 et t.entete) ou (t.gras <> nul et t.gras[r .. "," .. c])
      locale txt = t.cellules[r][c] ou ""
      locale ls = TX_COUPER_TEXTE(txt, police, taille, gras, wcols[c] - 8)
      inserer(cels, {lignes = ls, gras = gras})
      hmax = max(hmax, #ls * taille * 1.3 + 8)
    suivant
    inserer(lignes, {h = hmax, cels = cels})
  suivant
  locale res = {lignes = lignes, wcols = wcols, largeur = largeur, taille = taille, police = police}
  t.cache = res
  t.cache_v = t.v
  t.cache_l = largeur
retourner res

fonction TX_COUPER_TEXTE(txt, police, taille, gras, largeur)
  && retour à la ligne simple (cellules, étiquettes)
  locale r = {}
  pour chaque par dans decouper(chaine(txt), car(10))
    locale cur = ""
    pour chaque mot dans decouper(par, " ")
      locale essai = sisinon(cur = "", mot, cur + " " + mot)
      si cur <> "" et TX_MESURE(essai, police, taille, gras) > largeur
        inserer(r, cur)
        cur = mot
      sinon
        cur = essai
      finsi
    suivant
    inserer(r, cur)
  suivant
retourner r

&& ------------------------------------------------------------------ rendu SVG

fonction TX_SVG_RUN(doc, p, m, x, base, page)
  && <text> d'un morceau (et soulignement, barré, surlignage)
  locale r = m.r
  locale police = TX_CAR(p, r, "police")
  locale taille = m.taille
  locale coul = TX_CAR(p, r, "coul")
  locale t = m.texte
  si m.genre = "champ" ou m.genre = "note"
    t = TX_TEXTE_CHAMP(doc, r, page)
  finsi
  t = TX_TEXTE_RUN(r, t)
  locale s = ""
  locale y = base
  locale ps = TX_CAR(p, r, "pos")
  si ps = "sup" ou m.genre = "note"
    y = base - taille * 0.55
  sinonsi ps = "sub"
    y = base + taille * 0.25
  finsi
  locale fond = TX_CAR(p, r, "fond")
  si fond <> faux et fond <> nul et fond <> ""
    s = s + "<rect x='" + F2(x) + "' y='" + F2(base - taille * 1.0) + "' width='" + F2(m.w + 0.4) + "' height='" + F2(taille * 1.3) + "' fill='" + fond + "'/>"
  finsi
  si m.genre = "esp" ou m.genre = "tab" ou m.genre = "nl"
    && espaces : seuls soulignement et barré sont dessinés
    t = ""
  finsi
  si t <> ""
    si r.lien <> nul et r.lien <> faux
      coul = "#1F5FBF"
    finsi
    s = s + "<text x='" + F2(x) + "' y='" + F2(y) + "' font-family='" + police + "' font-size='" + F2(sisinon(m.genre = "note", taille * 0.65, taille)) + "'"
    si TX_CAR(p, r, "g")
      s = s + " font-weight='bold'"
    finsi
    si TX_CAR(p, r, "i")
      s = s + " font-style='italic'"
    finsi
    s = s + " fill='" + coul + "'>" + XESC(t) + "</text>"
  finsi
  si TX_CAR(p, r, "s") ou (r.lien <> nul et r.lien <> faux)
    s = s + "<line x1='" + F2(x) + "' y1='" + F2(base + taille * 0.12) + "' x2='" + F2(x + m.w) + "' y2='" + F2(base + taille * 0.12) + "' stroke='" + sisinon(r.lien <> nul et r.lien <> faux, "#1F5FBF", coul) + "' stroke-width='" + F2(max(0.5, taille / 18)) + "'/>"
  finsi
  si TX_CAR(p, r, "b")
    s = s + "<line x1='" + F2(x) + "' y1='" + F2(base - taille * 0.3) + "' x2='" + F2(x + m.w) + "' y2='" + F2(base - taille * 0.3) + "' stroke='" + coul + "' stroke-width='" + F2(max(0.5, taille / 18)) + "'/>"
  finsi
retourner s

fonction F2(v)
  && nombre court pour le SVG
retourner chaine(arrondi(v * 100) / 100)

fonction TX_SVG_PAGE(doc, k, ecran)
  && page complète : contenu, puis (à l'écran) sélection et curseur
  si non ecran
    retourner TX_SVG_PAGE_CORPS(doc, k, faux)
  finsi
retourner TX_SVG_PAGE_CORPS(doc, k, vrai) + TX_SVG_SURCOUCHE(doc, k)

fonction TX_SVG_SURCOUCHE(doc, k)
  && sélection (surlignage translucide), objets sélectionnés et curseur : seule partie redessinée
  && quand on se déplace ou qu'on tape, le contenu des pages venant du cache
  locale page = doc.pages[k]
  locale l = {}
  ORTHO_SVG(doc, page, l)          && fautes d'orthographe (texte_ortho.prg)
  si TXS.sel = nul
    retourner joindre(l, "")
  finsi
  si non SEL_VIDE(TXS.sel)
    locale bornes = SEL_BORNES(TXS.sel)
    pour chaque it dans page.items
      si it.genre = "ligne" et it.b >= bornes.d.b et it.b <= bornes.z.b
        locale p = doc.blocs[it.b]
        locale ln = it.l
        locale sa = nul, sb = nul
        si it.b > bornes.d.b et it.b < bornes.z.b
          sa = ln.o0
          sb = ln.o1
        sinonsi it.b = bornes.d.b et it.b = bornes.z.b
          sa = max(ln.o0, bornes.d.o)
          sb = min(ln.o1, bornes.z.o)
        sinonsi it.b = bornes.d.b
          sa = max(ln.o0, bornes.d.o)
          sb = ln.o1
        sinon
          sa = ln.o0
          sb = min(ln.o1, bornes.z.o)
        finsi
        si sa <> nul et (sb > sa ou (sb = sa et it.b < bornes.z.b et ln.o1 = sa))
          locale x1 = it.x + TX_X_DANS_LIGNE(doc, p, ln, sa)
          locale x2 = it.x + TX_X_DANS_LIGNE(doc, p, ln, sb)
          si sb = sa
            x2 = x1 + 4
          finsi
          inserer(l, "<rect x='" + F2(x1) + "' y='" + F2(it.y) + "' width='" + F2(max(1, x2 - x1)) + "' height='" + F2(ln.h) + "' fill='#3B82F6' fill-opacity='0.3'/>")
        finsi
      sinonsi it.genre <> "ligne" et it.genre <> "cadre"
        TX_SVG_SEL_OBJET(l, it, vrai)
      finsi
    suivant
  sinon
    pour chaque it dans page.items
      si it.genre <> "ligne" et it.genre <> "cadre"
        TX_SVG_SEL_OBJET(l, it, vrai)
      finsi
    suivant
    si TXS.curseur_visible <> faux
      locale cpos = TX_POSITION_ECRAN(doc, TXS.sel.c, k)
      si cpos <> nul
        inserer(l, "<rect x='" + F2(cpos.x - 0.4) + "' y='" + F2(cpos.y) + "' width='1.1' height='" + F2(cpos.h) + "' fill='#1F5FBF'/>")
      finsi
    finsi
  finsi
retourner joindre(l, "")

fonction TX_SVG_PAGE_CORPS(doc, k, ecran)
  && contenu d'une page (coordonnées en points) sans sélection ni curseur ; ecran : repères et marques
  locale page = doc.pages[k]
  locale l = {TX_SVG_FOND_PAGE(doc, ecran)}
  pour chaque it dans page.items
    inserer(l, TX_SVG_ITEM(doc, page, it, ecran))
  suivant
  inserer(l, TX_SVG_ANNEXES(doc, k))
retourner joindre(l, "")

fonction TX_SVG_FOND_PAGE(doc, ecran)
  locale g = doc.geo
  locale s = "<rect x='0' y='0' width='" + F2(g.W) + "' height='" + F2(g.H) + "' fill='#FFFFFF'/>"
  si ecran et TXS.reperes
    && limites de la zone de texte
    s = s + "<rect x='" + F2(g.gauche) + "' y='" + F2(g.haut) + "' width='" + F2(g.zone) + "' height='" + F2(g.bas - g.haut) + "' fill='none' stroke='#D0D7E2' stroke-width='0.5' stroke-dasharray='3 3'/>"
  finsi
retourner s

fonction TX_SVG_LIGNE(doc, p, ln, x0, base, page)
  && une ligne : un <text> par morceau, placé à la position calculée par la mise en page
  && (regrouper les mots décalerait le texte : le moteur de rendu n'espace pas exactement comme la mesure)
  locale l = {}
  pour n = 1 a #ln.m
    inserer(l, TX_SVG_RUN(doc, p, ln.m[n], x0 + ln.px[n], base, page))
  suivant
retourner joindre(l, "")

fonction TX_SVG_ITEM(doc, page, it, ecran)
  && un élément de page : ligne de texte, cadre, filet, saut, image ou rang de tableau
  locale g = doc.geo
  locale l = {}
  si it.genre = "ligne"
    locale p = doc.blocs[it.b]
    locale ln = it.l
    locale base = it.y + ln.base
    si it.marque <> nul
      locale r0 = P_PROPS_A(p, 0)
      inserer(l, "<text x='" + F2(it.x + TX_PAR(p, "rg") + TX_INDENT_LISTE(p) - 15) + "' y='" + F2(base) + "' font-family='" + TX_CAR(p, r0, "police") + "' font-size='" + F2(TX_CAR(p, r0, "taille")) + "' fill='" + TX_CAR(p, r0, "coul") + "'>" + XESC(it.marque) + "</text>")
    finsi
    inserer(l, TX_SVG_LIGNE(doc, p, ln, it.x, base, page))
    si ecran et TXS.marques
      && marque de fin de paragraphe (¶)
      si it.li = #TX_LIGNES(doc, p, g.lc)
        locale xf = it.x + TX_X_DANS_LIGNE(doc, p, ln, ln.o1)
        inserer(l, "<text x='" + F2(xf + 1) + "' y='" + F2(base) + "' font-family='Poppins' font-size='" + F2(TX_TAILLE_EFF(p, P_PROPS_A(p, ln.o1))) + "' fill='#9AA5B4'>¶</text>")
      finsi
    finsi
  sinonsi it.genre = "cadre"
    inserer(l, "<rect x='" + F2(it.x) + "' y='" + F2(it.y) + "' width='" + F2(it.w) + "' height='" + F2(it.h) + "' fill='" + sisinon(it.trame <> nul et it.trame <> faux et it.trame <> 0, it.trame, "none") + "'" + sisinon(it.bord, " stroke='#404040' stroke-width='0.75'", "") + "/>")
  sinonsi it.genre = "filet"
    inserer(l, "<line x1='" + F2(it.x) + "' y1='" + F2(it.y) + "' x2='" + F2(it.x + it.w) + "' y2='" + F2(it.y) + "' stroke='#7F7F7F' stroke-width='1'/>")
  sinonsi it.genre = "saut"
    si ecran
      inserer(l, "<line x1='" + F2(it.x) + "' y1='" + F2(it.y + 6) + "' x2='" + F2(it.x + it.w) + "' y2='" + F2(it.y + 6) + "' stroke='#9AA5B4' stroke-width='0.6' stroke-dasharray='4 3'/>")
      inserer(l, "<text x='" + F2(it.x + it.w / 2) + "' y='" + F2(it.y + 4) + "' font-family='Poppins' font-size='7' fill='#9AA5B4' text-anchor='middle'>Saut de page</text>")
    finsi
  sinonsi it.genre = "image"
    locale bl = doc.blocs[it.b]
    locale chemin = TX_IMAGE_FICHIER(doc, bl)
    si chemin <> nul
      inserer(l, "<image x='" + F2(it.x) + "' y='" + F2(it.y) + "' width='" + F2(it.w) + "' height='" + F2(it.h) + "' href='" + XESC(chemin) + "' preserveAspectRatio='none'/>")
    sinon
      inserer(l, "<rect x='" + F2(it.x) + "' y='" + F2(it.y) + "' width='" + F2(it.w) + "' height='" + F2(it.h) + "' fill='#EEF2F7' stroke='#9AA5B4'/>")
    finsi
  sinonsi it.genre = "rang"
    TX_SVG_RANG(doc, l, it)
  finsi
retourner joindre(l, "")

fonction TX_SVG_ANNEXES(doc, k)
  && notes de bas de page, en-tête et pied de page
  locale page = doc.pages[k]
  locale g = doc.geo
  locale l = {}
  si #page.notes > 0
    locale hn = 0
    pour chaque id dans page.notes
      hn += TX_HAUTEUR_NOTE(doc, id, g.lc)
    suivant
    locale yn = g.bas - hn
    inserer(l, "<line x1='" + F2(g.gauche) + "' y1='" + F2(yn - 3) + "' x2='" + F2(g.gauche + 120) + "' y2='" + F2(yn - 3) + "' stroke='#404040' stroke-width='0.5'/>")
    pour chaque id dans page.notes
      locale np = doc.notes[id]
      si np <> nul
        inserer(l, "<text x='" + F2(g.gauche) + "' y='" + F2(yn + 8) + "' font-family='Lora' font-size='6.5' fill='#000000'>" + id + "</text>")
        pour chaque ln dans TX_LIGNES(doc, np, g.lc - 14)
          inserer(l, TX_SVG_LIGNE(doc, np, ln, g.gauche + 10, yn + ln.base, page))
          yn += ln.h
        suivant
        yn += 4
      finsi
    suivant
  finsi
  locale premiere = k = 1 et doc.page.premiere_differente
  si doc.page.entete <> nul et non premiere
    TX_SVG_BANDEAU(doc, l, doc.page.entete, g.haut - (doc.page.dist_entete ou 28), page, faux)
  finsi
  si doc.page.pied <> nul et non premiere
    TX_SVG_BANDEAU(doc, l, doc.page.pied, g.H - doc.page.marges.bas + (doc.page.dist_pied ou 28) - 12, page, vrai)
  finsi
retourner joindre(l, "")

fonction TX_HAUTEUR_ITEM(it)
  si it.genre = "ligne"
    retourner it.l.h
  finsi
retourner max(14, it.h ou 0)

fonction TX_CORPS_VISIBLE(doc, k, ya, yb)
  && contenu de la page k limité à la bande verticale [ya, yb] (points) ; chaque élément vient
  && d'un cache indexé par son empreinte (version du bloc, position, numéro de page, réglages)
  si doc.cache_items = nul ou (doc.cache_n ou 0) > 6000
    doc.cache_items = {}
    doc.cache_n = 0
  finsi
  locale page = doc.pages[k]
  locale commun = ":" + page.num + ":" + #doc.pages + ":" + chaine(TXS.marques) + ":" + (TXS.version_styles ou 0) + ":" + chaine(TXS.fusion_i) + ":" + chaine(TXS.fusion = nul) + ":" + (doc.page_v ou 0)
  locale l = {TX_SVG_FOND_PAGE(doc, vrai)}
  pour chaque it dans page.items
    si it.y <= yb et it.y + TX_HAUTEUR_ITEM(it) >= ya
      locale bl = doc.blocs[it.b]
      si bl <> nul et (bl.v = nul ou bl.v = 0)
        bl.v = TX_VERSION()
      finsi
      locale cle = it.genre + it.b + ":" + sisinon(bl = nul, "", "" + bl.v) + ":" + F2(it.x) + ":" + F2(it.y) + ":" + (it.li ou "") + ":" + (it.marque ou "") + ":" + F2(it.w ou 0) + ":" + F2(it.h ou 0) + ":" + (it.r ou "") + commun
      locale svg = doc.cache_items[cle]
      si svg = nul
        svg = TX_SVG_ITEM(doc, page, it, vrai)
        doc.cache_items[cle] = svg
        doc.cache_n = (doc.cache_n ou 0) + 1
      finsi
      inserer(l, svg)
    finsi
  suivant
  && notes, en-tête et pied : une empreinte par page
  locale cle_a = "annexes" + k + commun
  pour chaque id dans page.notes
    locale np = doc.notes[id]
    cle_a = cle_a + ":n" + id + "v" + sisinon(np = nul, "", "" + (np.v ou 0))
  suivant
  locale an = doc.cache_items[cle_a]
  si an = nul
    an = TX_SVG_ANNEXES(doc, k)
    doc.cache_items[cle_a] = an
    doc.cache_n = (doc.cache_n ou 0) + 1
  finsi
  inserer(l, an)
retourner joindre(l, "")

procedure TX_SVG_SEL_OBJET(l, it, ecran)
  && objet (tableau, image, filet, saut) sous le curseur : cadre de sélection
  si non ecran ou TXS.sel = nul
    retourner
  finsi
  locale bd = SEL_BORNES(TXS.sel)
  si it.b >= bd.d.b et it.b <= bd.z.b
    inserer(l, "<rect x='" + F2(it.x - 2) + "' y='" + F2(it.y - 2) + "' width='" + F2(it.w + 4) + "' height='" + F2(it.h + 4) + "' fill='#1F5FBF' fill-opacity='0.08' stroke='#1F5FBF' stroke-width='1'/>")
  finsi
retourner

procedure TX_SVG_RANG(doc, l, it)
  locale t = it.t
  locale bl = doc.blocs[it.b]
  locale rang = t.lignes[it.r]
  locale x = it.x
  pour c = 1 a #rang.cels
    locale cel = rang.cels[c]
    locale w = t.wcols[c]
    locale fond = nul
    si it.r = 1 et bl.entete
      fond = bl.couleur_entete ou "#DCE6F1"
    sinonsi bl.alterne et it.r % 2 = 0
      fond = "#F5F7FA"
    finsi
    inserer(l, "<rect x='" + F2(x) + "' y='" + F2(it.y) + "' width='" + F2(w) + "' height='" + F2(rang.h) + "' fill='" + (fond ou "#FFFFFF") + "' stroke='" + sisinon(bl.bordure = faux, "#E3E7EE", "#7F7F7F") + "' stroke-width='0.6'/>")
    locale y = it.y + 4 + t.taille
    locale al = "start"
    locale xt = x + 4
    locale num = NOMBRE_FR(bl.cellules[it.r][c]) <> nul
    si num
      al = "end"
      xt = x + w - 4
    finsi
    pour chaque ligne dans cel.lignes
      inserer(l, "<text x='" + F2(xt) + "' y='" + F2(y) + "' font-family='" + t.police + "' font-size='" + F2(t.taille) + "'" + sisinon(cel.gras, " font-weight='bold'", "") + " text-anchor='" + al + "' fill='#000000'>" + XESC(ligne) + "</text>")
      y += t.taille * 1.3
    suivant
    x += w
  suivant
retourner

procedure TX_SVG_BANDEAU(doc, l, p, y, page, pied)
  && en-tête ou pied : un paragraphe (champs résolus : page, pages, date…)
  locale g = doc.geo
  p.v = (p.v ou 0)
  pour chaque ln dans TX_LIGNES(doc, p, g.zone)
    pour n = 1 a #ln.m
      inserer(l, TX_SVG_RUN(doc, p, ln.m[n], g.gauche + ln.px[n], y + ln.base, page))
    suivant
    y += ln.h
  suivant
retourner

fonction TX_IMAGE_FICHIER(doc, bl)
  && chemin d'un fichier temporaire pour l'image (le SVG et le PDF la lisent sur disque)
  si bl.fichier <> nul et fichier.existe(bl.fichier)
    retourner bl.fichier
  finsi
  si bl.donnees = nul
    retourner nul
  finsi
  locale d = fichier.joindre(fichier.dossiertemp(), "popcorn_images")
  si non fichier.existe(d)
    fichier.creerdossier(d)
  finsi
  TXS.num_image = (TXS.num_image ou 0) + 1
  locale ext = sisinon(contient(minuscule(bl.nom ou ""), ".jp"), ".jpg", ".png")
  locale c = fichier.joindre(d, "img" + TXS.num_image + "_" + entier(horodatage()) + ext)
  fichier.ecrireoctets(c, bl.donnees)
  bl.fichier = c
retourner c

&& ------------------------------------------------------------------ positions

fonction TX_X_DANS_LIGNE(doc, p, ln, o)
  && abscisse (relative à la colonne) de la position o dans une ligne
  si #ln.m = 0
    retourner sisinon(ln.x0 <> nul, ln.x0, 0) + TX_DECALAGE_VIDE(p, ln)
  finsi
  pour n = 1 a #ln.m
    locale m = ln.m[n]
    si o >= m.o et o < m.o + m.n
      si o = m.o
        retourner ln.px[n]
      finsi
      si m.genre = "mot"
        locale police = TX_CAR(p, m.r, "police")
        retourner ln.px[n] + TX_MESURE(TX_TEXTE_RUN(m.r, gauche(m.texte, o - m.o)), police, m.taille, TX_CAR(p, m.r, "g"))
      finsi
      retourner ln.px[n] + m.w
    finsi
  suivant
  locale dm = ln.m[#ln.m]
  si dm.genre = "nl"
    retourner ln.px[#ln.m]
  finsi
retourner ln.px[#ln.m] + dm.w + sisinon(dm.genre = "esp", ln.extra ou 0, 0)

fonction TX_DECALAGE_VIDE(p, ln)
  locale al = TX_PAR(p, "al")
  si al = "c"
    retourner ln.dispo / 2
  finsi
  si al = "d"
    retourner ln.dispo
  finsi
retourner 0

fonction TX_O_DANS_LIGNE(doc, p, ln, x)
  && position la plus proche de l'abscisse x (relative à la colonne)
  si #ln.m = 0
    retourner ln.o0
  finsi
  locale meilleur = ln.o0
  locale dist = 1e9
  pour n = 1 a #ln.m
    locale m = ln.m[n]
    si m.genre = "nl"
      boucler
    finsi
    locale x0 = ln.px[n]
    locale x1 = x0 + m.w
    si x >= x0 - 1 et x <= x1 + 1 et m.genre = "mot"
      locale police = TX_CAR(p, m.r, "police")
      locale gras = TX_CAR(p, m.r, "g")
      locale cs = caracteres(m.texte)
      locale prec = x0
      pour i = 1 a #cs
        locale xi = x0 + TX_MESURE(TX_TEXTE_RUN(m.r, gauche(m.texte, i)), police, m.taille, gras)
        si x < (prec + xi) / 2
          retourner m.o + i - 1
        finsi
        prec = xi
      suivant
      retourner m.o + #cs
    finsi
    si abs(x - x0) < dist
      dist = abs(x - x0)
      meilleur = m.o
    finsi
    si abs(x - x1) < dist
      dist = abs(x - x1)
      meilleur = m.o + m.n
    finsi
  suivant
  locale dm = ln.m[#ln.m]
  si meilleur > ln.o1
    meilleur = ln.o1
  finsi
  && fin d'une ligne coupée sur un espace : on reste sur cette ligne
  si meilleur = ln.o1 et dm.genre = "nl"
    meilleur = dm.o
  finsi
retourner meilleur

fonction TX_TROUVER_LIGNE(doc, pos)
  && {page, item} de la ligne qui contient la position (bloc, décalage)
  && Un paragraphe peut continuer sur la page suivante : la dernière ligne vue ne sert de
  && repli qu'une fois le paragraphe entièrement parcouru (sinon le curseur placé dans la
  && suite du paragraphe était dessiné au bas de la page précédente).
  locale trouve_ = nul
  locale fini = faux
  pour k = 1 a #doc.pages
    pour chaque it dans doc.pages[k].items
      && le cadre d'un paragraphe (bordure, trame : style Code…) porte aussi son numéro de bloc
      && et vient en tête de la page : ce n'est pas une ligne où placer le curseur
      si it.b = pos.b et it.genre <> "cadre"
        si it.genre = "ligne"
          locale ln = it.l
          si pos.o >= ln.o0 et (pos.o < ln.o1 ou (pos.o = ln.o1 et (it.li = #TX_LIGNES(doc, doc.blocs[it.b], doc.geo.lc) ou ln.force)))
            retourner {page = k, it = it}
          finsi
          trouve_ = {page = k, it = it}
        sinon
          retourner {page = k, it = it}
        finsi
      sinonsi trouve_ <> nul et it.genre = "ligne" et it.b > pos.b
        fini = vrai          && le paragraphe est fini : inutile de lire la suite
        sortir
      finsi
    suivant
    si fini
      sortir
    finsi
  suivant
  si trouve_ <> nul et pos.o >= trouve_.it.l.o1
    retourner trouve_
  finsi
retourner nul

fonction TX_POSITION_ECRAN(doc, pos, k)
  && {x, y, h} (points, dans la page k) du curseur ; nul s'il n'est pas sur cette page
  locale t = TX_TROUVER_LIGNE(doc, pos)
  si t = nul ou t.page <> k
    retourner nul
  finsi
  locale it = t.it
  si it.genre <> "ligne"
    retourner {x = it.x - 3, y = it.y, h = max(10, it.h)}
  finsi
  locale p = doc.blocs[it.b]
retourner {x = it.x + TX_X_DANS_LIGNE(doc, p, it.l, pos.o), y = it.y + 1, h = it.l.h - 2}

fonction TX_MAJ_PARAGRAPHE(doc, b)
  && met à jour les lignes du paragraphe b sans repaginer, si leur nombre et leurs hauteurs sont inchangés
  si doc.pages = nul ou doc.geo = nul
    retourner faux
  finsi
  locale bl = doc.blocs[b]
  si bl = nul ou bl.genre <> "p"
    retourner faux
  finsi
  locale items = {}
  pour chaque pg dans doc.pages
    pour chaque it dans pg.items
      si it.genre = "ligne" et it.b = b
        inserer(items, it)
      finsi
    suivant
  suivant
  si #items = 0
    retourner faux
  finsi
  locale lignes = TX_LIGNES(doc, bl, doc.geo.lc)
  si #lignes <> #items
    retourner faux
  finsi
  pour i = 1 a #items
    si items[i].li <> i ou abs(lignes[i].h - items[i].l.h) > 0.01 ou abs(lignes[i].base - items[i].l.base) > 0.01
      retourner faux
    finsi
  suivant
  pour i = 1 a #items
    items[i].l = lignes[i]
  suivant
retourner vrai
