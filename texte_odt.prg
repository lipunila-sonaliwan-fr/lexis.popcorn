&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : format OpenDocument texte (ISO/IEC 26300, ODF 1.3), lecture et écriture
&& Écrit : styles nommés, mise en forme directe (styles automatiques), listes, tableaux, images,
&& liens, notes de bas de page, champs, en-tête et pied de page, colonnes, propriétés.

fonction ODT_NOM_STYLE(nom)
  && nom interne ODF d'un style Popcorn
  faire cas
  cas nom = "Normal"
    retourner "Standard"
  cas nom = "Titre"
    retourner "Title"
  cas nom = "Sous-titre"
    retourner "Subtitle"
  cas nom = "Titre 1"
    retourner "Heading_20_1"
  cas nom = "Titre 2"
    retourner "Heading_20_2"
  cas nom = "Titre 3"
    retourner "Heading_20_3"
  cas nom = "Citation"
    retourner "Quotations"
  cas nom = "Code"
    retourner "Preformatted_20_Text"
  cas nom = "Légende"
    retourner "Caption"
  cas nom = "Note de bas de page"
    retourner "Footnote"
  cas nom = "En-tête"
    retourner "Header"
  fincas
  locale r = {}
  pour chaque c dans caracteres(nom)
    si EST_LETTRE(c) et code(c) < 128
      inserer(r, c)
    sinon
      inserer(r, "_" + chaine(code(c)) + "_")
    finsi
  suivant
retourner joindre(r, "")

fonction ODT_PROPS_TEXTE(c)
  && attributs style:text-properties d'une table de propriétés de caractère (clefs majuscules)
  locale a = {}
  si c.POLICE <> nul
    inserer(a, 'style:font-name="' + XESC(c.POLICE) + '"')
  finsi
  si c.TAILLE <> nul
    inserer(a, 'fo:font-size="' + c.TAILLE + 'pt"')
  finsi
  si c.G = vrai
    inserer(a, 'fo:font-weight="bold"')
  sinonsi c.G = faux
    inserer(a, 'fo:font-weight="normal"')
  finsi
  si c.I = vrai
    inserer(a, 'fo:font-style="italic"')
  finsi
  si c.S = vrai
    inserer(a, 'style:text-underline-style="solid" style:text-underline-width="auto" style:text-underline-color="font-color"')
  finsi
  si c.B = vrai
    inserer(a, 'style:text-line-through-style="solid"')
  finsi
  si c.COUL <> nul
    inserer(a, 'fo:color="' + c.COUL + '"')
  finsi
  si c.FOND <> nul et c.FOND <> faux
    inserer(a, 'fo:background-color="' + c.FOND + '"')
  finsi
  si c.POS = "sup"
    inserer(a, 'style:text-position="super 58%"')
  sinonsi c.POS = "sub"
    inserer(a, 'style:text-position="sub 58%"')
  finsi
  si c.MAJ = vrai
    inserer(a, 'fo:text-transform="uppercase"')
  finsi
retourner joindre(a, " ")

fonction ODT_PROPS_PARA(p)
  locale a = {}
  locale al = p.AL
  si al <> nul
    inserer(a, 'fo:text-align="' + sisinon(al = "c", "center", sisinon(al = "d", "end", sisinon(al = "j", "justify", "start"))) + '"')
  finsi
  si p.RG <> nul
    inserer(a, 'fo:margin-left="' + PT(p.RG) + '"')
  finsi
  si p.RD <> nul
    inserer(a, 'fo:margin-right="' + PT(p.RD) + '"')
  finsi
  si p.R1 <> nul
    inserer(a, 'fo:text-indent="' + PT(p.R1) + '"')
  finsi
  si p.AV <> nul
    inserer(a, 'fo:margin-top="' + PT(p.AV) + '"')
  finsi
  si p.AP <> nul
    inserer(a, 'fo:margin-bottom="' + PT(p.AP) + '"')
  finsi
  si p.IL <> nul
    inserer(a, 'fo:line-height="' + arrondi(p.IL * 100) + '%"')
  finsi
  si p.TRAME <> nul et p.TRAME <> 0 et p.TRAME <> faux
    inserer(a, 'fo:background-color="' + p.TRAME + '"')
  finsi
  si p.BORD = vrai
    inserer(a, 'fo:border="0.5pt solid #7F7F7F" fo:padding="3pt"')
  finsi
  si p.ENSEMBLE = vrai
    inserer(a, 'fo:keep-together="always"')
  finsi
retourner joindre(a, " ")

