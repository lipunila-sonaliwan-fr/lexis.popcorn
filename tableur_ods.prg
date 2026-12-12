&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Tableur : format OpenDocument classeur (.ods, ISO/IEC 26300) en lecture et en écriture.
&& Valeurs typées (nombre, monnaie, pourcentage, date, heure, logique, texte), formules OpenFormula,
&& styles de cellules et formats de nombres, largeurs de colonnes, hauteurs de lignes, plages nommées.
&& Les graphiques de Popcorn sont rangés dans une partie annexe du paquet (Popcorn/graphiques.json).

&& ------------------------------------------------------------------ écriture

fonction ODS_STYLE_NUMERO(ctx, fm)
  && style de données (number:*) d'un format ; renvoie son nom ou nul
  locale num = fm.num ou "general"
  si num = "general"
    retourner nul
  finsi
  locale dec = fm.dec ou sisinon(num = "monetaire" ou num = "nombre", 2, 0)
  locale cle = num + "|" + dec + "|" + chaine(fm.milliers) + "|" + (fm.style ou "") + "|" + chaine(fm.secondes) + "|" + chaine(fm.rouge)
  si ctx.nums[cle] <> nul
    retourner ctx.nums[cle]
  finsi
  ctx.nnum = (ctx.nnum ou 0) + 1
  locale nom = "N" + ctx.nnum
  ctx.nums[cle] = nom
  locale corps = '<number:number number:decimal-places="' + dec + '" number:min-decimal-places="' + dec + '" number:min-integer-digits="1"' + sisinon(fm.milliers <> faux et (num = "nombre" ou num = "monetaire"), ' number:grouping="true"', "") + "/>"
  locale x = ""
  faire cas
  cas num = "nombre"
    x = '<number:number-style style:name="' + nom + '">' + corps + "</number:number-style>"
  cas num = "monetaire"
    x = '<number:currency-style style:name="' + nom + '" number:language="fr" number:country="FR">' + corps + '<number:text> </number:text><number:currency-symbol number:language="fr" number:country="FR">' + XESC(fm.symbole ou "€") + "</number:currency-symbol></number:currency-style>"
  cas num = "pourcent"
    x = '<number:percentage-style style:name="' + nom + '">' + corps + "<number:text> %</number:text></number:percentage-style>"
  cas num = "scientifique"
    x = '<number:number-style style:name="' + nom + '"><number:scientific-number number:decimal-places="' + dec + '" number:min-integer-digits="1" number:min-exponent-digits="2"/></number:number-style>'
  cas num = "fraction"
    x = '<number:number-style style:name="' + nom + '"><number:fraction number:min-integer-digits="0" number:min-numerator-digits="1" number:min-denominator-digits="1"/></number:number-style>'
  cas num = "date"
    locale st = fm.style ou "court"
    faire cas
    cas st = "long"
      x = '<number:date-style style:name="' + nom + '" number:language="fr" number:country="FR"><number:day-of-week number:style="long"/><number:text> </number:text><number:day/><number:text> </number:text><number:month number:textual="true" number:style="long"/><number:text> </number:text><number:year number:style="long"/></number:date-style>'
    cas st = "mois"
      x = '<number:date-style style:name="' + nom + '" number:language="fr" number:country="FR"><number:month number:textual="true" number:style="long"/><number:text> </number:text><number:year number:style="long"/></number:date-style>'
    cas st = "iso"
      x = '<number:date-style style:name="' + nom + '"><number:year number:style="long"/><number:text>-</number:text><number:month number:style="long"/><number:text>-</number:text><number:day number:style="long"/></number:date-style>'
    autrement
      x = '<number:date-style style:name="' + nom + '"><number:day number:style="long"/><number:text>/</number:text><number:month number:style="long"/><number:text>/</number:text><number:year number:style="long"/></number:date-style>'
    fincas
  cas num = "heure"
    x = '<number:time-style style:name="' + nom + '"><number:hours number:style="long"/><number:text>:</number:text><number:minutes number:style="long"/>' + sisinon(fm.secondes, '<number:text>:</number:text><number:seconds number:style="long"/>', "") + "</number:time-style>"
  cas num = "texte"
    x = '<number:text-style style:name="' + nom + '"><number:text-content/></number:text-style>'
  fincas
  inserer(ctx.styles, x)