fonction ODT_STYLES_XML(doc)
  locale l = {'<?xml version="1.0" encoding="UTF-8"?>', "<office:document-styles " + ODF_NS() + ">", ODF_POLICES_DECL(), "<office:styles>"}
  inserer(l, '<style:default-style style:family="paragraph"><style:paragraph-properties fo:hyphenation-ladder-count="no-limit" style:writing-mode="lr-tb"/><style:text-properties style:font-name="' + POLICE_STANDARD() + '" fo:font-size="' + TAILLE_STANDARD() + 'pt" fo:language="fr" fo:country="FR" fo:hyphenate="false"/></style:default-style>')
  inserer(l, '<style:default-style style:family="table-cell"/>')
  pour chaque nom dans TXS.ordre_styles
    locale st = TX_STYLES()[nom]
    locale niveau = ""
    si commencepar(nom, "Titre ")
      niveau = ' style:default-outline-level="' + souschaine(nom, 7) + '"'
    finsi
    inserer(l, '<style:style style:name="' + ODT_NOM_STYLE(nom) + '" style:display-name="' + XESC(nom) + '" style:family="paragraph"' + sisinon(nom <> "Normal", ' style:parent-style-name="Standard"', "") + ' style:next-style-name="' + ODT_NOM_STYLE(st.suivant ou "Normal") + '"' + niveau + ' style:class="text">')
    inserer(l, "<style:paragraph-properties " + ODT_PROPS_PARA(st.par) + "/>")
    inserer(l, "<style:text-properties " + ODT_PROPS_TEXTE(st.car) + "/>")
    inserer(l, "</style:style>")
  suivant
  inserer(l, '<style:style style:name="Internet_20_link" style:display-name="Internet link" style:family="text"><style:text-properties fo:color="#1F5FBF" style:text-underline-style="solid" style:text-underline-width="auto" style:text-underline-color="font-color"/></style:style>')
  inserer(l, '<style:style style:name="Footnote_20_Symbol" style:display-name="Footnote Symbol" style:family="text"><style:text-properties style:text-position="super 58%"/></style:style>')
  inserer(l, '<text:notes-configuration text:note-class="footnote" text:citation-style-name="Footnote_20_Symbol" style:num-format="1" text:start-value="0" text:footnotes-position="page" text:start-numbering-at="document"/>')
  inserer(l, "</office:styles><office:automatic-styles>")
  locale pg = doc.page
  locale w = sisinon(pg.paysage, pg.hauteur, pg.largeur)
  locale h = sisinon(pg.paysage, pg.largeur, pg.hauteur)
  inserer(l, '<style:page-layout style:name="pm1"><style:page-layout-properties fo:page-width="' + PT(w) + '" fo:page-height="' + PT(h) + '" style:print-orientation="' + sisinon(pg.paysage, "landscape", "portrait") + '" fo:margin-top="' + PT(sisinon(pg.entete <> nul, (pg.dist_entete ou 28), pg.marges.haut)) + '" fo:margin-bottom="' + PT(sisinon(pg.pied <> nul, (pg.dist_pied ou 28), pg.marges.bas)) + '" fo:margin-left="' + PT(pg.marges.gauche) + '" fo:margin-right="' + PT(pg.marges.droite) + '"' + sisinon((pg.numero_debut ou 1) <> 1, ' style:first-page-number="' + pg.numero_debut + '"', "") + ">")
  si (pg.colonnes ou 1) > 1
    inserer(l, '<style:columns fo:column-count="' + pg.colonnes + '" fo:column-gap="' + PT(pg.ecart ou 21.26) + '"/>')
  finsi
  inserer(l, "</style:page-layout-properties>")
  si pg.entete <> nul
    inserer(l, '<style:header-style><style:header-footer-properties fo:min-height="0pt" fo:margin-bottom="' + PT(max(4, pg.marges.haut - (pg.dist_entete ou 28) - 12)) + '"/></style:header-style>')
  finsi
  si pg.pied <> nul
    inserer(l, '<style:footer-style><style:header-footer-properties fo:min-height="0pt" fo:margin-top="' + PT(max(4, pg.marges.bas - (pg.dist_pied ou 28) - 12)) + '"/></style:footer-style>')
  finsi
  inserer(l, "</style:page-layout>")
  && styles automatiques des en-têtes et pieds
  locale ctx = {auto_t = {}, auto_p = {}, liste_t = {}, liste_p = {}, images = {}, doc = doc, prefixe = "M"}
  locale ent = "", pied = ""
  si pg.entete <> nul
    ent = ODT_PARA_XML(ctx, pg.entete, nul)
  finsi
  si pg.pied <> nul
    pied = ODT_PARA_XML(ctx, pg.pied, nul)
  finsi
  inserer(l, joindre(ctx.liste_t, ""))
  inserer(l, "</office:automatic-styles><office:master-styles>")
  inserer(l, '<style:master-page style:name="Standard" style:page-layout-name="pm1">')
  si pg.entete <> nul
    inserer(l, "<style:header>" + ent + "</style:header>")
    si pg.premiere_differente
      inserer(l, '<style:header-first><text:p/></style:header-first>')
    finsi
  finsi
  si pg.pied <> nul
    inserer(l, "<style:footer>" + pied + "</style:footer>")
    si pg.premiere_differente
      inserer(l, '<style:footer-first><text:p/></style:footer-first>')
    finsi
  finsi
  inserer(l, "</style:master-page></office:master-styles></office:document-styles>")
retourner joindre(l, car(10))

fonction ODT_STYLE_AUTO(ctx, famille, attributs_par, attributs_txt, parent)
  && style automatique (réutilisé si identique) ; renvoie son nom
  locale cle = famille + "|" + (parent ou "") + "|" + attributs_par + "|" + attributs_txt
  locale tbl = sisinon(famille = "text", ctx.auto_t, ctx.auto_p)
  si tbl[cle] <> nul
    retourner tbl[cle]
  finsi
  locale n = 0
  pour chaque k, v dans tbl
    n += 1
  suivant
  locale nom = ctx.prefixe + sisinon(famille = "text", "T", "P") + (n + 1)
  tbl[cle] = nom
  locale x = '<style:style style:name="' + nom + '" style:family="' + famille + '"' + sisinon(parent <> nul, ' style:parent-style-name="' + parent + '"', "") + ">"
  si attributs_par <> ""
    x = x + "<style:paragraph-properties " + attributs_par + "/>"
  finsi
  si attributs_txt <> ""
    x = x + "<style:text-properties " + attributs_txt + "/>"
  finsi
  inserer(ctx.liste_t, x + "</style:style>")
retourner nom

fonction ODT_TEXTE_XML(t)
  && texte avec espaces multiples, tabulations et sauts de ligne
  locale r = {}
  locale cs = caracteres(t)
  locale i = 1
  tantque i <= #cs
    locale c = cs[i]
    si c = car(9)
      inserer(r, "<text:tab/>")
    sinonsi c = car(10)
      inserer(r, "<text:line-break/>")
    sinonsi c = " " et i < #cs et cs[i + 1] = " "
      locale n = 0
      tantque i <= #cs et cs[i] = " "
        n += 1
        i += 1
      fintantque
      inserer(r, " <text:s text:c=\"" + (n - 1) + "\"/>")
      boucler
    sinon
      inserer(r, XESC(c))
    finsi
    i += 1
  fintantque
retourner joindre(r, "")

fonction ODT_RUN_XML(ctx, p, r)
  locale doc = ctx.doc
  si r.NOTE <> nul
    locale np = doc.notes[r.NOTE]
    si np = nul
      retourner ""
    finsi
    retourner '<text:note text:id="ftn' + r.NOTE + '" text:note-class="footnote"><text:note-citation>' + r.NOTE + "</text:note-citation><text:note-body>" + ODT_PARA_XML(ctx, np, nul) + "</text:note-body></text:note>"
  finsi
  locale contenu = ""
  si r.CHAMP <> nul
    locale c = r.CHAMP
    faire cas
    cas c = "page"
      contenu = '<text:page-number text:select-page="current">1</text:page-number>'
    cas c = "pages"
      contenu = "<text:page-count>1</text:page-count>"
    cas c = "date"
      contenu = '<text:date text:date-value="' + ISO_DATE(AUJOURDHUI()) + '">' + DATE_FR(AUJOURDHUI()) + "</text:date>"
    cas c = "datelongue"
      contenu = '<text:date text:date-value="' + ISO_DATE(AUJOURDHUI()) + '">' + XESC(DATE_LONGUE(AUJOURDHUI())) + "</text:date>"
    cas c = "heure"
      contenu = "<text:time>" + gauche(heure(), 5) + "</text:time>"
    cas c = "fichier"
      contenu = '<text:file-name text:display="name-and-extension">' + XESC(doc.titre ou "") + "</text:file-name>"
    cas c = "auteur"
      contenu = "<text:initial-creator>" + XESC(doc.props.auteur ou "") + "</text:initial-creator>"
    cas c = "titre"
      contenu = "<text:title>" + XESC(doc.props.titre ou "") + "</text:title>"
    cas commencepar(c, "fusion:")
      contenu = '<text:placeholder text:placeholder-type="text">«' + XESC(souschaine(c, 8)) + "»</text:placeholder>"
    autrement
      contenu = XESC(r.T)
    fincas
  sinon
    contenu = ODT_TEXTE_XML(r.T)
  finsi
  locale att = ODT_PROPS_TEXTE(r)
  si att <> ""
    contenu = '<text:span text:style-name="' + ODT_STYLE_AUTO(ctx, "text", "", att, nul) + '">' + contenu + "</text:span>"
  finsi
  si r.LIEN <> nul et r.LIEN <> faux
    contenu = '<text:a xlink:type="simple" xlink:href="' + XESC(r.LIEN) + '" text:style-name="Internet_20_link">' + contenu + "</text:a>"
  finsi
retourner contenu

fonction ODT_PARA_XML(ctx, p, saut_avant)
  && un paragraphe (text:p ou text:h)
  locale st = p.style ou "Normal"
  locale pp = {}
  pour chaque k dans {"AL", "RG", "RD", "R1", "AV", "AP", "IL", "TRAME", "BORD", "ENSEMBLE"}
    pp[k] = p[k]
  suivant
  locale att = ODT_PROPS_PARA(pp)
  si saut_avant
    att = rogner(att + ' fo:break-before="page"')
  finsi
  locale nom = ODT_NOM_STYLE(st)
  si att <> ""
    nom = ODT_STYLE_AUTO(ctx, "paragraph", att, "", ODT_NOM_STYLE(st))
  finsi
  locale corps = {}
  pour chaque r dans p.runs
    inserer(corps, ODT_RUN_XML(ctx, p, r))
  suivant
  si commencepar(st, "Titre ") et p.liste = nul
    retourner '<text:h text:style-name="' + nom + '" text:outline-level="' + souschaine(st, 7) + '">' + joindre(corps, "") + "</text:h>"
  finsi
retourner '<text:p text:style-name="' + nom + '">' + joindre(corps, "") + "</text:p>"

fonction ODT_STYLE_LISTE(ctx, type_, puce, format)
  locale cle = "liste|" + type_ + "|" + (puce ou "") + "|" + (format ou "")
  si ctx.auto_p[cle] <> nul
    retourner ctx.auto_p[cle]
  finsi
  ctx.nliste = (ctx.nliste ou 0) + 1
  locale nom = "L" + ctx.nliste
  ctx.auto_p[cle] = nom
  locale l = {'<text:list-style style:name="' + nom + '">'}
  pour niv = 1 a 6
    locale pos_ = '<style:list-level-properties text:list-level-position-and-space-mode="label-alignment"><style:list-level-label-alignment text:label-followed-by="listtab" text:list-tab-stop-position="' + PT(18 * niv + 18) + '" fo:text-indent="-18pt" fo:margin-left="' + PT(18 * niv + 18) + '"/></style:list-level-properties>'
    si type_ = "num"
      locale f = format ou sisinon(niv = 2, "a", sisinon(niv = 3, "i", "1"))
      inserer(l, '<text:list-level-style-number text:level="' + niv + '" style:num-suffix="' + sisinon(f = "a", ")", ".") + '" style:num-format="' + f + '">' + pos_ + "</text:list-level-style-number>")
    sinon
      locale c = puce ou sisinon(niv % 3 = 1, "•", sisinon(niv % 3 = 2, "◦", "▪"))
      inserer(l, '<text:list-level-style-bullet text:level="' + niv + '" text:bullet-char="' + XESC(c) + '">' + pos_ + "</text:list-level-style-bullet>")
    finsi
  suivant
  inserer(l, "</text:list-style>")
  inserer(ctx.liste_t, joindre(l, ""))