retourner nom

fonction ODS_STYLE_CELLULE(ctx, fm)
  si fm = nul
    retourner nul
  finsi
  locale cle = json(fm)
  si ctx.cels[cle] <> nul
    retourner ctx.cels[cle]
  finsi
  ctx.ncel = (ctx.ncel ou 0) + 1
  locale nom = "ce" + ctx.ncel
  ctx.cels[cle] = nom
  locale ds = ODS_STYLE_NUMERO(ctx, fm)
  locale x = '<style:style style:name="' + nom + '" style:family="table-cell" style:parent-style-name="Default"' + sisinon(ds <> nul, ' style:data-style-name="' + (ds ou "") + '"', "") + ">"
  locale cp = {}
  si fm.fond <> nul
    inserer(cp, 'fo:background-color="' + fm.fond + '"')
  finsi
  si fm.bord <> nul
    locale tr = sisinon(fm.bord.epais, "1.5pt", "0.5pt") + " solid #000000"
    inserer(cp, 'fo:border-top="' + sisinon(fm.bord.h, tr, "none") + '" fo:border-bottom="' + sisinon(fm.bord.b, tr, "none") + '" fo:border-left="' + sisinon(fm.bord.g, tr, "none") + '" fo:border-right="' + sisinon(fm.bord.d, tr, "none") + '"')
  finsi
  si fm.renvoi
    inserer(cp, 'fo:wrap-option="wrap"')
  finsi
  si #cp > 0
    x = x + "<style:table-cell-properties " + joindre(cp, " ") + "/>"
  finsi
  si fm.al <> nul
    x = x + '<style:paragraph-properties fo:text-align="' + sisinon(fm.al = "c", "center", sisinon(fm.al = "d", "end", "start")) + '"/>'
  finsi
  locale tp = ODT_PROPS_TEXTE({POLICE = fm.police, TAILLE = fm.taille, G = fm.g, I = fm.i, S = fm.s, COUL = fm.coul})
  si tp <> ""
    x = x + "<style:text-properties " + tp + "/>"
  finsi
  inserer(ctx.styles, x + "</style:style>")
retourner nom

fonction ODS_VALEUR_ATTRIBUTS(cel)
  && attributs de valeur et texte affiché
  locale v = cel.val
  locale fm = cel.fmt ou {}
  si EST_ERR(v)
    retourner {att = ' office:value-type="string" office:string-value=""', texte = v.err}
  finsi
  si v = nul
    retourner {att = "", texte = ""}
  finsi
  si type(v) = "logique"
    retourner {att = ' office:value-type="boolean" office:boolean-value="' + sisinon(v, "true", "false") + '"', texte = sisinon(v, "VRAI", "FAUX")}
  finsi
  si type(v) = "chaine"
    retourner {att = ' office:value-type="string"', texte = v}
  finsi
  locale t = TB_FORMATER(v, fm)
  faire cas
  cas fm.num = "pourcent"
    retourner {att = ' office:value-type="percentage" office:value="' + chaine(v) + '"', texte = t}
  cas fm.num = "monetaire"
    retourner {att = ' office:value-type="currency" office:currency="EUR" office:value="' + chaine(v) + '"', texte = t}
  cas fm.num = "date"
    locale j = JOURS_DE_SERIE(v)
    locale frac = v - plancher(v)
    locale d = ISO_DATE(j)
    si frac > 0
      locale s = arrondi(frac * 86400)
      d = d + "T" + Z2(entier(s / 3600)) + ":" + Z2(entier(s / 60) % 60) + ":" + Z2(s % 60)
    finsi
    retourner {att = ' office:value-type="date" office:date-value="' + d + '"', texte = t}
  cas fm.num = "heure"
    locale s = arrondi((v - plancher(v)) * 86400)
    retourner {att = ' office:value-type="time" office:time-value="PT' + Z2(entier(s / 3600) + plancher(v) * 24) + "H" + Z2(entier(s / 60) % 60) + "M" + Z2(s % 60) + 'S"', texte = t}
  fincas
retourner {att = ' office:value-type="float" office:value="' + chaine(v) + '"', texte = t}

fonction ODS_TEXTE_P(t)
  locale l = {}
  pour chaque x dans decouper(t, car(10))
    inserer(l, "<text:p>" + ODT_TEXTE_XML(x) + "</text:p>")
  suivant