retourner nom

fonction ODT_TABLEAU_XML(ctx, bl)
  ctx.ntab = (ctx.ntab ou 0) + 1
  locale nom = "Tableau" + ctx.ntab
  locale nc = #bl.cellules[1]
  inserer(ctx.liste_t, '<style:style style:name="' + nom + '" style:family="table"><style:table-properties style:width="' + PT(ctx.doc.geo.lc ou 450) + '" table:align="margins"/></style:style>')
  locale bord = sisinon(bl.bordure = faux, "none", "0.5pt solid #7F7F7F")
  inserer(ctx.liste_t, '<style:style style:name="' + nom + '.C" style:family="table-cell"><style:table-cell-properties fo:padding="2.5pt" fo:border="' + bord + '"/></style:style>')
  inserer(ctx.liste_t, '<style:style style:name="' + nom + '.E" style:family="table-cell"><style:table-cell-properties fo:padding="2.5pt" fo:border="' + bord + '" fo:background-color="' + (bl.couleur_entete ou "#DCE6F1") + '"/></style:style>')
  locale tp = ODT_STYLE_AUTO(ctx, "paragraph", "", ODT_PROPS_TEXTE({POLICE = bl.police ou POLICE_STANDARD(), TAILLE = bl.taille ou 11}), "Standard")
  locale tpg = ODT_STYLE_AUTO(ctx, "paragraph", "", ODT_PROPS_TEXTE({POLICE = bl.police ou POLICE_STANDARD(), TAILLE = bl.taille ou 11, G = vrai}), "Standard")
  locale l = {'<table:table table:name="' + nom + '" table:style-name="' + nom + '"><table:table-column table:number-columns-repeated="' + nc + '"/>'}
  pour r = 1 a #bl.cellules
    locale ent = r = 1 et bl.entete
    si ent
      inserer(l, "<table:table-header-rows>")
    finsi
    inserer(l, "<table:table-row>")
    pour c = 1 a nc
      locale v = bl.cellules[r][c] ou ""
      locale num = NOMBRE_FR(v)
      locale att = sisinon(num <> nul et non ent, ' office:value-type="float" office:value="' + num + '"', ' office:value-type="string"')
      locale ps = {}
      pour chaque ligne dans decouper(v, car(10))
        inserer(ps, '<text:p text:style-name="' + sisinon(ent, tpg, tp) + '">' + ODT_TEXTE_XML(ligne) + "</text:p>")
      suivant
      inserer(l, '<table:table-cell table:style-name="' + nom + sisinon(ent, ".E", ".C") + '"' + att + ">" + joindre(ps, "") + "</table:table-cell>")
    suivant
    inserer(l, "</table:table-row>")
    si ent
      inserer(l, "</table:table-header-rows>")
    finsi
  suivant
  inserer(l, "</table:table>")
retourner joindre(l, "")

fonction ODT_CONTENT_XML(doc, ctx)
  locale corps = {}
  locale pile = {}
  && pile des listes ouvertes : {type, niveau}
  locale saut = faux
  locale nb = #doc.blocs
  pour i = 1 a nb
    locale bl = doc.blocs[i]
    && fermer les listes si besoin
    locale niv = 0
    si bl.genre = "p" et bl.liste <> nul
      niv = BORNER(bl.liste.niveau ou 1, 1, 6)
    finsi
    tantque #pile > niv ou (#pile > 0 et niv > 0 et #pile = niv et pile[#pile].type <> bl.liste.type)
      inserer(corps, "</text:list-item></text:list>")
      retirer(pile)
    fintantque
    faire cas
    cas bl.genre = "saut"
      saut = vrai
    cas bl.genre = "filet"
      inserer(corps, '<text:p text:style-name="' + ODT_STYLE_AUTO(ctx, "paragraph", 'fo:border-bottom="0.75pt solid #7F7F7F" fo:padding-bottom="2pt" fo:margin-bottom="8pt"', 'fo:font-size="4pt"', "Standard") + '"/>')
    cas bl.genre = "tableau"
      inserer(corps, ODT_TABLEAU_XML(ctx, bl))
    cas bl.genre = "image"
      ctx.nimg = (ctx.nimg ou 0) + 1
      locale ext = sisinon(contient(minuscule(bl.nom ou ""), ".jp"), ".jpg", ".png")
      locale chemin = "Pictures/image" + ctx.nimg + ext
      locale donnees = bl.donnees
      si donnees = nul et bl.fichier <> nul et fichier.existe(bl.fichier)
        donnees = fichier.lireoctets(bl.fichier)
      finsi
      si donnees <> nul
        inserer(ctx.images, {nom = chemin, contenu = donnees, type = sisinon(ext = ".jpg", "image/jpeg", "image/png")})
        locale al = sisinon(bl.al = "g", "start", sisinon(bl.al = "d", "end", "center"))
        locale ps = ODT_STYLE_AUTO(ctx, "paragraph", 'fo:text-align="' + al + '"' + sisinon(saut, ' fo:break-before="page"', ""), "", "Standard")
        saut = faux
        inserer(corps, '<text:p text:style-name="' + ps + '"><draw:frame draw:name="Image' + ctx.nimg + '" text:anchor-type="as-char" svg:width="' + PT(bl.largeur) + '" svg:height="' + PT(bl.hauteur) + '" draw:z-index="0"><draw:image xlink:href="' + chemin + '" xlink:type="simple" xlink:show="embed" xlink:actuate="onLoad"/></draw:frame></text:p>')
      finsi
    cas bl.genre = "p"
      si niv > 0
        si #pile = niv
          inserer(corps, "</text:list-item><text:list-item>")
        finsi
        tantque #pile < niv
          locale ls = ODT_STYLE_LISTE(ctx, bl.liste.type, bl.liste.puce, bl.liste.format)
          inserer(corps, sisinon(#pile = 0, '<text:list text:style-name="' + ls + '"><text:list-item>', "<text:list><text:list-item>"))
          inserer(pile, {type = bl.liste.type})
        fintantque
      finsi
      inserer(corps, ODT_PARA_XML(ctx, bl, saut))
      saut = faux
    fincas
  suivant
  tantque #pile > 0
    inserer(corps, "</text:list-item></text:list>")
    retirer(pile)
  fintantque
retourner joindre(corps, car(10))

procedure ODT_ECRIRE(doc, chemin)
  TX_PAGINER(doc)
  locale ctx = {auto_t = {}, auto_p = {}, liste_t = {}, images = {}, doc = doc, prefixe = ""}
  locale corps = ODT_CONTENT_XML(doc, ctx)
  locale content = '<?xml version="1.0" encoding="UTF-8"?>' + car(10) + "<office:document-content " + ODF_NS() + ">" + ODF_POLICES_DECL() + ;
    "<office:automatic-styles>" + joindre(ctx.liste_t, car(10)) + "</office:automatic-styles><office:body><office:text>" + car(10) + corps + car(10) + "</office:text></office:body></office:document-content>"
  locale mots = TX_NB_MOTS(doc)
  locale stats = '<meta:document-statistic meta:page-count="' + (doc.nbpages ou 1) + '" meta:paragraph-count="' + #doc.blocs + '" meta:word-count="' + mots + '"/>'
  locale props = COPIE(doc.props)
  props.statistiques = stats
  locale parties = {{nom = "content.xml", contenu = content}, {nom = "styles.xml", contenu = ODT_STYLES_XML(doc)}, {nom = "meta.xml", contenu = ODF_META(props, "Popcorn/1.0 (Lexis+)")}, ;
                    {nom = "settings.xml", contenu = '<?xml version="1.0" encoding="UTF-8"?><office:document-settings ' + ODF_NS() + '/>'}}
  pour chaque im dans ctx.images
    inserer(parties, im)
  suivant
  ODF_ECRIRE(chemin, sisinon(EXTENSION(chemin) = "ott", "application/vnd.oasis.opendocument.text-template", "application/vnd.oasis.opendocument.text"), parties)
retourner

&& ------------------------------------------------------------------ lecture

fonction ODT_LIRE_PROPS_TEXTE(tp, c)
  && attributs de style:text-properties → propriétés de caractère (dans c)
  si tp = nul
    retourner c
  finsi
  locale a = tp.a
  si a["style:font-name"] <> nul
    c.POLICE = POLICE_VALIDE(a["style:font-name"])
  sinonsi a["fo:font-family"] <> nul
    c.POLICE = POLICE_VALIDE(remplacertexte(a["fo:font-family"], "'", ""))
  finsi
  si a["fo:font-size"] <> nul et non finitpar(a["fo:font-size"], "%")
    c.TAILLE = arrondi(LONGUEUR_PT(a["fo:font-size"], 11), 1)
  finsi
  si a["fo:font-weight"] <> nul
    c.G = sisinon(a["fo:font-weight"] = "bold" ou (nombre(a["fo:font-weight"]) ou 400) >= 600, vrai, faux)
  finsi
  si a["fo:font-style"] <> nul
    c.I = sisinon(a["fo:font-style"] = "italic" ou a["fo:font-style"] = "oblique", vrai, faux)
  finsi
  si a["style:text-underline-style"] <> nul
    c.S = sisinon(a["style:text-underline-style"] <> "none", vrai, faux)
  finsi
  si a["style:text-line-through-style"] <> nul
    c.B = sisinon(a["style:text-line-through-style"] <> "none", vrai, faux)
  finsi
  si a["fo:color"] <> nul
    c.COUL = majuscule(a["fo:color"])
  finsi
  si a["fo:background-color"] <> nul et a["fo:background-color"] <> "transparent"
    c.FOND = majuscule(a["fo:background-color"])
  finsi
  si a["style:text-position"] <> nul
    locale tpos = a["style:text-position"]
    c.POS = sisinon(commencepar(tpos, "super") ou commencepar(tpos, "3"), "sup", sisinon(commencepar(tpos, "sub") ou commencepar(tpos, "-"), "sub", nul))
  finsi
  si a["fo:text-transform"] = "uppercase"
    c.MAJ = vrai
  finsi
retourner c

fonction ODT_LIRE_PROPS_PARA(pp, p)
  si pp = nul
    retourner p
  finsi
  locale a = pp.a
  locale al = a["fo:text-align"]
  si al <> nul
    p.AL = sisinon(al = "center", "c", sisinon(al = "end" ou al = "right", "d", sisinon(al = "justify", "j", "g")))
  finsi
  si a["fo:margin-left"] <> nul
    p.RG = LONGUEUR_PT(a["fo:margin-left"], 0)
  finsi
  si a["fo:margin-right"] <> nul
    p.RD = LONGUEUR_PT(a["fo:margin-right"], 0)
  finsi
  si a["fo:text-indent"] <> nul
    p.R1 = LONGUEUR_PT(a["fo:text-indent"], 0)
  finsi
  si a["fo:margin-top"] <> nul
    p.AV = LONGUEUR_PT(a["fo:margin-top"], 0)
  finsi
  si a["fo:margin-bottom"] <> nul
    p.AP = LONGUEUR_PT(a["fo:margin-bottom"], 0)
  finsi
  locale lh = a["fo:line-height"]
  si lh <> nul et finitpar(lh, "%")
    p.IL = (nombre(gauche(lh, #lh - 1)) ou 100) / 100
  finsi
  si a["fo:background-color"] <> nul et a["fo:background-color"] <> "transparent"
    p.TRAME = majuscule(a["fo:background-color"])
  finsi
  si a["fo:border"] <> nul et a["fo:border"] <> "none"
    p.BORD = vrai
  finsi
  si a["fo:break-before"] = "page"
    p.SAUT = vrai
  finsi
retourner p

procedure ODT_LIRE_STYLES(racine, ctx, automatiques)
  && styles nommés (styles.xml) ou automatiques (content.xml)
  pour chaque s dans XML_TOUS(racine, "style:style")
    locale nom = s.a["style:name"]
    locale e = {famille = s.a["style:family"], parent = s.a["style:parent-style-name"], affichage = s.a["style:display-name"] ou nom, car = {}, par = {}, liste = s.a["style:list-style-name"]}
    ODT_LIRE_PROPS_TEXTE(XML_PREMIER(s, "style:text-properties"), e.car)
    ODT_LIRE_PROPS_PARA(XML_PREMIER(s, "style:paragraph-properties"), e.par)
    ctx.styles[nom] = e
  suivant
  pour chaque s dans XML_TOUS(racine, "text:list-style")
    locale nom = s.a["style:name"]
    locale niveaux = {}
    pour chaque x dans s.e
      si type(x) = "table"
        locale niv = nombre(x.a["text:level"] ou "1") ou 1
        si x.n = "text:list-level-style-number"
          niveaux[niv] = {type = "num", format = x.a["style:num-format"]}
        sinonsi x.n = "text:list-level-style-bullet"
          niveaux[niv] = {type = "puce", puce = x.a["text:bullet-char"]}
        finsi
      finsi
    suivant
    ctx.listes[nom] = niveaux
  suivant
retourner

fonction ODT_STYLE_ETABLI(ctx, nom)
  && nom du style Popcorn correspondant à un style ODF (en remontant les parents)
  locale garde = 0
  tantque nom <> nul et garde < 10
    garde += 1
    pour chaque n dans TXS.ordre_styles
      si ODT_NOM_STYLE(n) = nom
        retourner n
      finsi
    suivant
    locale s = ctx.styles[nom]
    si s = nul
      sortir
    finsi
    si s.affichage <> nul et TX_STYLES()[s.affichage] <> nul
      retourner s.affichage
    finsi
    si commencepar(nom, "Heading_20_") ou commencepar(nom, "Heading ")
      locale n = droite(nom, 1)
      si contient("123", n)
        retourner "Titre " + n
      finsi
      retourner "Titre 3"
    finsi
    nom = s.parent
  fintantque
retourner "Normal"

fonction ODT_CAR_STYLE(ctx, nom, avec_nommes)
  && propriétés de caractère d'un style (parents compris, styles nommés Popcorn exclus)
  locale c = {}
  locale chaine_ = {}
  locale garde = 0
  tantque nom <> nul et garde < 10
    garde += 1
    locale s = ctx.styles[nom]
    si s = nul
      sortir
    finsi
    si non avec_nommes et ODT_STYLE_ETABLI_DIRECT(nom)
      sortir
    finsi
    inserer(chaine_, s, 1)
    nom = s.parent
  fintantque
  pour chaque s dans chaine_
    pour chaque k, v dans s.car
      c[k] = v
    suivant
  suivant
retourner c

fonction ODT_STYLE_ETABLI_DIRECT(nom)
  pour chaque n dans TXS.ordre_styles
    si ODT_NOM_STYLE(n) = nom
      retourner vrai
    finsi
  suivant
retourner faux

procedure ODT_RUNS(ctx, el, props, runs)
  && parcourt le contenu d'un paragraphe et produit des segments
  pour chaque x dans el.e
    si type(x) = "chaine"
      && les espaces du XML se réduisent à un seul
      locale t = remplacertexte(remplacertexte(x, car(10), " "), car(9), " ")
      tantque contient(t, "  ")
        t = remplacertexte(t, "  ", " ")
      fintantque
      si t <> ""
        locale r = COPIE(props)
        r.T = t
        inserer(runs, r)
      finsi
    sinon
      locale n = x.n
      faire cas
      cas n = "text:span"
        locale p2 = COPIE(props)
        pour chaque k, v dans ODT_CAR_STYLE(ctx, x.a["text:style-name"], faux)
          p2[k] = v
        suivant
        ODT_RUNS(ctx, x, p2, runs)
      cas n = "text:a"
        locale p2 = COPIE(props)
        p2.LIEN = x.a["xlink:href"]
        ODT_RUNS(ctx, x, p2, runs)
      cas n = "text:s"
        locale r = COPIE(props)
        r.T = REPETER(" ", nombre(x.a["text:c"] ou "1") ou 1)
        inserer(runs, r)
      cas n = "text:tab"
        locale r = COPIE(props)
        r.T = car(9)
        inserer(runs, r)
      cas n = "text:line-break"
        locale r = COPIE(props)
        r.T = car(10)
        inserer(runs, r)
      cas n = "text:note"
        locale corps = XML_PREMIER(x, "text:note-body")
        locale np = TX_PARA("Note de bas de page", "")
        si corps <> nul
          locale rr = {}
          pour chaque p dans XML_ENFANTS(corps, "text:p")
            si #rr > 0
              inserer(rr, {T = " "})
            finsi
            ODT_RUNS(ctx, p, {}, rr)
          suivant
          si #rr > 0
            np.runs = rr
          finsi
        finsi
        inserer(ctx.doc.notes, np)
        inserer(runs, {T = "¹", NOTE = #ctx.doc.notes})
      cas n = "text:page-number" ou n = "text:page-count" ou n = "text:date" ou n = "text:time" ou n = "text:file-name" ou n = "text:title" ou n = "text:initial-creator" ou n = "text:author-name"
        locale r = COPIE(props)
        r.T = "¤"
        r.CHAMP = sisinon(n = "text:page-number", "page", sisinon(n = "text:page-count", "pages", sisinon(n = "text:date", "date", sisinon(n = "text:time", "heure", sisinon(n = "text:file-name", "fichier", sisinon(n = "text:title", "titre", "auteur"))))))
        inserer(runs, r)
      cas n = "text:placeholder"
        locale t = XML_TEXTE(x)
        locale r = COPIE(props)
        si commencepar(t, "«") et finitpar(t, "»")
          r.T = "¤"
          r.CHAMP = "fusion:" + souschaine(t, 2, #t - 2)
        sinon
          r.T = t
        finsi
        inserer(runs, r)
      cas n = "draw:frame"
        locale im = XML_PREMIER(x, "draw:image")
        si im <> nul et im.a["xlink:href"] <> nul
          inserer(ctx.images_attente, {href = im.a["xlink:href"], largeur = LONGUEUR_PT(x.a["svg:width"], 200), hauteur = LONGUEUR_PT(x.a["svg:height"], 150)})
        finsi
      cas n = "text:bookmark" ou n = "text:bookmark-start" ou n = "text:bookmark-end" ou n = "office:annotation" ou n = "text:soft-page-break" ou n = "office:annotation-end"
        && ignorés
      autrement
        ODT_RUNS(ctx, x, props, runs)
      fincas
    finsi
  suivant
retourner

fonction ODT_PARAGRAPHE(ctx, el, liste)
  locale nom = el.a["text:style-name"]
  locale p = {genre = "p", style = ODT_STYLE_ETABLI(ctx, nom), runs = {}}
  si el.n = "text:h" et non commencepar(p.style, "Titre")
    p.style = "Titre " + BORNER(nombre(el.a["text:outline-level"] ou "1") ou 1, 1, 3)
  finsi
  && mise en forme directe : styles automatiques (et styles nommés inconnus de Popcorn)
  locale s = ctx.styles[nom]
  locale g = 0
  tantque s <> nul et g < 10 et non ODT_STYLE_ETABLI_DIRECT(nom)
    g += 1
    pour chaque k, v dans s.par
      si p[k] = nul
        p[k] = v
      finsi
    suivant
    nom = s.parent
    s = ctx.styles[nom]
  fintantque
  locale base = ODT_CAR_STYLE(ctx, el.a["text:style-name"], faux)
  ctx.images_attente = {}
  ODT_RUNS(ctx, el, base, p.runs)
  si #p.runs = 0
    p.runs = {{T = ""}}
  finsi
  si liste <> nul
    p.liste = liste
  finsi
  P_NORMALISER(p)
retourner p

procedure ODT_BLOCS(ctx, el, niveau_liste, style_liste)
  locale doc = ctx.doc
  pour chaque x dans el.e
    si type(x) = "table"
      locale n = x.n
      faire cas
      cas n = "text:p" ou n = "text:h"
        locale liste = nul
        si niveau_liste > 0
          locale def = nul
          si style_liste <> nul et ctx.listes[style_liste] <> nul
            def = ctx.listes[style_liste][niveau_liste]
          finsi
          liste = {type = sisinon(def <> nul, def.type, "puce"), niveau = niveau_liste}
          si def <> nul et def.type = "num" et def.format <> nul et def.format <> "1"
            liste.format = def.format
          finsi
          si def <> nul et def.puce <> nul
            liste.puce = def.puce
          finsi
          && un seul paragraphe numéroté par élément de liste
          si ctx.item_deja
            liste = nul
          finsi
          ctx.item_deja = vrai
        finsi
        locale p = ODT_PARAGRAPHE(ctx, x, liste)
        si p.saut et #doc.blocs > 0
          inserer(doc.blocs, {genre = "saut"})
        finsi
        p.saut = nul
        && un paragraphe ne contenant qu'une image devient un bloc image
        si #ctx.images_attente > 0 et rogner(P_TXT(p)) = ""
          pour chaque im dans ctx.images_attente
            inserer(doc.blocs, ODT_BLOC_IMAGE(ctx, im, p.al))
          suivant
        sinon
          inserer(doc.blocs, p)
          pour chaque im dans ctx.images_attente
            inserer(doc.blocs, ODT_BLOC_IMAGE(ctx, im, "c"))
          suivant
        finsi
      cas n = "text:list"
        ODT_BLOCS(ctx, x, niveau_liste + 1, x.a["text:style-name"] ou style_liste)
      cas n = "text:list-item" ou n = "text:list-header"
        ctx.item_deja = faux
        ODT_BLOCS(ctx, x, niveau_liste, style_liste)
      cas n = "table:table"
        inserer(doc.blocs, ODT_LIRE_TABLEAU(ctx, x))
      cas n = "text:section" ou n = "text:index-body" ou n = "text:table-of-content"
        ODT_BLOCS(ctx, x, niveau_liste, style_liste)
      fincas
    finsi
  suivant
retourner

fonction ODT_BLOC_IMAGE(ctx, im, al)
  locale donnees = nul
  si ctx.arch:existe(im.href)
    donnees = ctx.arch:lire(im.href)
  finsi
retourner {genre = "image", nom = fichier.nom(im.href), donnees = donnees, largeur = im.largeur, hauteur = im.hauteur, al = al ou "c"}

fonction ODT_LIRE_TABLEAU(ctx, x)
  locale cel = {}
  locale entete = faux
  locale lignes = {}
  pour chaque e dans x.e
    si type(e) = "table"
      si e.n = "table:table-row"
        inserer(lignes, e)
      sinonsi e.n = "table:table-header-rows"
        entete = vrai
        pour chaque r dans XML_ENFANTS(e, "table:table-row")
          inserer(lignes, r)
        suivant
      sinonsi e.n = "table:table-rows"
        pour chaque r dans XML_ENFANTS(e, "table:table-row")
          inserer(lignes, r)
        suivant
      finsi
    finsi
  suivant
  pour chaque r dans lignes
    locale rr = {}
    pour chaque c dans r.e
      si type(c) = "table" et (c.n = "table:table-cell" ou c.n = "table:covered-table-cell")
        locale ps = {}
        pour chaque p dans c.e
          si type(p) = "table" et (p.n = "text:p" ou p.n = "text:h")
            inserer(ps, XML_TEXTE(p))
          sinonsi type(p) = "table" et p.n = "text:list"
            inserer(ps, XML_TEXTE(p))
          finsi
        suivant
        locale rep = BORNER(nombre(c.a["table:number-columns-repeated"] ou "1") ou 1, 1, 50)
        pour k = 1 a rep
          inserer(rr, joindre(ps, car(10)))
        suivant
      finsi
    suivant
    inserer(cel, rr)
  suivant
  si #cel = 0
    cel = {{""}}
  finsi
  TX_EGALISER(cel)
retourner {genre = "tableau", cellules = cel, entete = entete, couleur_entete = "#DCE6F1", taille = 11, police = POLICE_STANDARD(), v = 0}

fonction ODT_LIRE(chemin)
  locale a = ODF_OUVRIR(chemin, "opendocument.text")
  locale doc = TX_NOUVEAU(fichier.nom(chemin))
  doc.blocs = {}
  TX_STYLES()
  locale ctx = {styles = {}, listes = {}, doc = doc, arch = a, images_attente = {}}
  && styles nommés et mise en page
  si a:existe("styles.xml")
    locale sx = XML_ANALYSER(a:lire("styles.xml"))
    ODT_LIRE_STYLES(sx, ctx, faux)
    locale pl = XML_CHERCHER(sx, "style:page-layout-properties")
    si pl <> nul
      locale w = LONGUEUR_PT(pl.a["fo:page-width"], 595.28)
      locale h = LONGUEUR_PT(pl.a["fo:page-height"], 841.89)
      doc.page.paysage = w > h
      doc.page.largeur = min(w, h)
      doc.page.hauteur = max(w, h)
      doc.page.format = "Personnalisé"
      pour chaque f dans TX_FORMATS_PAGE()
        si abs(f[2] - doc.page.largeur) < 3 et abs(f[3] - doc.page.hauteur) < 3
          doc.page.format = f[1]
        finsi
      suivant
      doc.page.marges = {haut = LONGUEUR_PT(pl.a["fo:margin-top"], 56.7), bas = LONGUEUR_PT(pl.a["fo:margin-bottom"], 56.7), gauche = LONGUEUR_PT(pl.a["fo:margin-left"], 56.7), droite = LONGUEUR_PT(pl.a["fo:margin-right"], 56.7)}
      locale col = XML_PREMIER(pl, "style:columns")
      si col <> nul
        doc.page.colonnes = BORNER(nombre(col.a["fo:column-count"] ou "1") ou 1, 1, 4)
        doc.page.ecart = LONGUEUR_PT(col.a["fo:column-gap"], 21.26)
      finsi
      si pl.a["style:first-page-number"] <> nul
        doc.page.numero_debut = nombre(pl.a["style:first-page-number"]) ou 1
      finsi
    finsi
    locale mp = XML_CHERCHER(sx, "style:master-page")
    si mp <> nul
      locale hd = XML_PREMIER(mp, "style:header")
      locale ft = XML_PREMIER(mp, "style:footer")
      si hd <> nul
        locale p = XML_PREMIER(hd, "text:p")
        si p <> nul
          doc.page.entete = ODT_PARAGRAPHE(ctx, p, nul)
          doc.page.entete.style = "En-tête"
          doc.page.marges.haut = doc.page.marges.haut + 28
          doc.page.dist_entete = 28
        finsi
      finsi
      si ft <> nul
        locale p = XML_PREMIER(ft, "text:p")
        si p <> nul
          doc.page.pied = ODT_PARAGRAPHE(ctx, p, nul)
          doc.page.pied.style = "En-tête"
          doc.page.marges.bas = doc.page.marges.bas + 28
          doc.page.dist_pied = 28
        finsi
      finsi
      doc.page.premiere_differente = XML_PREMIER(mp, "style:header-first") <> nul ou XML_PREMIER(mp, "style:footer-first") <> nul
    finsi
  finsi
  locale cx = XML_ANALYSER(a:lire("content.xml"))
  ODT_LIRE_STYLES(cx, ctx, vrai)
  locale texte = XML_CHERCHER(cx, "office:text")
  si texte <> nul
    ODT_BLOCS(ctx, texte, 0, nul)
  finsi
  si #doc.blocs = 0
    inserer(doc.blocs, TX_PARA("Normal", ""))
  finsi
  doc.props = ODF_LIRE_META(a)
retourner doc