retourner joindre(l, "")

fonction ODS_FEUILLE_XML(ctx, f)
  locale e = TB_ETENDUE(f)
  locale nr = max(1, e.r), nc = max(1, e.c)
  && étendue des formats seuls (bordures, fonds) aussi
  pour chaque k, cel dans f.cel
    si cel.fmt <> nul
      nr = max(nr, entier(k / 4096))
      nc = max(nc, k % 4096)
    finsi
  suivant
  locale l = {'<table:table table:name="' + XESC(f.nom) + '" table:style-name="ta1">'}
  && colonnes
  pour c = 1 a nc
    locale w = TB_LARGEUR(f, c)
    locale cle = "col" + w
    si ctx.cols[cle] = nul
      ctx.ncol = (ctx.ncol ou 0) + 1
      ctx.cols[cle] = "co" + ctx.ncol
      inserer(ctx.styles, '<style:style style:name="co' + ctx.ncol + '" style:family="table-column"><style:table-column-properties fo:break-before="auto" style:column-width="' + PT(w * 0.75) + '"/></style:style>')
    finsi
    inserer(l, '<table:table-column table:style-name="' + ctx.cols[cle] + '" table:default-cell-style-name="Default"/>')
  suivant
  pour r = 1 a nr
    locale h = TB_HAUTEUR(f, r)
    locale cle = "lig" + h
    si ctx.lignes[cle] = nul
      ctx.nlig = (ctx.nlig ou 0) + 1
      ctx.lignes[cle] = "ro" + ctx.nlig
      inserer(ctx.styles, '<style:style style:name="ro' + ctx.nlig + '" style:family="table-row"><style:table-row-properties style:row-height="' + PT(h * 0.75) + '" fo:break-before="auto" style:use-optimal-row-height="' + sisinon(f.haut[r] = nul, "true", "false") + '"/></style:style>')
    finsi
    inserer(l, '<table:table-row table:style-name="' + ctx.lignes[cle] + '">')
    locale vides = 0
    pour c = 1 a nc
      locale cel = TB_CEL(f, r, c)
      si cel = nul ou (cel.val = nul et cel.f = nul et cel.fmt = nul)
        vides += 1
      sinon
        si vides > 0
          inserer(l, sisinon(vides > 1, '<table:table-cell table:number-columns-repeated="' + vides + '"/>', "<table:table-cell/>"))
          vides = 0
        finsi
        locale st = ODS_STYLE_CELLULE(ctx, cel.fmt)
        locale va = ODS_VALEUR_ATTRIBUTS(cel)
        locale fo = ""
        si cel.f <> nul
          locale of = TB_VERS_OPENFORMULA(cel.f)
          si of <> nul
            fo = ' table:formula="' + XESC(of) + '"'
          finsi
        finsi
        locale ouv = "<table:table-cell" + sisinon(st <> nul, ' table:style-name="' + (st ou "") + '"', "") + fo + va.att
        si va.texte = ""
          inserer(l, ouv + "/>")
        sinon
          inserer(l, ouv + ">" + ODS_TEXTE_P(va.texte) + "</table:table-cell>")
        finsi
      finsi
    suivant
    inserer(l, "</table:table-row>")
  suivant
  inserer(l, "</table:table>")
retourner joindre(l, "")

procedure ODS_ECRIRE(cl, chemin)
  TB_RECALCULER(cl)
  locale ctx = {nums = {}, cels = {}, cols = {}, lignes = {}, styles = {}}
  locale tables = {}
  pour chaque f dans cl.feuilles
    inserer(tables, ODS_FEUILLE_XML(ctx, f))
  suivant
  locale noms = {}
  pour chaque n, d dans cl.noms ou {}
    locale fn = "$'" + remplacertexte(d.feuille ou cl.feuilles[1].nom, "'", "''") + "'"
    inserer(noms, '<table:named-range table:name="' + XESC(n) + '" table:base-cell-address="' + XESC(fn + ".$A$1") + '" table:cell-range-address="' + XESC(fn + ".$" + COL_NOM(d.c1) + "$" + d.r1 + ":.$" + COL_NOM(d.c2) + "$" + d.r2) + '"/>')
  suivant
  locale content = '<?xml version="1.0" encoding="UTF-8"?>' + car(10) + "<office:document-content " + ODF_NS() + ">" + ODF_POLICES_DECL() + ;
    '<office:automatic-styles><style:style style:name="ta1" style:family="table" style:master-page-name="Default"><style:table-properties table:display="true" style:writing-mode="lr-tb"/></style:style>' + ;
    joindre(ctx.styles, car(10)) + "</office:automatic-styles><office:body><office:spreadsheet>" + car(10) + joindre(tables, car(10)) + ;
    sisinon(#noms > 0, "<table:named-expressions>" + joindre(noms, "") + "</table:named-expressions>", "") + "</office:spreadsheet></office:body></office:document-content>"
  locale styles = '<?xml version="1.0" encoding="UTF-8"?><office:document-styles ' + ODF_NS() + ">" + ODF_POLICES_DECL() + ;
    '<office:styles><style:default-style style:family="table-cell"><style:paragraph-properties style:tab-stop-distance="1.25cm"/><style:text-properties style:font-name="Poppins" fo:font-size="10pt" fo:language="fr" fo:country="FR"/></style:default-style>' + ;
    '<style:style style:name="Default" style:family="table-cell"/></office:styles>' + ;
    '<office:automatic-styles><style:page-layout style:name="pm1"><style:page-layout-properties fo:page-width="21cm" fo:page-height="29.7cm" fo:margin-top="1.27cm" fo:margin-bottom="1.27cm" fo:margin-left="1.27cm" fo:margin-right="1.27cm" style:print="' + sisinon(cl.feuilles[1].page.quadrillage <> faux, "grid ", "") + 'charts drawings objects zero-values"/></style:page-layout></office:automatic-styles>' + ;
    '<office:master-styles><style:master-page style:name="Default" style:page-layout-name="pm1"/></office:master-styles></office:document-styles>'
  locale extras = {}
  pour chaque f dans cl.feuilles
    inserer(extras, {feuille = f.nom, graphs = f.graphs, figer = f.figer, page = f.page})
  suivant
  locale parties = {{nom = "content.xml", contenu = content}, {nom = "styles.xml", contenu = styles}, ;
                    {nom = "meta.xml", contenu = ODF_META({titre = cl.titre, auteur = REG.auteur}, "Popcorn/1.0 (Lexis+)")}, ;
                    {nom = "settings.xml", contenu = '<?xml version="1.0" encoding="UTF-8"?><office:document-settings ' + ODF_NS() + "/>"}, ;
                    {nom = "Popcorn/feuilles.json", contenu = json(extras), type = "application/json"}}
  ODF_ECRIRE(chemin, sisinon(EXTENSION(chemin) = "ots", "application/vnd.oasis.opendocument.spreadsheet-template", "application/vnd.oasis.opendocument.spreadsheet"), parties)
retourner

&& ------------------------------------------------------------------ lecture

fonction ODS_LIRE_NOMBRES(racine)
  && styles de données → formats Popcorn
  locale r = {}
  pour chaque n dans racine.e ou {}
    si type(n) = "table" et commencepar(n.n, "number:") et finitpar(n.n, "-style")
      locale nom = n.a["style:name"]
      locale fm = {}
      locale num_el = XML_PREMIER(n, "number:number")
      si num_el <> nul
        fm.dec = nombre(num_el.a["number:decimal-places"] ou "0") ou 0
        fm.milliers = num_el.a["number:grouping"] = "true"
      finsi
      faire cas
      cas n.n = "number:currency-style"
        fm.num = "monetaire"
        locale sym = XML_PREMIER(n, "number:currency-symbol")
        si sym <> nul
          fm.symbole = XML_TEXTE(sym)
        finsi
      cas n.n = "number:percentage-style"
        fm.num = "pourcent"
      cas n.n = "number:date-style"
        fm.num = "date"
        fm.style = sisinon(XML_PREMIER(n, "number:day") = nul, "mois", sisinon(XML_PREMIER(n, "number:day-of-week") <> nul, "long", "court"))
        fm.dec = nul
      cas n.n = "number:time-style"
        fm.num = "heure"
        fm.secondes = XML_PREMIER(n, "number:seconds") <> nul
        fm.dec = nul
      cas n.n = "number:text-style"
        fm.num = "texte"
      cas XML_PREMIER(n, "number:scientific-number") <> nul
        fm.num = "scientifique"
        fm.dec = nombre(XML_PREMIER(n, "number:scientific-number").a["number:decimal-places"] ou "2") ou 2
      cas XML_PREMIER(n, "number:fraction") <> nul
        fm.num = "fraction"
      cas num_el <> nul
        fm.num = "nombre"
      fincas
      si fm.num <> nul
        r[nom] = fm
      finsi
    finsi
  suivant
retourner r

procedure ODS_LIRE_STYLES(racine, ctx)
  locale auto_ = XML_PREMIER(racine, "office:automatic-styles")
  si auto_ = nul
    auto_ = XML_PREMIER(racine, "office:styles")
  finsi
  si auto_ = nul
    retourner
  finsi
  pour chaque k, v dans ODS_LIRE_NOMBRES(auto_)
    ctx.nums[k] = v
  suivant
  pour chaque s dans XML_ENFANTS(auto_, "style:style")
    locale nom = s.a["style:name"]
    locale fam = s.a["style:family"]
    faire cas
    cas fam = "table-column"
      locale p = XML_PREMIER(s, "style:table-column-properties")
      si p <> nul
        ctx.cols[nom] = arrondi(LONGUEUR_PT(p.a["style:column-width"], 60) / 0.75)
      finsi
    cas fam = "table-row"
      locale p = XML_PREMIER(s, "style:table-row-properties")
      si p <> nul et p.a["style:use-optimal-row-height"] <> "true"
        ctx.lignes[nom] = arrondi(LONGUEUR_PT(p.a["style:row-height"], 15) / 0.75)
      finsi
    cas fam = "table-cell"
      locale fm = {}
      locale ds = s.a["style:data-style-name"]
      si ds <> nul et ctx.nums[ds] <> nul
        pour chaque k, v dans ctx.nums[ds]
          fm[k] = v
        suivant
      finsi
      locale cp = XML_PREMIER(s, "style:table-cell-properties")
      si cp <> nul
        locale bg = cp.a["fo:background-color"]
        si bg <> nul et bg <> "transparent"
          fm.fond = majuscule(bg)
        finsi
        locale b = {}
        locale tout = cp.a["fo:border"]
        pour chaque x dans {{"fo:border-top", "H"}, {"fo:border-bottom", "B"}, {"fo:border-left", "G"}, {"fo:border-right", "D"}}
          locale val = cp.a[x[1]] ou tout
          si val <> nul et val <> "none"
            b[x[2]] = vrai
            si contient(val, "1.5pt") ou contient(val, "2pt") ou contient(val, "2.5pt")
              b.EPAIS = vrai
            finsi
          finsi
        suivant
        si b.H ou b.B ou b.G ou b.D
          fm.bord = b
        finsi
        si cp.a["fo:wrap-option"] = "wrap"
          fm.renvoi = vrai
        finsi
      finsi
      locale pp = XML_PREMIER(s, "style:paragraph-properties")
      si pp <> nul et pp.a["fo:text-align"] <> nul
        locale al = pp.a["fo:text-align"]
        fm.al = sisinon(al = "center", "c", sisinon(al = "end" ou al = "right", "d", "g"))
      finsi
      locale car_ = ODT_LIRE_PROPS_TEXTE(XML_PREMIER(s, "style:text-properties"), {})
      fm.police = car_.POLICE
      fm.taille = car_.TAILLE
      fm.g = sisinon(car_.G = vrai, vrai, nul)
      fm.i = sisinon(car_.I = vrai, vrai, nul)
      fm.s = sisinon(car_.S = vrai, vrai, nul)
      fm.coul = car_.COUL
      ctx.cels[nom] = fm
    fincas
  suivant
retourner

fonction ODS_DATE_SERIE(s)
  && « 2026-12-25 » ou « 2026-12-25T10:30:00 »
  locale j = LIRE_DATE(gauche(s, 10))
  si j = nul
    retourner nul
  finsi
  locale v = SERIE_DE_JOURS(j)
  si #s > 11
    locale h = decouper(souschaine(s, 12), ":")
    v = v + ((nombre(h[1]) ou 0) * 3600 + (nombre(h[2]) ou 0) * 60 + plancher(nombre(h[3] ou "0") ou 0)) / 86400
  finsi
retourner v

fonction ODS_DUREE(s)
  && « PT12H30M00S » → fraction de jour
  locale t = majuscule(s)
  locale p = position("T", t)
  t = souschaine(t, p + 1)
  locale h = 0, m = 0, sec = 0, buf = ""
  pour chaque c dans caracteres(t)
    si c = "H"
      h = nombre(buf) ou 0
      buf = ""
    sinonsi c = "M"
      m = nombre(buf) ou 0
      buf = ""
    sinonsi c = "S"
      sec = nombre(buf) ou 0
      buf = ""
    sinon
      buf = buf + c
    finsi
  suivant
retourner (h * 3600 + m * 60 + sec) / 86400

procedure ODS_LIRE_CELLULE(ctx, f, x, r, c, style_col)
  locale a = x.a
  locale st = a["table:style-name"] ou style_col
  locale fm = nul
  si st <> nul et ctx.cels[st] <> nul
    fm = COPIE(ctx.cels[st])
  finsi
  locale vt = a["office:value-type"]
  locale val = nul
  faire cas
  cas vt = "float" ou vt = "percentage" ou vt = "currency"
    val = nombre(a["office:value"] ou "0") ou 0
    si fm = nul et vt = "percentage"
      fm = {num = "pourcent", dec = 0}
    finsi
    si fm = nul et vt = "currency"
      fm = {num = "monetaire", dec = 2}
    finsi
  cas vt = "date"
    val = ODS_DATE_SERIE(a["office:date-value"] ou "")
    si fm = nul ou fm.num = nul
      fm = fm ou {}
      fm.num = "date"
    finsi
  cas vt = "time"
    val = ODS_DUREE(a["office:time-value"] ou "PT0H")
    si fm = nul ou fm.num = nul
      fm = fm ou {}
      fm.num = "heure"
    finsi
  cas vt = "boolean"
    val = a["office:boolean-value"] = "true"
  cas vt = "string"
    locale ps = {}
    pour chaque p dans XML_ENFANTS(x, "text:p")
      inserer(ps, XML_TEXTE(p))
    suivant
    val = a["office:string-value"] ou joindre(ps, car(10))
  fincas
  locale formule = nul
  si a["table:formula"] <> nul
    formule = TB_DEPUIS_OPENFORMULA(a["table:formula"])
  finsi
  si val = nul et formule = nul et fm = nul
    retourner
  finsi
  f.cel[CLE(r, c)] = {val = val, f = formule, fmt = fm}
retourner

fonction ODS_LIRE(chemin)
  locale a = ODF_OUVRIR(chemin, "opendocument.spreadsheet")
  locale cl = TB_NOUVEAU(fichier.nom(chemin))
  cl.feuilles = {}
  locale ctx = {nums = {}, cels = {}, cols = {}, lignes = {}}
  si a:existe("styles.xml")
    locale sx = XML_ANALYSER(a:lire("styles.xml"))
    locale stx = XML_CHERCHER(sx, "office:styles")
    si stx <> nul
      pour chaque k, v dans ODS_LIRE_NOMBRES(stx)
        ctx.nums[k] = v
      suivant
    finsi
    ODS_LIRE_STYLES(sx, ctx)
  finsi
  locale cx = XML_ANALYSER(a:lire("content.xml"))
  ODS_LIRE_STYLES(XML_CHERCHER(cx, "office:document-content") ou cx, ctx)
  locale ss = XML_CHERCHER(cx, "office:spreadsheet")
  si ss = nul
    erreur "pas de classeur dans ce fichier"
  finsi
  pour chaque t dans XML_ENFANTS(ss, "table:table")
    locale f = TB_NOUVELLE_FEUILLE(t.a["table:name"] ou ("Feuille" + (#cl.feuilles + 1)))
    && colonnes
    locale styles_col = {}
    locale c = 1
    pour chaque col dans XML_TOUS(t, "table:table-column")
      locale rep = BORNER(nombre(col.a["table:number-columns-repeated"] ou "1") ou 1, 1, 1024)
      pour k = 1 a rep
        si c <= 1024
          si ctx.cols[col.a["table:style-name"] ou ""] <> nul et rep < 200
            f.larg[c] = ctx.cols[col.a["table:style-name"]]
          finsi
          styles_col[c] = col.a["table:default-cell-style-name"]
          si styles_col[c] = "Default"
            styles_col[c] = nul
          finsi
        finsi
        c += 1
      suivant
    suivant
    && lignes
    locale lignes = {}
    pour chaque x dans t.e
      si type(x) = "table"
        si x.n = "table:table-row"
          inserer(lignes, x)
        sinonsi x.n = "table:table-header-rows" ou x.n = "table:table-row-group" ou x.n = "table:table-rows"
          pour chaque y dans XML_TOUS(x, "table:table-row")
            inserer(lignes, y)
          suivant
        finsi
      finsi
    suivant
    locale r = 1
    pour chaque lig dans lignes
      locale rep = nombre(lig.a["table:number-rows-repeated"] ou "1") ou 1
      locale cellules = {}
      pour chaque y dans lig.e
        si type(y) = "table" et (y.n = "table:table-cell" ou y.n = "table:covered-table-cell")
          inserer(cellules, y)
        finsi
      suivant
      locale utile = faux
      pour chaque y dans cellules
        si y.a["office:value-type"] <> nul ou y.a["table:formula"] <> nul
          utile = vrai
        finsi
      suivant
      si non utile
        && lignes vides (éventuellement répétées des milliers de fois) : on saute
        si ctx.lignes[lig.a["table:style-name"] ou ""] <> nul et rep < 100
          pour k = 0 a rep - 1
            f.haut[r + k] = ctx.lignes[lig.a["table:style-name"]]
          suivant
        finsi
        r += rep
      sinon
        pour k = 1 a min(rep, 5000)
          si ctx.lignes[lig.a["table:style-name"] ou ""] <> nul
            f.haut[r] = ctx.lignes[lig.a["table:style-name"]]
          finsi
          c = 1
          pour chaque y dans cellules
            locale crep = BORNER(nombre(y.a["table:number-columns-repeated"] ou "1") ou 1, 1, 1024)
            si y.a["office:value-type"] <> nul ou y.a["table:formula"] <> nul ou (y.a["table:style-name"] <> nul et crep <= 50)
              pour j = 1 a min(crep, 256)
                ODS_LIRE_CELLULE(ctx, f, y, r, c + j - 1, styles_col[c + j - 1])
              suivant
            finsi
            c += crep
          suivant
          r += 1
        suivant
      finsi
    suivant
    inserer(cl.feuilles, f)
  suivant
  && plages nommées
  pour chaque nr dans XML_TOUS(cx, "table:named-range")
    locale adr = nr.a["table:cell-range-address"] ou ""
    locale conv = TB_REF_OF(adr)
    locale feuille = nul
    si contient(conv, "!")
      feuille = remplacertexte(decouper(conv, "!")[1], "'", "")
      conv = decouper(conv, "!")[2]
    finsi
    locale p = decouper(conv, ":")
    locale d1 = LIRE_ADRESSE(p[1] ou "")
    locale d2 = LIRE_ADRESSE(p[2] ou p[1] ou "")
    si d1 <> nul et d2 <> nul
      cl.noms[majuscule(nr.a["table:name"])] = {feuille = feuille, r1 = d1.r, c1 = d1.c, r2 = d2.r, c2 = d2.c}
    finsi
  suivant
  && compléments Popcorn (graphiques, volets figés, mise en page)
  si a:existe("Popcorn/feuilles.json")
    essayer
      pour chaque x dans dejson(a:lire("Popcorn/feuilles.json"))
        locale f = TB_FEUILLE_NOMMEE_DANS(cl, x.FEUILLE)
        si f <> nul
          f.graphs = TB_CLES_MINUSCULES(x.GRAPHS) ou {}
          f.figer = TB_CLES_MINUSCULES(x.FIGER)
          si x.PAGE <> nul
            f.page = TB_CLES_MINUSCULES(x.PAGE)
          finsi
        finsi
      suivant
    capturer e
    finessayer
  finsi
  si #cl.feuilles = 0
    inserer(cl.feuilles, TB_NOUVELLE_FEUILLE("Feuille1"))
  finsi
retourner cl

fonction TB_CLES_MINUSCULES(v)
  && dejson rend les clefs en majuscules, comme l'accès par point : rien à convertir
retourner v
