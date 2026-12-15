&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : fichiers, impression, boîtes de dialogue (police, paragraphe,
&& mise en page, puces, bordures, styles, propriétés), insertions, rechercher/remplacer,
&& statistiques, typographie, publipostage, enveloppes et étiquettes, modèles

&& ------------------------------------------------------------------ fichiers

procedure TX_CMD_NOUVEAU(ev)
  OUVRIR_ESPACE("texte")
  TXS.compteur = (TXS.compteur ou 0) + 1
  TX_OUVRIR_DOC(TX_NOUVEAU("Document " + TXS.compteur))
retourner

fonction TX_CHARGER(chemin)
  && lit un document : OpenDocument texte (.odt), texte brut, Markdown, HTML
  locale ext = EXTENSION(chemin)
  locale doc = nul
  faire cas
  cas ext = "odt" ou ext = "ott"
    doc = ODT_LIRE(chemin)
  cas ext = "md" ou ext = "markdown"
    doc = TX_DEPUIS_MARKDOWN(fichier.lire(chemin))
  cas ext = "html" ou ext = "htm"
    doc = TX_DEPUIS_HTML(fichier.lire(chemin))
  autrement
    doc = TX_DEPUIS_TEXTE(fichier.lire(chemin))
  fincas
  doc.chemin = chemin
  doc.titre = fichier.nom(chemin)
  si ext = "ott"
    doc.chemin = nul
    doc.titre = SANS_EXTENSION(fichier.nom(chemin))
  finsi
  doc.modifie = faux
retourner doc

procedure TX_OUVRIR_CHEMIN(chemin)
  && déjà ouvert ?
  pour chaque d dans TXS.docs
    si d.chemin = chemin
      OUVRIR_ESPACE("texte")
      TX_ACTIVER(d)
      TX_LISTE_DOCS()
      retourner
    finsi
  suivant
  locale doc = TX_CHARGER(chemin)
  OUVRIR_ESPACE("texte")
  && remplace un document vide et non modifié
  si #TXS.docs = 1 et non TXS.docs[1].modifie et TXS.docs[1].chemin = nul et #TXS.docs[1].blocs = 1 et P_LONG(TXS.docs[1].blocs[1]) = 0
    TXS.docs = {}
  finsi
  TX_OUVRIR_DOC(doc)
  HISTORIQUE_AJOUTER(chemin, "texte", doc.titre)
  STATUT("Ouvert : " + chemin)
retourner

fonction TX_DEPUIS_TEXTE(t)
  locale doc = TX_NOUVEAU("Texte")
  doc.blocs = {}
  pour chaque l dans decouper(remplacertexte(t, car(13), ""), car(10))
    inserer(doc.blocs, TX_PARA("Normal", l))
  suivant
  si #doc.blocs = 0
    inserer(doc.blocs, TX_PARA("Normal", ""))
  finsi
retourner doc

fonction TX_RUNS_MD(t)
  && **gras**, *italique*, `code`, [texte](lien)
  locale runs = {}
  locale g = faux, i = faux, c = faux
  locale cur = ""
  locale k = 1
  locale n = #t
  tantque k <= n
    locale ch = souschaine(t, k, 1)
    locale deux = souschaine(t, k, 2)
    si deux = "**" et non c
      inserer(runs, {t = cur, g = g, i = i})
      cur = ""
      g = non g
      k += 2
    sinonsi (ch = "*" ou ch = "_") et non c
      inserer(runs, {t = cur, g = g, i = i})
      cur = ""
      i = non i
      k += 1
    sinonsi ch = "`"
      inserer(runs, {t = cur, g = g, i = i, police = sisinon(c, "DejaVu Sans Mono", nul)})
      cur = ""
      c = non c
      k += 1
    sinonsi ch = "[" et position("](", souschaine(t, k)) > 0
      locale reste = souschaine(t, k + 1)
      locale p1 = position("](", reste)
      locale p2 = position(")", souschaine(reste, p1 + 2))
      si p2 > 0
        inserer(runs, {t = cur, g = g, i = i})
        cur = ""
        inserer(runs, {t = gauche(reste, p1 - 1), lien = souschaine(reste, p1 + 2, p2 - 1)})
        k += p1 + 2 + p2
      sinon
        cur = cur + ch
        k += 1
      finsi
    sinon
      cur = cur + ch
      k += 1
    finsi
  fintantque
  inserer(runs, {t = cur, g = g, i = i, police = sisinon(c, "DejaVu Sans Mono", nul)})
  locale r = {}
  pour chaque x dans runs
    si x.t <> ""
      si non x.g
        x.g = nul
      finsi
      si non x.i
        x.i = nul
      finsi
      inserer(r, x)
    finsi
  suivant
  si #r = 0
    r = {{t = ""}}
  finsi
retourner r

fonction TX_DEPUIS_MARKDOWN(t)
  locale doc = TX_NOUVEAU("Markdown")
  doc.blocs = {}
  locale code = faux
  locale lignes = decouper(remplacertexte(t, car(13), ""), car(10))
  locale i = 1
  tantque i <= #lignes
    locale l = lignes[i]
    locale p = nul
    faire cas
    cas commencepar(l, "```")
      code = non code
    cas code
      p = TX_PARA("Code", l)
    cas commencepar(l, "### ")
      p = TX_PARA("Titre 3", souschaine(l, 5))
    cas commencepar(l, "## ")
      p = TX_PARA("Titre 2", souschaine(l, 4))
    cas commencepar(l, "# ")
      p = TX_PARA("Titre 1", souschaine(l, 3))
    cas commencepar(l, "> ")
      p = {genre = "p", style = "Citation", runs = TX_RUNS_MD(souschaine(l, 3))}
    cas rogner(l) = "---" ou rogner(l) = "***"
      p = {genre = "filet"}
    cas commencepar(rogner(l), "- ") ou commencepar(rogner(l), "* ")
      locale niv = entier((#l - #rognerg(l)) / 2) + 1
      p = {genre = "p", style = "Normal", runs = TX_RUNS_MD(souschaine(rogner(l), 3)), liste = {type = "puce", niveau = niv}}
    cas MD_NUMERO(l)
      locale niv = entier((#l - #rognerg(l)) / 2) + 1
      locale r = rogner(l)
      p = {genre = "p", style = "Normal", runs = TX_RUNS_MD(souschaine(r, position(" ", r) + 1)), liste = {type = "num", niveau = niv}}
    cas commencepar(l, "|") et i < #lignes et commencepar(lignes[i + 1], "|") et contient(lignes[i + 1], "-")
      && tableau Markdown
      locale cel = {}
      tantque i <= #lignes et commencepar(lignes[i], "|")
        si non SEULEMENT(lignes[i], "| :-")
          locale cs = decouper(souschaine(lignes[i], 2, #lignes[i] - 2), "|")
          locale rr = {}
          pour chaque c dans cs
            inserer(rr, rogner(c))
          suivant
          inserer(cel, rr)
        finsi
        i += 1
      fintantque
      i -= 1
      TX_EGALISER(cel)
      p = {genre = "tableau", cellules = cel, entete = vrai, taille = 10, v = 0}
    autrement
      p = {genre = "p", style = "Normal", runs = TX_RUNS_MD(l)}
    fincas
    si p <> nul
      inserer(doc.blocs, p)
    finsi
    i += 1
  fintantque
  si #doc.blocs = 0
    inserer(doc.blocs, TX_PARA("Normal", ""))
  finsi
retourner doc

procedure TX_EGALISER(cel)
  locale nc = 1
  pour chaque r dans cel
    nc = max(nc, #r)
  suivant
  pour chaque r dans cel
    tantque #r < nc
      inserer(r, "")
    fintantque
  suivant
retourner

fonction TX_DEPUIS_HTML(h)
  && lecture simple : titres, paragraphes, listes ; le reste devient du texte
  locale t = HTML_EN_MD(remplacertexte(h, car(13), ""))
  t = XML_ENTITES(t)
  locale l = {}
  pour chaque x dans decouper(t, car(10))
    si rogner(x) <> ""
      inserer(l, rogner(x))
    finsi
  suivant
retourner TX_DEPUIS_MARKDOWN(joindre(l, car(10)))

procedure TX_CMD_ENREGISTRER(ev)
  locale doc = TXS.doc
  si doc.chemin = nul ou EXTENSION(doc.chemin) <> "odt"
    TX_CMD_ENREGISTRER_SOUS(nul)
    retourner
  finsi
  TX_ECRIRE(doc, doc.chemin)
retourner

procedure TX_CMD_ENREGISTRER_SOUS(ev)
  locale doc = TXS.doc
  locale c = ui.enregistrerfichier{titre = "Enregistrer le document", dossier = DOSSIER_DOCUMENTS(), nom = AVEC_EXTENSION(SANS_EXTENSION(doc.titre), "odt"), filtre = "Texte OpenDocument|*.odt|Modèle OpenDocument|*.ott|Texte brut|*.txt|Markdown|*.md|Page web|*.html"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  si EXTENSION(c) = ""
    c = c + ".odt"
  finsi
  TX_ECRIRE(doc, c)
retourner

procedure TX_ECRIRE(doc, c)
  locale ext = EXTENSION(c)
  essayer
    faire cas
    cas ext = "odt" ou ext = "ott"
      ODT_ECRIRE(doc, c)
    cas ext = "md"
      fichier.ecrire(c, TX_VERS_MARKDOWN(doc))
    cas ext = "html" ou ext = "htm"
      fichier.ecrire(c, TX_VERS_HTML(doc))
    autrement
      fichier.ecrire(c, TX_VERS_TEXTE(doc))
    fincas
  capturer e
    ui.alerte("Enregistrement impossible :" + car(10) + chaine(e), "stop", "Popcorn")
    retourner
  finessayer
  si ext = "odt"
    doc.chemin = c
    doc.titre = fichier.nom(c)
    doc.modifie = faux
    HISTORIQUE_AJOUTER(c, "texte", doc.titre)
  finsi
  TXS.titre_modifie = faux
  TX_LISTE_DOCS()
  TX_UI_ETAT()
  TITRE_FENETRE()
  STATUT("Enregistré : " + c + sisinon(ext <> "odt" et ext <> "ott", " (export : la mise en forme fine n'est conservée qu'en .odt)", ""))
retourner

procedure TX_CMD_EXPORTER(ev)
  locale doc = TXS.doc
  locale c = ui.enregistrerfichier{titre = "Exporter le document", dossier = DOSSIER_DOCUMENTS(), nom = SANS_EXTENSION(doc.titre) + ".pdf", filtre = "PDF|*.pdf|Texte brut|*.txt|Markdown|*.md|Page web|*.html"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  si EXTENSION(c) = "pdf" ou EXTENSION(c) = ""
    TX_PDF(doc, AVEC_EXTENSION(c, "pdf"))
    STATUT("PDF écrit : " + AVEC_EXTENSION(c, "pdf"))
  sinon
    locale ch = doc.chemin, ti = doc.titre, mo = doc.modifie
    TX_ECRIRE(doc, c)
    doc.chemin = ch
    doc.titre = ti
    doc.modifie = mo
  finsi
retourner

procedure TX_CMD_FERMER(ev)
  locale doc = TXS.doc
  si doc.modifie
    si ui.confirmer("« " + doc.titre + " » a été modifié. L'enregistrer avant de le fermer ?", "question")
      TX_CMD_ENREGISTRER(nul)
      si doc.modifie
        retourner
      finsi
    finsi
  finsi
  TX_FERMER_DOC(doc)
retourner

fonction TX_TEXTE_PARA(doc, p)
  && texte d'un paragraphe, champs résolus
  locale l = {}
  pour chaque r dans p.runs
    si r.champ <> nul ou r.note <> nul
      inserer(l, sisinon(r.note <> nul, "[" + r.note + "]", TX_TEXTE_CHAMP(doc, r, nul)))
    sinon
      inserer(l, r.t)
    finsi
  suivant
retourner joindre(l, "")

fonction TX_TABLEAU_TEXTE(bl)
  locale l = {}
  pour chaque r dans bl.cellules
    inserer(l, joindre(r, car(9)))
  suivant
retourner joindre(l, car(10))

fonction TX_VERS_TEXTE(doc)
  locale l = {}
  pour chaque b dans doc.blocs
    faire cas
    cas b.genre = "p"
      inserer(l, TX_TEXTE_PARA(doc, b))
    cas b.genre = "tableau"
      inserer(l, TX_TABLEAU_TEXTE(b))
    cas b.genre = "filet"
      inserer(l, REPETER("─", 40))
    cas b.genre = "saut"
      inserer(l, car(12))
    fincas
  suivant
retourner joindre(l, car(10))

fonction TX_MD_RUNS(doc, p)
  locale l = {}
  pour chaque r dans p.runs
    locale t = r.t
    si r.champ <> nul
      t = TX_TEXTE_CHAMP(doc, r, nul)
    finsi
    si r.note <> nul
      t = "[^" + r.note + "]"
    sinon
      si r.g et rogner(t) <> ""
        t = "**" + t + "**"
      finsi
      si r.i et rogner(t) <> ""
        t = "*" + t + "*"
      finsi
      si r.lien <> nul et r.lien <> faux
        t = "[" + t + "](" + r.lien + ")"
      finsi
    finsi
    inserer(l, t)
  suivant
retourner joindre(l, "")

fonction TX_VERS_MARKDOWN(doc)
  locale l = {}
  locale compteur = 0
  pour chaque b dans doc.blocs
    faire cas
    cas b.genre = "p"
      locale t = TX_MD_RUNS(doc, b)
      locale st = b.style ou "Normal"
      faire cas
      cas st = "Titre" ou st = "Titre 1"
        t = "# " + t
      cas st = "Titre 2" ou st = "Sous-titre"
        t = "## " + t
      cas st = "Titre 3"
        t = "### " + t
      cas st = "Citation"
        t = "> " + t
      cas st = "Code"
        t = "    " + t
      fincas
      si b.liste <> nul
        locale ind = REPETER("  ", (b.liste.niveau ou 1) - 1)
        si b.liste.type = "num"
          compteur += 1
          t = ind + compteur + ". " + t
        sinon
          t = ind + "- " + t
        finsi
      sinon
        compteur = 0
      finsi
      inserer(l, t)
      si b.liste = nul
        inserer(l, "")
      finsi
    cas b.genre = "tableau"
      locale premier = vrai
      pour chaque r dans b.cellules
        inserer(l, "| " + joindre(r, " | ") + " |")
        si premier
          inserer(l, "|" + REPETER(" --- |", #r))
          premier = faux
        finsi
      suivant
      inserer(l, "")
    cas b.genre = "filet"
      inserer(l, "---")
      inserer(l, "")
    cas b.genre = "image"
      inserer(l, "![" + (b.nom ou "image") + "](" + (b.fichier ou "") + ")")
      inserer(l, "")
    fincas
  suivant
  si #doc.notes > 0
    pour i = 1 a #doc.notes
      inserer(l, "[^" + i + "]: " + TX_TEXTE_PARA(doc, doc.notes[i]))
    suivant
  finsi
retourner joindre(l, car(10))

fonction TX_HTML_RUNS(doc, p)
  locale l = {}
  pour chaque r dans p.runs
    locale t = XESC(sisinon(r.champ <> nul, TX_TEXTE_CHAMP(doc, r, nul), r.t))
    si r.note <> nul
      t = "<sup>" + r.note + "</sup>"
    sinon
      locale st = {}
      si r.police <> nul
        inserer(st, "font-family:'" + r.police + "'")
      finsi
      si r.taille <> nul
        inserer(st, "font-size:" + r.taille + "pt")
      finsi
      si r.coul <> nul
        inserer(st, "color:" + r.coul)
      finsi
      si r.fond <> nul
        inserer(st, "background:" + r.fond)
      finsi
      si #st > 0
        t = "<span style=\"" + joindre(st, ";") + "\">" + t + "</span>"
      finsi
      si r.g
        t = "<b>" + t + "</b>"
      finsi
      si r.i
        t = "<i>" + t + "</i>"
      finsi
      si r.s
        t = "<u>" + t + "</u>"
      finsi
      si r.b
        t = "<s>" + t + "</s>"
      finsi
      si r.pos = "sup"
        t = "<sup>" + t + "</sup>"
      sinonsi r.pos = "sub"
        t = "<sub>" + t + "</sub>"
      finsi
      si r.lien <> nul et r.lien <> faux
        t = "<a href=\"" + XESC(r.lien) + "\">" + t + "</a>"
      finsi
    finsi
    inserer(l, t)
  suivant
retourner joindre(l, "")

fonction TX_VERS_HTML(doc)
  locale l = {"<!DOCTYPE html>", "<html lang=\"fr\"><head><meta charset=\"utf-8\"><title>" + XESC(sisinon(doc.props.titre <> "", doc.props.titre, doc.titre)) + "</title>", "<style>body{font-family:Lora,Georgia,serif;max-width:46em;margin:2em auto;line-height:1.4}h1,h2,h3{font-family:Poppins,sans-serif}table{border-collapse:collapse}td,th{border:1px solid #999;padding:3px 6px}pre{background:#f2f2f2}</style></head><body>"}
  locale liste_ouverte = nul
  pour chaque b dans doc.blocs
    locale lt = nul
    si b.genre = "p" et b.liste <> nul
      lt = sisinon(b.liste.type = "num", "ol", "ul")
    finsi
    si liste_ouverte <> nul et lt <> liste_ouverte
      inserer(l, "</" + liste_ouverte + ">")
      liste_ouverte = nul
    finsi
    si lt <> nul et liste_ouverte = nul
      inserer(l, "<" + lt + ">")
      liste_ouverte = lt
    finsi
    faire cas
    cas b.genre = "p"
      locale balise = "p"
      locale st = b.style ou "Normal"
      faire cas
      cas st = "Titre" ou st = "Titre 1"
        balise = "h1"
      cas st = "Titre 2" ou st = "Sous-titre"
        balise = "h2"
      cas st = "Titre 3"
        balise = "h3"
      cas st = "Citation"
        balise = "blockquote"
      cas st = "Code"
        balise = "pre"
      fincas
      si lt <> nul
        balise = "li"
      finsi
      locale al = TX_PAR(b, "al")
      locale css = sisinon(al = "c", " style=\"text-align:center\"", sisinon(al = "d", " style=\"text-align:right\"", sisinon(al = "j", " style=\"text-align:justify\"", "")))
      inserer(l, "<" + balise + css + ">" + TX_HTML_RUNS(doc, b) + "</" + balise + ">")
    cas b.genre = "tableau"
      inserer(l, "<table>")
      pour r = 1 a #b.cellules
        locale cel = sisinon(r = 1 et b.entete, "th", "td")
        locale x = {}
        pour chaque c dans b.cellules[r]
          inserer(x, "<" + cel + ">" + XESC(c) + "</" + cel + ">")
        suivant
        inserer(l, "<tr>" + joindre(x, "") + "</tr>")
      suivant
      inserer(l, "</table>")
    cas b.genre = "filet"
      inserer(l, "<hr>")
    cas b.genre = "saut"
      inserer(l, "<div style=\"page-break-after:always\"></div>")
    cas b.genre = "image"
      inserer(l, "<p><img src=\"" + XESC(b.nom ou "") + "\" alt=\"\"></p>")
    fincas
  suivant
  si liste_ouverte <> nul
    inserer(l, "</" + liste_ouverte + ">")
  finsi
  si #doc.notes > 0
    inserer(l, "<hr><ol>")
    pour chaque n dans doc.notes
      inserer(l, "<li>" + TX_HTML_RUNS(doc, n) + "</li>")
    suivant
    inserer(l, "</ol>")
  finsi
  inserer(l, "</body></html>")
retourner joindre(l, car(10))

&& ------------------------------------------------------------------ PDF, impression, aperçu

fonction TX_PAGES_SVG(doc)
  locale ancien_m = TXS.marques, ancien_r = TXS.reperes
  TXS.marques = faux
  TXS.reperes = faux
  TX_PAGINER(doc)
  locale pages = {}
  pour k = 1 a #doc.pages
    inserer(pages, "<svg xmlns='http://www.w3.org/2000/svg' width='" + F2(doc.geo.W) + "' height='" + F2(doc.geo.H) + "' viewBox='0 0 " + F2(doc.geo.W) + " " + F2(doc.geo.H) + "'>" + TX_SVG_PAGE(doc, k, faux) + "</svg>")
  suivant
  TXS.marques = ancien_m
  TXS.reperes = ancien_r
retourner pages

procedure TX_PDF(doc, chemin)
  TX_PAGINER(doc)
  locale signets = {}
  pour k = 1 a #doc.pages
    pour chaque it dans doc.pages[k].items
      si it.genre = "ligne" et it.li = 1
        locale bl = doc.blocs[it.b]
        locale st = bl.style ou ""
        si commencepar(st, "Titre")
          inserer(signets, {titre = TX_TEXTE_PARA(doc, bl), page = k, niveau = sisinon(st = "Titre 2", 2, sisinon(st = "Titre 3", 3, 1))})
        finsi
      finsi
    suivant
  suivant
  locale pages = TX_PAGES_SVG(doc)
  pub.pdfsvg(chemin, pages, {titre = sisinon(doc.props.titre <> "", doc.props.titre, doc.titre), auteur = doc.props.auteur, signets = signets, qualite = "standard"})
retourner

procedure TX_CMD_IMPRIMER(ev)
  && impression : PDF fidèle ouvert dans le lecteur du système (qui imprime)
  locale c = fichier.joindre(fichier.dossiertemp(), "popcorn-impression-" + SANS_EXTENSION(TXS.doc.titre) + ".pdf")
  TX_PDF(TXS.doc, c)
  STATUT("PDF d'impression prêt : " + c)
  OUVRIR_EXTERNE(c)
retourner

procedure TX_CMD_APERCU(ev)
  locale doc = TXS.doc
  locale pages = TX_PAGES_SVG(doc)
  locale f = ui.fenetre{titre = "Aperçu avant impression — " + doc.titre + " (" + PLURIEL(#pages, "page") + ")", largeur = 980, hauteur = 760, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  locale r = f:ajouter(ui.rangee())
  r.ancrage = "haut"
  r.marge = 4
  ICONE(r, "imprimer", "Imprimer", "Imprimer (PDF)", @TX_CMD_IMPRIMER)
  ICONE(r, "pdf", "PDF", "Exporter en PDF", @TX_CMD_EXPORTER)
  locale e = r:ajouter(ui.etiquette("  " + doc.page.format + sisinon(doc.page.paysage, " paysage", " portrait") + " · " + PLURIEL(#pages, "page") + " · molette : défiler, Cmd+molette : zoom"))
  e.couleur = "#94A3B8"
  locale t = f:ajouter(ui.toile{mode = "galerie"})
  t.ancrage = "centre"
  t:chargerpages(pages, {colonnes = sisinon(#pages > 1, 2, 1), ecart = 24})
retourner

&& ------------------------------------------------------------------ boîtes de dialogue : caractères

procedure TX_DLG_POLICE(ev)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale bd = SEL_BORNES(TXS.sel)
  locale r = sisinon(SEL_VIDE(TXS.sel), TX_STYLE_FRAPPE(), P_PROPS_A(TXS.doc.blocs[bd.d.b], bd.d.o + 1))
  locale b0 = TXS.doc.blocs[bd.d.b]
  locale pos_ = TX_CAR(b0, r, "pos")
  FORMULAIRE("Police", { ;
    {cle = "police", libelle = "Police", genre = "combo", choix = POLICES(), valeur = TX_CAR(b0, r, "police")}, ;
    {cle = "taille", libelle = "Taille (pt)", genre = "combo", choix = TAILLES(), valeur = "" + TX_CAR(b0, r, "taille")}, ;
    {cle = "g", libelle = "Gras", genre = "case", valeur = TX_CAR(b0, r, "g") = vrai}, ;
    {cle = "i", libelle = "Italique", genre = "case", valeur = TX_CAR(b0, r, "i") = vrai}, ;
    {cle = "s", libelle = "Souligné", genre = "case", valeur = TX_CAR(b0, r, "s") = vrai}, ;
    {cle = "b", libelle = "Barré", genre = "case", valeur = TX_CAR(b0, r, "b") = vrai}, ;
    {cle = "maj", libelle = "Majuscules", genre = "case", valeur = TX_CAR(b0, r, "maj") = vrai}, ;
    {cle = "pos", libelle = "Position", genre = "radio", choix = {"Normale", "Exposant", "Indice"}, valeur = sisinon(pos_ = "sup", 2, sisinon(pos_ = "sub", 3, 1))}, ;
    {cle = "coul", libelle = "Couleur du texte", genre = "couleur", valeur = TX_CAR(b0, r, "coul") ou "#000000"}, ;
    {cle = "fond", libelle = "Surlignage", genre = "combo", choix = {"Aucun", "Jaune", "Vert", "Bleu", "Rose", "Gris"}, valeur = "Aucun"}, ;
    {cle = "info", libelle = "Polices de la suite : Poppins (et ses graisses Light, Medium), Lora, DejaVu Sans Mono.", genre = "info"} ;
  }, @TX_DLG_POLICE_OK, 520, 520)
retourner

procedure TX_DLG_POLICE_OK(v)
  locale st = {POLICE = POLICE_VALIDE(v.police), TAILLE = NOMBRE_FR(v.taille) ou TAILLE_STANDARD(), G = sisinon(v.g, vrai, nul), I = sisinon(v.i, vrai, nul), S = sisinon(v.s, vrai, nul), B = sisinon(v.b, vrai, nul), MAJ = sisinon(v.maj, vrai, nul), POS = sisinon(v.pos = 2, "sup", sisinon(v.pos = 3, "sub", nul)), COUL = sisinon(v.coul = "#000000", nul, v.coul)}
  locale fonds = {Aucun = "-", Jaune = "#FFF200", Vert = "#B6F2A0", Bleu = "#A8D8FF", Rose = "#FFC0E0", Gris = "#D9D9D9"}
  locale f = fonds[majuscule(v.fond ou "Aucun")]
  si f <> nul et f <> "-"
    st.FOND = f
  finsi
  si SEL_VIDE(TXS.sel)
    TXS.frappe_style = st
    TX_UI_ETAT()
    retourner
  finsi
  TX_MEMO("format")
  locale bd = SEL_BORNES(TXS.sel)
  pour b = bd.d.b a bd.z.b
    locale bl = TXS.doc.blocs[b]
    si bl.genre = "p"
      locale a = sisinon(b = bd.d.b, bd.d.o, 0)
      locale z = sisinon(b = bd.z.b, bd.z.o, P_LONG(bl))
      pour chaque k dans {"POLICE", "TAILLE", "G", "I", "S", "B", "MAJ", "POS", "COUL"}
        P_APPLIQUER(bl, a, z, k, st[k])
      suivant
      si f <> nul et f <> "-"
        P_APPLIQUER(bl, a, z, "FOND", f)
      finsi
    finsi
  suivant
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ paragraphe, puces, bordures

procedure TX_DLG_PARAGRAPHE(ev)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale al = TX_PAR(bl, "al")
  FORMULAIRE("Paragraphe", { ;
    {cle = "al", libelle = "Alignement", genre = "radio", choix = {"Gauche", "Centré", "Droite", "Justifié"}, valeur = INDEX_DE({"g", "c", "d", "j"}, al)}, ;
    {cle = "rg", libelle = "Retrait gauche (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(TX_PAR(bl, "rg")), 2)}, ;
    {cle = "rd", libelle = "Retrait droit (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(TX_PAR(bl, "rd")), 2)}, ;
    {cle = "r1", libelle = "Première ligne (cm, négatif : suspendu)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(TX_PAR(bl, "r1")), 2)}, ;
    {cle = "av", libelle = "Espacement avant (pt)", genre = "nombre", valeur = TX_PAR(bl, "av")}, ;
    {cle = "ap", libelle = "Espacement après (pt)", genre = "nombre", valeur = TX_PAR(bl, "ap")}, ;
    {cle = "il", libelle = "Interligne", genre = "combo", choix = {"1", "1,15", "1,5", "2", "2,5", "3"}, valeur = FMT_NOMBRE(TX_PAR(bl, "il"))}, ;
    {cle = "ensemble", libelle = "Lignes solidaires", genre = "case", texte = "ne pas couper le paragraphe entre deux pages", valeur = bl.ensemble = vrai} ;
  }, @TX_DLG_PARAGRAPHE_OK, 560, 420)
retourner

procedure TX_DLG_PARAGRAPHE_OK(v)
  TX_MEMO("format")
  pour chaque p dans TX_PARAS_SELECTION()
    p.al = {"g", "c", "d", "j"}[v.al ou 1]
    p.rg = PT_DE_CM(v.rg)
    p.rd = PT_DE_CM(v.rd)
    p.r1 = PT_DE_CM(v.r1)
    p.av = v.av
    p.ap = v.ap
    p.il = NOMBRE_FR(v.il) ou 1.15
    p.ensemble = sisinon(v.ensemble, vrai, nul)
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_DLG_PUCES(ev)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale l = bl.liste
  locale formats = {"1.", "a)", "A.", "i.", "I."}
  FORMULAIRE("Puces et numérotation", { ;
    {cle = "type", libelle = "Liste", genre = "radio", choix = {"Aucune", "À puces", "Numérotée"}, valeur = sisinon(l = nul, 1, sisinon(l.type = "num", 3, 2))}, ;
    {cle = "puce", libelle = "Puce", genre = "combo", choix = {"• rond", "◦ cercle", "▪ carré", "– tiret", "► flèche", "✓ coche", "★ étoile", "◆ losange"}, valeur = "• rond"}, ;
    {cle = "format", libelle = "Numérotation", genre = "combo", choix = {"1. 2. 3.", "a) b) c)", "A. B. C.", "i. ii. iii.", "I. II. III."}, valeur = "1. 2. 3."}, ;
    {cle = "niveau", libelle = "Niveau (1 à 6)", genre = "nombre", valeur = sisinon(l = nul, 1, l.niveau ou 1)} ;
  }, @TX_DLG_PUCES_OK, 520, 300)
retourner

procedure TX_DLG_PUCES_OK(v)
  TX_MEMO("format")
  locale f = {"1", "a", "A", "i", "I"}[INDEX_DE({"1. 2. 3.", "a) b) c)", "A. B. C.", "i. ii. iii.", "I. II. III."}, v.format)]
  pour chaque p dans TX_PARAS_SELECTION()
    si v.type = 1
      p.liste = nul
    sinon
      p.liste = {type = sisinon(v.type = 3, "num", "puce"), niveau = BORNER(entier(v.niveau ou 1), 1, 6), puce = gauche(v.puce ou "•", 1), format = sisinon(f = "1", nul, f)}
    finsi
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_DLG_BORDURES(ev)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  FORMULAIRE("Bordures et trame", { ;
    {cle = "bord", libelle = "Bordure", genre = "case", texte = "encadrer le paragraphe", valeur = bl.bord = vrai}, ;
    {cle = "trame", libelle = "Trame de fond", genre = "combo", choix = {"Aucune", "Gris clair", "Jaune pâle", "Bleu pâle", "Vert pâle", "Rose pâle"}, valeur = "Aucune"} ;
  }, @TX_DLG_BORDURES_OK, 480, 200)
retourner

procedure TX_DLG_BORDURES_OK(v)
  locale t = {nul, "#F2F2F2", "#FFF8D6", "#E3F0FB", "#E6F5E0", "#FBE6EF"}[INDEX_DE({"Aucune", "Gris clair", "Jaune pâle", "Bleu pâle", "Vert pâle", "Rose pâle"}, v.trame)]
  TX_MEMO("format")
  pour chaque p dans TX_PARAS_SELECTION()
    p.bord = sisinon(v.bord, vrai, nul)
    p.trame = sisinon(t = nul, 0, t)
    p.v = TX_VERSION()
  suivant
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ styles

procedure TX_DLG_STYLES(ev)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  locale nom = sisinon(bl.genre = "p", bl.style ou "Normal", "Normal")
  locale st = TX_STYLES()[nom]
  FORMULAIRE("Modifier le style « " + nom + " »", { ;
    {cle = "info", libelle = "Le style s'applique à tous les paragraphes qui l'utilisent, dans tous les documents ouverts.", genre = "info"}, ;
    {cle = "police", libelle = "Police", genre = "combo", choix = POLICES(), valeur = st.car.police}, ;
    {cle = "taille", libelle = "Taille (pt)", genre = "combo", choix = TAILLES(), valeur = "" + st.car.taille}, ;
    {cle = "g", libelle = "Gras", genre = "case", valeur = st.car.g = vrai}, ;
    {cle = "i", libelle = "Italique", genre = "case", valeur = st.car.i = vrai}, ;
    {cle = "coul", libelle = "Couleur", genre = "couleur", valeur = st.car.coul ou "#000000"}, ;
    {cle = "al", libelle = "Alignement", genre = "radio", choix = {"Gauche", "Centré", "Droite", "Justifié"}, valeur = max(1, INDEX_DE({"g", "c", "d", "j"}, st.par.al ou "g"))}, ;
    {cle = "av", libelle = "Espacement avant (pt)", genre = "nombre", valeur = st.par.av ou 0}, ;
    {cle = "ap", libelle = "Espacement après (pt)", genre = "nombre", valeur = st.par.ap ou 0}, ;
    {cle = "il", libelle = "Interligne", genre = "combo", choix = {"1", "1,15", "1,5", "2"}, valeur = FMT_NOMBRE(st.par.il ou 1)} ;
  }, @TX_DLG_STYLES_OK, 560, 520, nom)
retourner

procedure TX_DLG_STYLES_OK(v)
  locale st = TX_STYLES()[v.contexte_]
  st.car.police = POLICE_VALIDE(v.police)
  st.car.taille = NOMBRE_FR(v.taille) ou 11
  st.car.g = sisinon(v.g, vrai, nul)
  st.car.i = sisinon(v.i, vrai, nul)
  st.car.coul = sisinon(v.coul = "#000000", nul, v.coul)
  st.par.al = {"g", "c", "d", "j"}[v.al ou 1]
  st.par.av = v.av
  st.par.ap = v.ap
  st.par.il = NOMBRE_FR(v.il) ou 1
  TXS.version_styles = (TXS.version_styles ou 0) + 1
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_STYLE_DEPUIS_SELECTION(ev)
  && nouveau style d'après le paragraphe et les caractères au curseur
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale nom = ui.demander("Nom du nouveau style :", "Mon style")
  fen:premierplan()
  si nom = nul ou rogner(nom) = ""
    retourner
  finsi
  locale r = TX_STYLE_FRAPPE()
  locale car_ = {}
  pour chaque k dans {"police", "taille", "g", "i", "coul"}
    car_[majuscule(k)] = TX_CAR(bl, r, k)
  suivant
  locale par = {}
  pour chaque k dans {"al", "av", "ap", "il", "rg", "rd", "r1"}
    par[majuscule(k)] = TX_PAR(bl, k)
  suivant
  TX_STYLES()[nom] = {car = car_, par = par, suivant = "Normal"}
  si INDEX_DE(TXS.ordre_styles, nom) = 0
    inserer(TXS.ordre_styles, nom)
    TXW.style:ajouter(nom)
  finsi
  bl.style = nom
  bl.v = TX_VERSION()
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ mise en page

procedure TX_DLG_MISE_EN_PAGE(ev)
  locale pg = TXS.doc.page
  locale noms = {}
  pour chaque f dans TX_FORMATS_PAGE()
    inserer(noms, f[1])
  suivant
  FORMULAIRE("Mise en page", { ;
    {cle = "format", libelle = "Format du papier", genre = "combo", choix = noms, valeur = pg.format}, ;
    {cle = "paysage", libelle = "Orientation", genre = "radio", choix = {"Portrait", "Paysage"}, valeur = sisinon(pg.paysage, 2, 1)}, ;
    {cle = "haut", libelle = "Marge du haut (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.marges.haut), 2)}, ;
    {cle = "bas", libelle = "Marge du bas (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.marges.bas), 2)}, ;
    {cle = "gauche", libelle = "Marge de gauche (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.marges.gauche), 2)}, ;
    {cle = "droite", libelle = "Marge de droite (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.marges.droite), 2)}, ;
    {cle = "colonnes", libelle = "Colonnes", genre = "combo", choix = {"1", "2", "3", "4"}, valeur = "" + (pg.colonnes ou 1)}, ;
    {cle = "ecart", libelle = "Espace entre colonnes (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.ecart ou 21.26), 2)}, ;
    {cle = "numero", libelle = "Numéro de la première page", genre = "nombre", valeur = pg.numero_debut ou 1}, ;
    {cle = "dent", libelle = "En-tête : distance au bord (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.dist_entete ou 28), 2)}, ;
    {cle = "dpied", libelle = "Pied de page : distance au bord (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(pg.dist_pied ou 28), 2)} ;
  }, @TX_DLG_MISE_EN_PAGE_OK, 560, 560)
retourner

procedure TX_DLG_MISE_EN_PAGE_OK(v)
  TXS.doc.page_v = TX_VERSION()
  locale pg = TXS.doc.page
  TX_MEMO("page")
  pour chaque f dans TX_FORMATS_PAGE()
    si f[1] = v.format
      pg.format = f[1]
      pg.largeur = f[2]
      pg.hauteur = f[3]
    finsi
  suivant
  pg.paysage = v.paysage = 2
  pg.marges.haut = PT_DE_CM(v.haut)
  pg.marges.bas = PT_DE_CM(v.bas)
  pg.marges.gauche = PT_DE_CM(v.gauche)
  pg.marges.droite = PT_DE_CM(v.droite)
  pg.colonnes = BORNER(entier(NOMBRE_FR(v.colonnes) ou 1), 1, 4)
  pg.ecart = PT_DE_CM(v.ecart)
  pg.numero_debut = entier(v.numero ou 1)
  pg.dist_entete = PT_DE_CM(v.dent)
  pg.dist_pied = PT_DE_CM(v.dpied)
  TX_INVALIDER(TXS.doc)
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_INVALIDER(doc)
  pour chaque b dans doc.blocs
    b.v = TX_VERSION()
  suivant
retourner

&& ------------------------------------------------------------------ en-tête et pied de page

fonction TX_PARA_MODELE(texte, al)
  && texte avec des champs [page] [pages] [date] [heure] [titre] [fichier] [auteur]
  locale p = {genre = "p", style = "En-tête", runs = {}, al = al}
  locale reste = texte
  tantque reste <> ""
    locale i = position("[", reste)
    && le premier crochet qui ouvre un champ connu
    locale trouve = faux
    tantque i > 0 et non trouve
      locale f = position("]", souschaine(reste, i))
      si f > 0
        locale nom = souschaine(reste, i + 1, f - 2)
        si INDEX_DE({"page", "pages", "date", "datelongue", "heure", "titre", "fichier", "auteur"}, nom) > 0
          si i > 1
            inserer(p.runs, {t = gauche(reste, i - 1)})
          finsi
          inserer(p.runs, {t = "¤", champ = nom})
          reste = souschaine(reste, i + f)
          trouve = vrai
        finsi
      finsi
      si non trouve
        locale j = position("[", souschaine(reste, i + 1))
        i = sisinon(j > 0, i + j, 0)
      finsi
    fintantque
    si non trouve
      inserer(p.runs, {t = reste})
      sortir
    finsi
  fintantque
  si #p.runs = 0
    p.runs = {{t = ""}}
  finsi
retourner p

fonction TX_MODELE_DE_PARA(p)
  si p = nul
    retourner ""
  finsi
  locale l = {}
  pour chaque r dans p.runs
    inserer(l, sisinon(r.champ <> nul, "[" + r.champ + "]", r.t))
  suivant
retourner joindre(l, "")

procedure TX_DLG_ENTETE(ev)
  locale pg = TXS.doc.page
  FORMULAIRE("En-tête et pied de page", { ;
    {cle = "info", libelle = "Champs : [page] [pages] [date] [datelongue] [heure] [titre] [fichier] [auteur]", genre = "info"}, ;
    {cle = "entete", libelle = "En-tête", genre = "texte", valeur = TX_MODELE_DE_PARA(pg.entete), aide = "ex. : [titre] — [date]"}, ;
    {cle = "alent", libelle = "Alignement de l'en-tête", genre = "radio", choix = {"Gauche", "Centré", "Droite"}, valeur = max(1, INDEX_DE({"g", "c", "d"}, sisinon(pg.entete = nul, "c", pg.entete.al ou "c")))}, ;
    {cle = "pied", libelle = "Pied de page", genre = "texte", valeur = TX_MODELE_DE_PARA(pg.pied), aide = "ex. : Page [page] sur [pages]"}, ;
    {cle = "alpied", libelle = "Alignement du pied", genre = "radio", choix = {"Gauche", "Centré", "Droite"}, valeur = max(1, INDEX_DE({"g", "c", "d"}, sisinon(pg.pied = nul, "c", pg.pied.al ou "c")))}, ;
    {cle = "premiere", libelle = "Première page", genre = "case", texte = "sans en-tête ni pied", valeur = pg.premiere_differente = vrai} ;
  }, @TX_DLG_ENTETE_OK, 600, 340)
retourner

procedure TX_DLG_ENTETE_OK(v)
  TXS.doc.page_v = TX_VERSION()
  locale pg = TXS.doc.page
  TX_MEMO("page")
  pg.entete = sisinon(rogner(v.entete ou "") = "", nul, TX_PARA_MODELE(v.entete, {"g", "c", "d"}[v.alent ou 2]))
  pg.pied = sisinon(rogner(v.pied ou "") = "", nul, TX_PARA_MODELE(v.pied, {"g", "c", "d"}[v.alpied ou 2]))
  pg.premiere_differente = v.premiere
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_NUMEROTER(ev)
  TXS.doc.page_v = TX_VERSION()
  && Insertion > Numéros de page : pied « Page n sur N » centré
  TX_MEMO("page")
  TXS.doc.page.pied = TX_PARA_MODELE("Page [page] sur [pages]", "c")
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ propriétés, statistiques

procedure TX_DLG_PROPRIETES(ev)
  locale p = TXS.doc.props
  FORMULAIRE("Propriétés du document", { ;
    {cle = "titre", libelle = "Titre", genre = "texte", valeur = p.titre}, ;
    {cle = "sujet", libelle = "Sujet", genre = "texte", valeur = p.sujet}, ;
    {cle = "auteur", libelle = "Auteur", genre = "texte", valeur = p.auteur}, ;
    {cle = "motscles", libelle = "Mots-clés", genre = "texte", valeur = p.motscles}, ;
    {cle = "commentaires", libelle = "Commentaires", genre = "multiligne", valeur = p.commentaires} ;
  }, @TX_DLG_PROPRIETES_OK, 560, 380)
retourner

procedure TX_DLG_PROPRIETES_OK(v)
  TXS.doc.page_v = TX_VERSION()
  locale p = TXS.doc.props
  p.titre = v.titre
  p.sujet = v.sujet
  p.auteur = v.auteur
  p.motscles = v.motscles
  p.commentaires = v.commentaires
  TXS.doc.modifie = vrai
  TX_UI_ETAT()
retourner

procedure TX_CMD_STATISTIQUES(ev)
  locale doc = TXS.doc
  locale mots = 0, cars = 0, sans = 0, paras = 0, lignes = 0
  pour chaque b dans doc.blocs
    si b.genre = "p"
      locale t = TX_TEXTE_PARA(doc, b)
      si rogner(t) <> ""
        paras += 1
      finsi
      cars += #t
      sans += #remplacertexte(remplacertexte(t, " ", ""), car(9), "")
      pour chaque m dans decouper(t, " ")
        si rogner(m) <> ""
          mots += 1
        finsi
      suivant
    finsi
  suivant
  pour chaque pg dans doc.pages
    pour chaque it dans pg.items
      si it.genre = "ligne"
        lignes += 1
      finsi
    suivant
  suivant
  locale sel = ""
  si non SEL_VIDE(TXS.sel)
    locale bd = SEL_BORNES(TXS.sel)
    locale n = 0
    pour b = bd.d.b a bd.z.b
      si doc.blocs[b].genre = "p"
        locale t = P_TXT(doc.blocs[b])
        locale a = sisinon(b = bd.d.b, bd.d.o, 0)
        locale z = sisinon(b = bd.z.b, bd.z.o, #t)
        pour chaque m dans decouper(souschaine(t, a + 1, z - a), " ")
          si rogner(m) <> ""
            n += 1
          finsi
        suivant
      finsi
    suivant
    sel = "| Mots sélectionnés | " + n + " |" + car(10)
  finsi
  FENETRE_MARKDOWN("Statistiques — " + doc.titre, "## Statistiques" + car(10) + car(10) + "| | |" + car(10) + "|---|--:|" + car(10) + ;
    "| Pages | " + #doc.pages + " |" + car(10) + "| Mots | " + mots + " |" + car(10) + sel + ;
    "| Caractères (espaces compris) | " + cars + " |" + car(10) + "| Caractères (sans espaces) | " + sans + " |" + car(10) + ;
    "| Paragraphes | " + paras + " |" + car(10) + "| Lignes | " + lignes + " |" + car(10) + ;
    "| Notes de bas de page | " + #doc.notes + " |" + car(10), 460, 380)
retourner

&& ------------------------------------------------------------------ rechercher, remplacer, atteindre

procedure TX_CMD_RECHERCHER(ev)
  TX_RECHERCHE(faux)
retourner

procedure TX_CMD_REMPLACER(ev)
  TX_RECHERCHE(vrai)
retourner

procedure TX_RECHERCHE(remplacer_)
  locale r = ui.rechercher{texte = TXS.derniere_recherche ou "", remplacement = TXS.dernier_remplacement ou "", remplacer = remplacer_, casse = TXS.casse = vrai, motentier = TXS.motentier = vrai}
  fen:premierplan()
  TXW.toile:focus()
  si r = nul ou (r.texte ou "") = ""
    retourner
  finsi
  TXS.derniere_recherche = r.texte
  TXS.dernier_remplacement = r.remplacement
  TXS.casse = r.casse
  TXS.motentier = r.motentier
  faire cas
  cas r.action = "toutremplacer"
    locale n = TX_TOUT_REMPLACER(r.texte, r.remplacement ou "", r.casse, r.motentier)
    STATUT(PLURIEL(n, "remplacement") + " effectué" + sisinon(n > 1, "s", "") + ".")
  cas r.action = "remplacer"
    si non SEL_VIDE(TXS.sel)
      TX_MEMO("remplacer")
      TX_INSERER_TEXTE(r.remplacement ou "")
    finsi
    TX_TROUVER_SUIVANT(r.texte, r.casse, r.motentier, faux)
    TX_RAFRAICHIR(vrai)
  autrement
    TX_TROUVER_SUIVANT(r.texte, r.casse, r.motentier, r.arriere = vrai)
  fincas
retourner

procedure TX_CMD_SUIVANT(ev)
  si TXS.derniere_recherche <> nul
    TX_TROUVER_SUIVANT(TXS.derniere_recherche, TXS.casse, TXS.motentier, faux)
  finsi
retourner

fonction TX_CHERCHER_DANS(t, motif, depart, casse, motentier)
  && position (0 = absent) de motif dans t à partir de depart (1-based)
  locale tt = sisinon(casse, t, minuscule(t))
  locale mm = sisinon(casse, motif, minuscule(motif))
  locale k = depart
  tantque k <= #tt
    locale p = position(mm, souschaine(tt, k))
    si p = 0
      retourner 0
    finsi
    locale o = k + p - 1
    si non motentier
      retourner o
    finsi
    locale av = souschaine(tt, o - 1, 1)
    locale ap = souschaine(tt, o + #mm, 1)
    si (o = 1 ou non EST_LETTRE(av)) et (ap = "" ou non EST_LETTRE(ap))
      retourner o
    finsi
    k = o + 1
  fintantque
retourner 0

procedure TX_TROUVER_SUIVANT(motif, casse, motentier, arriere)
  locale doc = TXS.doc
  locale n = #doc.blocs
  locale bd = SEL_BORNES(TXS.sel)
  si arriere
    pour k = 0 a n
      locale b = ((bd.d.b - 1 - k) % n + n) % n + 1
      si doc.blocs[b].genre = "p"
        locale t = P_TXT(doc.blocs[b])
        locale limite = sisinon(k = 0, bd.d.o, #t)
        locale dernier = 0
        locale o = TX_CHERCHER_DANS(t, motif, 1, casse, motentier)
        tantque o > 0 et o - 1 + #motif <= limite
          dernier = o
          o = TX_CHERCHER_DANS(t, motif, o + 1, casse, motentier)
        fintantque
        si dernier > 0
          TXS.sel = {a = POS(b, dernier - 1), c = POS(b, dernier - 1 + #motif)}
          TX_RAFRAICHIR(faux)
          retourner
        finsi
      finsi
    suivant
  sinon
    pour k = 0 a n
      locale b = (bd.z.b - 1 + k) % n + 1
      si doc.blocs[b].genre = "p"
        locale t = P_TXT(doc.blocs[b])
        locale depart = sisinon(k = 0, bd.z.o + 1, 1)
        locale o = TX_CHERCHER_DANS(t, motif, depart, casse, motentier)
        si o > 0
          TXS.sel = {a = POS(b, o - 1), c = POS(b, o - 1 + #motif)}
          TX_RAFRAICHIR(faux)
          retourner
        finsi
      finsi
    suivant
  finsi
  STATUT("« " + motif + " » introuvable.")
retourner

fonction TX_TOUT_REMPLACER(motif, rempl, casse, motentier)
  locale doc = TXS.doc
  TX_MEMO("remplacer")
  locale n = 0
  pour b = 1 a #doc.blocs
    locale bl = doc.blocs[b]
    si bl.genre = "p"
      locale o = TX_CHERCHER_DANS(P_TXT(bl), motif, 1, casse, motentier)
      tantque o > 0
        locale props = PROPS_SANS_TEXTE(P_PROPS_A(bl, o))
        P_SUPPRIMER(bl, o - 1, o - 1 + #motif)
        P_INSERER(bl, o - 1, rempl, props)
        n += 1
        o = TX_CHERCHER_DANS(P_TXT(bl), motif, o + #rempl, casse, motentier)
      fintantque
    finsi
  suivant
  TXS.sel = {a = POS(1, 0), c = POS(1, 0)}
  TX_RAFRAICHIR(n > 0)
retourner n

procedure TX_CMD_ATTEINDRE(ev)
  locale r = ui.demander("Aller à la page (1 à " + #TXS.doc.pages + ") :", "1")
  fen:premierplan()
  locale k = NOMBRE_FR(r)
  si k = nul
    retourner
  finsi
  k = BORNER(entier(k), 1, #TXS.doc.pages)
  pour chaque it dans TXS.doc.pages[k].items
    si it.genre = "ligne"
      TX_DEPLACER(POS(it.b, it.l.o0), faux)
      sortir
    finsi
  suivant
  TXS.vue.defil = TX_HAUT_PAGE(k) - 10
  TX_AFFICHER()
  TX_UI_ETAT()
  TXW.toile:focus()
retourner

&& ------------------------------------------------------------------ insertions

procedure TX_INSERER_BLOC(bloc)
  && insère un bloc (tableau, image, filet, saut) après le paragraphe courant (coupé au curseur)
  locale doc = TXS.doc
  TX_MEMO("insertion")
  TX_SUPPRIMER_SELECTION()
  locale c = TXS.sel.c
  locale bl = doc.blocs[c.b]
  locale ou_ = c.b + 1
  si bl.genre = "p" et c.o = 0 et P_LONG(bl) > 0
    ou_ = c.b
  sinonsi bl.genre = "p" et c.o > 0 et c.o < P_LONG(bl)
    TX_SCINDER()
    ou_ = TXS.sel.c.b
  finsi
  inserer(doc.blocs, bloc, ou_)
  si ou_ = #doc.blocs ou doc.blocs[ou_ + 1].genre <> "p"
    inserer(doc.blocs, TX_PARA("Normal", ""), ou_ + 1)
  finsi
  TXS.sel = {a = POS(ou_ + 1, 0), c = POS(ou_ + 1, 0)}
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_SAUT_PAGE(ev)
  TX_INSERER_BLOC({genre = "saut"})
retourner

procedure TX_CMD_FILET(ev)
  TX_INSERER_BLOC({genre = "filet"})
retourner

procedure TX_INSERER_CHAMP(nom)
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  TX_MEMO("insertion")
  TX_SUPPRIMER_SELECTION()
  locale props = COPIE(TX_STYLE_FRAPPE())
  props.CHAMP = nom
  P_INSERER(bl, TXS.sel.c.o, "¤", props)
  locale np = POS(TXS.sel.c.b, TXS.sel.c.o + 1)
  TXS.sel = {a = np, c = np}
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_CHAMP_PAGE(ev)
  TX_INSERER_CHAMP("page")
retourner
procedure TX_CMD_CHAMP_PAGES(ev)
  TX_INSERER_CHAMP("pages")
retourner
procedure TX_CMD_CHAMP_FICHIER(ev)
  TX_INSERER_CHAMP("fichier")
retourner

procedure TX_CMD_DATE_HEURE(ev)
  locale a = AUJOURDHUI()
  FORMULAIRE("Date et heure", { ;
    {cle = "format", libelle = "Format", genre = "combo", choix = {DATE_FR(a), DATE_LONGUE(a), ISO_DATE(a), gauche(heure(), 5), DATE_FR(a) + " " + gauche(heure(), 5)}, valeur = DATE_FR(a)}, ;
    {cle = "auto", libelle = "Mise à jour", genre = "case", texte = "actualiser à chaque affichage et impression (champ)", valeur = faux} ;
  }, @TX_CMD_DATE_HEURE_OK, 520, 200)
retourner

procedure TX_CMD_DATE_HEURE_OK(v)
  locale a = AUJOURDHUI()
  si v.auto
    locale i = INDEX_DE({DATE_FR(a), DATE_LONGUE(a), ISO_DATE(a), gauche(heure(), 5)}, v.format)
    TX_INSERER_CHAMP({"date", "datelongue", "date", "heure"}[max(1, i)])
  sinon
    TX_MEMO("insertion")
    TX_INSERER_TEXTE(v.format)
    TX_RAFRAICHIR(vrai)
  finsi
retourner

procedure TX_CMD_CARACTERES(ev)
  && espaces insécables écrites car(160) (insécable) et car(8239) (fine insécable) : un éditeur
  && peut changer le caractère lui-même en espace ordinaire sans que cela se voie
  locale l = {{"«" + car(160) + car(160) + "»", "guillemets français (avec espaces insécables)"}, {"—", "tiret cadratin"}, {"–", "tiret demi-cadratin"}, {"…", "points de suspension"}, ;
    {car(160), "espace insécable"}, {car(8239), "espace fine insécable"}, {"’", "apostrophe typographique"}, {"€", "euro"}, {"£", "livre"}, {"$", "dollar"}, {"¥", "yen"}, ;
    {"©", "copyright"}, {"®", "marque déposée"}, {"™", "marque"}, {"§", "paragraphe"}, {"¶", "pied-de-mouche"}, {"†", "croix"}, {"‰", "pour mille"}, ;
    {"°", "degré"}, {"±", "plus ou moins"}, {"×", "multiplié"}, {"÷", "divisé"}, {"≈", "environ"}, {"≠", "différent"}, {"≤", "inférieur ou égal"}, {"≥", "supérieur ou égal"}, ;
    {"∞", "infini"}, {"√", "racine"}, {"π", "pi"}, {"µ", "micro"}, {"½", "un demi"}, {"¼", "un quart"}, {"¾", "trois quarts"}, {"²", "exposant 2"}, {"³", "exposant 3"}, ;
    {"→", "flèche droite"}, {"←", "flèche gauche"}, {"↑", "flèche haut"}, {"↓", "flèche bas"}, {"⇒", "implique"}, {"•", "puce"}, {"✓", "coche"}, {"✗", "croix"}, ;
    {"★", "étoile"}, {"☎", "téléphone"}, {"✉", "enveloppe"}, {"♥", "cœur"}, {"Œ", "e dans l'o majuscule"}, {"œ", "e dans l'o"}, {"Æ", "AE majuscule"}, {"æ", "ae"}, ;
    {"É", "E accent aigu majuscule"}, {"È", "E accent grave majuscule"}, {"À", "A accent grave majuscule"}, {"Ç", "C cédille majuscule"}, {"Ê", "E circonflexe majuscule"}, ;
    {"ß", "eszett"}, {"ñ", "n tilde"}, {"α", "alpha"}, {"β", "bêta"}, {"Δ", "delta"}, {"Ω", "oméga"}}
  locale items = {}
  pour chaque c dans l
    inserer(items, {libelle = c[1], detail = c[2], valeur = c[1]})
  suivant
  QUICKPICK("Caractères spéciaux", items, @TX_CMD_CARACTERES_OK)
retourner

procedure TX_CMD_CARACTERES_OK(c)
  TX_MEMO("insertion")
  si c = "«" + car(160) + car(160) + "»"
    TX_INSERER_TEXTE("«" + car(160))
    locale p = TXS.sel.c
    TX_INSERER_TEXTE(car(160) + "»")
    TXS.sel = {a = p, c = p}
  sinon
    TX_INSERER_TEXTE(c)
  finsi
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_NOTE(ev)
  locale doc = TXS.doc
  locale bl = doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale t = ui.demander("Texte de la note de bas de page :", "")
  fen:premierplan()
  si t = nul ou rogner(t) = ""
    TXW.toile:focus()
    retourner
  finsi
  TX_MEMO("insertion")
  TX_SUPPRIMER_SELECTION()
  inserer(doc.notes, TX_PARA("Note de bas de page", t))
  P_INSERER(bl, TXS.sel.c.o, "¹", {NOTE = #doc.notes})
  locale np = POS(TXS.sel.c.b, TXS.sel.c.o + 1)
  TXS.sel = {a = np, c = np}
  TX_RAFRAICHIR(vrai)
  TXW.toile:focus()
retourner

procedure TX_CMD_LIEN(ev)
  locale doc = TXS.doc
  locale bl = doc.blocs[TXS.sel.c.b]
  si bl.genre <> "p"
    retourner
  finsi
  locale texte_sel = ""
  si non SEL_VIDE(TXS.sel) et TXS.sel.a.b = TXS.sel.c.b
    locale bd = SEL_BORNES(TXS.sel)
    texte_sel = souschaine(P_TXT(bl), bd.d.o + 1, bd.z.o - bd.d.o)
  finsi
  FORMULAIRE("Lien hypertexte", { ;
    {cle = "texte", libelle = "Texte affiché", genre = "texte", valeur = texte_sel}, ;
    {cle = "url", libelle = "Adresse", genre = "texte", valeur = "https://", aide = "https://… ou mailto:…"} ;
  }, @TX_CMD_LIEN_OK, 560, 190)
retourner

procedure TX_CMD_LIEN_OK(v)
  si rogner(v.url ou "") = "" ou v.url = "https://"
    retourner
  finsi
  TX_MEMO("insertion")
  locale t = sisinon(rogner(v.texte ou "") = "", v.url, v.texte)
  TX_SUPPRIMER_SELECTION()
  locale bl = TXS.doc.blocs[TXS.sel.c.b]
  locale props = COPIE(TX_STYLE_FRAPPE())
  props.LIEN = v.url
  P_INSERER(bl, TXS.sel.c.o, t, props)
  locale np = POS(TXS.sel.c.b, TXS.sel.c.o + #t)
  TXS.sel = {a = np, c = np}
  TX_RAFRAICHIR(vrai)
retourner

procedure TX_CMD_IMAGE(ev)
  locale f = ui.ouvrirfichier{titre = "Image à insérer", filtre = "Images|*.png;*.jpg;*.jpeg"}
  fen:premierplan()
  si f = nul
    TXW.toile:focus()
    retourner
  finsi
  locale d = pub.tailleimage(f)
  locale w = 200, h = 150
  si d <> nul
    w = (d.largeur ou 200) * 0.75
    h = (d.hauteur ou 150) * 0.75
  finsi
  locale lc = TXS.doc.geo.lc
  si w > lc
    h = h * lc / w
    w = lc
  finsi
  TX_INSERER_BLOC({genre = "image", fichier = f, nom = fichier.nom(f), donnees = fichier.lireoctets(f), largeur = w, hauteur = h, al = "c"})
  TXW.toile:focus()
retourner

procedure TX_DIALOGUE_IMAGE(b)
  locale bl = TXS.doc.blocs[b]
  FORMULAIRE("Image — " + (bl.nom ou ""), { ;
    {cle = "largeur", libelle = "Largeur (cm)", genre = "nombre", valeur = FMT_NOMBRE(CM_DE(bl.largeur), 2)}, ;
    {cle = "al", libelle = "Position", genre = "radio", choix = {"Gauche", "Centrée", "Droite"}, valeur = max(1, INDEX_DE({"g", "c", "d"}, bl.al ou "c"))}, ;
    {cle = "info", libelle = "La hauteur suit la largeur (proportions conservées).", genre = "info"} ;
  }, @TX_DIALOGUE_IMAGE_OK, 460, 220, b)
retourner

procedure TX_DIALOGUE_IMAGE_OK(v)
  locale bl = TXS.doc.blocs[v.contexte_]
  TX_MEMO("image")
  locale w = PT_DE_CM(v.largeur)
  si w > 10
    bl.hauteur = bl.hauteur * w / bl.largeur
    bl.largeur = w
  finsi
  bl.al = {"g", "c", "d"}[v.al ou 2]
  TX_RAFRAICHIR(vrai)
retourner

&& ------------------------------------------------------------------ tableaux

procedure TX_CMD_TABLEAU(ev)
  FORMULAIRE("Insérer un tableau", { ;
    {cle = "lignes", libelle = "Lignes", genre = "nombre", valeur = 3}, ;
    {cle = "colonnes", libelle = "Colonnes", genre = "nombre", valeur = 3}, ;
    {cle = "entete", libelle = "Ligne d'en-tête", genre = "case", texte = "première ligne en gras sur fond coloré", valeur = vrai}, ;
    {cle = "couleur", libelle = "Couleur de l'en-tête", genre = "combo", choix = {"Bleu", "Vert", "Orange", "Gris", "Violet"}, valeur = "Bleu"} ;
  }, @TX_CMD_TABLEAU_OK, 480, 260)
retourner

fonction TX_COULEUR_ENTETE(nom)
retourner {"#DCE6F1", "#E2EFDA", "#FCE4D6", "#EDEDED", "#E4DFEC"}[max(1, INDEX_DE({"Bleu", "Vert", "Orange", "Gris", "Violet"}, nom))]

procedure TX_CMD_TABLEAU_OK(v)
  locale nl = BORNER(entier(v.lignes ou 3), 1, 200)
  locale nc = BORNER(entier(v.colonnes ou 3), 1, 12)
  locale cel = {}
  pour r = 1 a nl
    locale rr = {}
    pour c = 1 a nc
      inserer(rr, "")
    suivant
    inserer(cel, rr)
  suivant
  TX_INSERER_BLOC({genre = "tableau", cellules = cel, entete = v.entete, couleur_entete = TX_COULEUR_ENTETE(v.couleur), taille = 11, police = POLICE_STANDARD(), v = 0})
  TX_DIALOGUE_TABLEAU(TXS.sel.c.b - 1)
retourner

procedure TX_DIALOGUE_TABLEAU(b)
  && édition des cellules d'un tableau dans une grille
  locale bl = TXS.doc.blocs[b]
  si bl = nul ou bl.genre <> "tableau"
    retourner
  finsi
  locale f = ui.fenetre{titre = "Tableau — double-cliquez une cellule pour la modifier", largeur = 820, hauteur = 520, disposition = "bordure", parent = fen, modale = vrai, sombre = REG.sombre, densite = "compacte"}
  locale r = f:ajouter(ui.rangee())
  r.ancrage = "haut"
  r.marge = 4
  r.espacement = 4
  OUTIL(r, "+ Ligne", @TXT_AJ_LIGNE, "Ajouter une ligne à la fin")
  OUTIL(r, "− Ligne", @TXT_SUP_LIGNE, "Supprimer la ligne sélectionnée")
  OUTIL(r, "+ Colonne", @TXT_AJ_COLONNE, "Ajouter une colonne à droite")
  OUTIL(r, "− Colonne", @TXT_SUP_COLONNE, "Supprimer la dernière colonne")
  locale ent = r:ajouter(ui.cases("En-tête"))
  ent:cocher(1, bl.entete = vrai)
  locale bord = r:ajouter(ui.cases("Bordures"))
  bord:cocher(1, bl.bordure <> faux)
  locale lt = r:ajouter(ui.etiquette("Taille"))
  locale ta = r:ajouter(ui.combo())
  pour chaque t dans {"8", "9", "10", "11", "12", "14"}
    ta:ajouter(t)
  suivant
  COMBO_FIXER(ta, {"8", "9", "10", "11", "12", "14"}, "" + (bl.taille ou 11), nul)
  locale po = r:ajouter(ui.combo())
  pour chaque p dans POLICES()
    po:ajouter(p)
  suivant
  COMBO_FIXER(po, POLICES(), POLICE_VALIDE(bl.police ou POLICE_STANDARD()), nul)
  locale g = nul
  locale bas = f:ajouter(ui.rangee())
  bas.ancrage = "bas"
  bas.marge = 6
  locale ressort = bas:ajouter(ui.etiquette("Les largeurs de colonnes sont égales ; le texte revient à la ligne dans les cellules."))
  ressort.poids = 1
  ressort.couleur = "#94A3B8"
  locale bok = bas:ajouter(ui.bouton("OK", {defaut = vrai}))
  bok.surclic = @TXT_OK
  locale ban = bas:ajouter(ui.bouton("Annuler", {annuler = vrai}))
  ban.surclic = @TXT_ANNULER
  TXS.dlg_tab = {fen = f, grille = g, b = b, cel = COPIE(bl.cellules), ent = ent, bord = bord, taille = ta, police = po, zone = f}
  TXT_REMPLIR()
retourner

procedure TXT_REMPLIR()
  locale d = TXS.dlg_tab
  si d.grille <> nul
    d.grille:detruire()
  finsi
  locale g = d.zone:ajouter(ui.grille())
  g.ancrage = "centre"
  g:fixermodifiable(vrai)
  d.grille = g
  locale nc = #d.cel[1]
  pour c = 1 a nc
    g:ajoutercolonne{nom = "c" + c, titre = "Colonne " + c, genre = "texte", largeur = 140}
  suivant
  g:remplacerlignes(COPIE(d.cel))
retourner

procedure TXT_LIRE()
  locale d = TXS.dlg_tab
  locale g = d.grille
  locale n = g:nombre()
  locale nc = #d.cel[1]
  locale cel = {}
  pour r = 1 a n
    locale rr = {}
    pour c = 1 a nc
      inserer(rr, chaine(g:cellule(r, c) ou ""))
    suivant
    inserer(cel, rr)
  suivant
  si #cel > 0
    d.cel = cel
  finsi
retourner

procedure TXT_AJ_LIGNE(ev)
  TXT_LIRE()
  locale rr = {}
  pour c = 1 a #TXS.dlg_tab.cel[1]
    inserer(rr, "")
  suivant
  inserer(TXS.dlg_tab.cel, rr)
  TXT_REMPLIR()
retourner

procedure TXT_SUP_LIGNE(ev)
  TXT_LIRE()
  locale d = TXS.dlg_tab
  locale i = d.grille:selection() ou #d.cel
  si #d.cel > 1
    retirer(d.cel, BORNER(i, 1, #d.cel))
  finsi
  TXT_REMPLIR()
retourner

procedure TXT_AJ_COLONNE(ev)
  TXT_LIRE()
  pour chaque rr dans TXS.dlg_tab.cel
    inserer(rr, "")
  suivant
  TXT_REMPLIR()
retourner

procedure TXT_SUP_COLONNE(ev)
  TXT_LIRE()
  si #TXS.dlg_tab.cel[1] > 1
    pour chaque rr dans TXS.dlg_tab.cel
      retirer(rr)
    suivant
  finsi
  TXT_REMPLIR()
retourner

procedure TXT_OK(ev)
  TXT_LIRE()
  locale d = TXS.dlg_tab
  locale bl = TXS.doc.blocs[d.b]
  TX_MEMO("tableau")
  bl.cellules = d.cel
  bl.entete = d.ent:coche(1)
  bl.bordure = sisinon(d.bord:coche(1), nul, faux)
  bl.taille = NOMBRE_FR(COMBO_LIRE(d.taille, {"8", "9", "10", "11", "12", "14"})) ou 11
  bl.police = POLICE_VALIDE(COMBO_LIRE(d.police, POLICES()))
  bl.largeurs = nul
  bl.v = TX_VERSION()
  d.fen:fermer()
  TXS.dlg_tab = nul
  TX_RAFRAICHIR(vrai)
  RENDRE_FOCUS()
retourner

procedure TXT_ANNULER(ev)
  TXS.dlg_tab.fen:fermer()
  TXS.dlg_tab = nul
  RENDRE_FOCUS()
retourner

procedure TX_CMD_TABLEAU_DEPUIS_TABLEUR(ev)
  && Insertion > Plage du tableur : la sélection de la feuille active devient un tableau
  locale cel = TB_SELECTION_TEXTES()
  si cel = nul
    ui.alerte("Ouvrez une feuille dans le Tableur et sélectionnez une plage.", "information", "Popcorn")
    retourner
  finsi
  OUVRIR_ESPACE("texte")
  TX_INSERER_BLOC({genre = "tableau", cellules = cel, entete = vrai, couleur_entete = "#DCE6F1", taille = 9, police = "Poppins", v = 0})
retourner

&& ------------------------------------------------------------------ typographie

procedure TX_CMD_TYPOGRAPHIE(ev)
  && vérification typographique française (l'orthographe : Outils > Orthographe…, texte_ortho.prg)
  locale doc = TXS.doc
  locale pbs = {}
  locale nb = {esp = 0, insec = 0, double = 0, guill = 0}
  pour b = 1 a #doc.blocs
    locale bl = doc.blocs[b]
    si bl.genre = "p"
      locale t = P_TXT(bl)
      si contient(t, "  ")
        nb.esp += 1
      finsi
      si TYPO_INSECABLES(t) <> t
        nb.insec += 1
      finsi
      si MOT_REPETE(t)
        nb.double += 1
        inserer(pbs, "- mot répété : « " + gauche(t, 60) + "… »")
      finsi
      si contient(t, "\"")
        nb.guill += 1
      finsi
    finsi
  suivant
  locale md = "## Vérification typographique" + car(10) + car(10) + ;
    "| Point vérifié | Paragraphes |" + car(10) + "|---|--:|" + car(10) + ;
    "| Espaces doubles | " + nb.esp + " |" + car(10) + ;
    "| Espace insécable manquante avant ; : ! ? » ou après « | " + nb.insec + " |" + car(10) + ;
    "| Mots répétés | " + nb.double + " |" + car(10) + ;
    "| Guillemets droits \" | " + nb.guill + " |" + car(10) + car(10) + joindre(pbs, car(10)) + car(10) + car(10) + ;
    "> [!NOTE]" + car(10) + "> Commande *Outils > Corriger la typographie* : espaces doubles, espaces insécables et guillemets français sont corrigés automatiquement. L'orthographe se vérifie avec *Outils > Orthographe…* (F7)." + car(10)
  FENETRE_MARKDOWN("Typographie — " + doc.titre, md, 620, 460)
retourner

procedure TX_CMD_CORRIGER_TYPO(ev)
  locale doc = TXS.doc
  TX_MEMO("typo")
  locale n = 0
  pour chaque bl dans doc.blocs
    si bl.genre = "p" et bl.style <> "Code"
      pour chaque r dans bl.runs
        si r.champ = nul et r.note = nul
          locale t0 = r.t
          locale t = t0
          tantque contient(t, "  ")
            t = remplacertexte(t, "  ", " ")
          fintantque
          t = TYPO_GUILLEMETS(t)
          t = TYPO_INSECABLES(t)
          t = remplacertexte(remplacertexte(t, "'", "’"), "...", "…")
          si t <> t0
            r.t = t
            n += 1
          finsi
        finsi
      suivant
      bl.v = TX_VERSION()
    finsi
  suivant
  TXS.sel = {a = POS(1, 0), c = POS(1, 0)}
  TX_RAFRAICHIR(vrai)
  STATUT("Typographie corrigée dans " + PLURIEL(n, "segment") + ".")
retourner

&& ------------------------------------------------------------------ publipostage

procedure TX_CMD_PUBLIPOSTAGE(ev)
  && insère un champ de fusion venant de la base ouverte (module Base de données)
  locale b = BD_BASE_COURANTE()
  si b = nul
    ui.alerte("Ouvrez d'abord une base dans le module Base de données (ou créez-en une à partir d'un modèle) : ses champs seront proposés ici.", "information", "Publipostage")
    retourner
  finsi
  locale items = {}
  pour chaque c dans b.champs
    inserer(items, {libelle = "«" + c.nom + "»", detail = "champ de " + b.titre, valeur = c.nom})
  suivant
  QUICKPICK("Insérer un champ de fusion", items, @TX_CMD_PUBLIPOSTAGE_OK)
retourner

procedure TX_CMD_PUBLIPOSTAGE_OK(nom)
  TX_INSERER_CHAMP("fusion:" + nom)
retourner

procedure TX_CMD_FUSION_APERCU(ev)
  && aperçu avec l'enregistrement suivant
  locale b = BD_BASE_COURANTE()
  si b = nul ou #b.lignes = 0
    STATUT("Aucune base ouverte (ou base vide) pour la fusion.")
    retourner
  finsi
  TXS.fusion_i = ((TXS.fusion_i ou 0) % #b.lignes) + 1
  TXS.fusion = BD_ENREG_TABLE(b, TXS.fusion_i)
  TX_INVALIDER(TXS.doc)
  TX_RAFRAICHIR(faux)
  TX_RECALCULER()
  TX_AFFICHER()
  STATUT("Aperçu de fusion : enregistrement " + TXS.fusion_i + " / " + #b.lignes + " (Outils > Afficher les champs de fusion pour revenir aux noms).")
retourner

procedure TX_CMD_FUSION_CHAMPS(ev)
  TXS.fusion = nul
  TX_INVALIDER(TXS.doc)
  TX_RECALCULER()
  TX_AFFICHER()
retourner

procedure TX_CMD_FUSION_PDF(ev)
  && fusionne : un exemplaire du document par enregistrement (filtre de la base appliqué), dans un PDF
  locale b = BD_BASE_COURANTE()
  si b = nul ou #b.lignes = 0
    ui.alerte("Aucune base ouverte (ou base vide) pour la fusion.", "information", "Publipostage")
    retourner
  finsi
  locale c = ui.enregistrerfichier{titre = "PDF du publipostage", dossier = DOSSIER_DOCUMENTS(), nom = SANS_EXTENSION(TXS.doc.titre) + "-publipostage.pdf", filtre = "PDF|*.pdf"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  locale doc = TXS.doc
  locale toutes = {}
  locale idx = BD_INDICES_VISIBLES(b)
  pour chaque i dans idx
    TXS.fusion = BD_ENREG_TABLE(b, i)
    TX_INVALIDER(doc)
    pour chaque s dans TX_PAGES_SVG(doc)
      inserer(toutes, s)
    suivant
  suivant
  TXS.fusion = nul
  TX_INVALIDER(doc)
  pub.pdfsvg(AVEC_EXTENSION(c, "pdf"), toutes, {titre = doc.titre + " — publipostage", qualite = "standard"})
  TX_RECALCULER()
  TX_AFFICHER()
  STATUT("Publipostage : " + PLURIEL(#idx, "exemplaire") + " → " + c)
  OUVRIR_EXTERNE(AVEC_EXTENSION(c, "pdf"))
retourner

&& ------------------------------------------------------------------ enveloppes et étiquettes

procedure TX_CMD_ENVELOPPE(ev)
  FORMULAIRE("Enveloppe", { ;
    {cle = "format", libelle = "Format", genre = "combo", choix = {"Enveloppe DL", "Enveloppe C5"}, valeur = "Enveloppe DL"}, ;
    {cle = "exp", libelle = "Expéditeur", genre = "multiligne", valeur = REG.adresse ou ""}, ;
    {cle = "dest", libelle = "Destinataire (ou champs «Nom»…)", genre = "multiligne", valeur = ""}, ;
    {cle = "info", libelle = "Astuce : écrivez [Nom] [Adresse]… pour utiliser les champs de la base ouverte (publipostage).", genre = "info"} ;
  }, @TX_CMD_ENVELOPPE_OK, 600, 420)
retourner

procedure TX_CMD_ENVELOPPE_OK(v)
  REG.adresse = v.exp
  locale doc = TX_NOUVEAU("Enveloppe")
  pour chaque f dans TX_FORMATS_PAGE()
    si f[1] = v.format
      doc.page.format = f[1]
      doc.page.largeur = f[2]
      doc.page.hauteur = f[3]
    finsi
  suivant
  doc.page.paysage = vrai
  doc.page.marges = {haut = 28, bas = 20, gauche = 28, droite = 28}
  doc.blocs = {}
  pour chaque l dans decouper(v.exp ou "", car(10))
    inserer(doc.blocs, TX_PARA("Adresse", l))
  suivant
  locale sp = TX_PARA("Normal", "")
  sp.av = 60
  inserer(doc.blocs, sp)
  pour chaque l dans decouper(v.dest ou "", car(10))
    locale p = TX_FUSION_DEPUIS_MODELE(l)
    p.style = "Adresse"
    p.rg = 250
    p.runs[1].taille = 12
    inserer(doc.blocs, p)
  suivant
  TX_OUVRIR_DOC(doc)
retourner

fonction TX_FUSION_DEPUIS_MODELE(l)
  && [Champ] → champ de fusion
  locale p = {genre = "p", style = "Normal", runs = {}}
  locale reste = l
  tantque reste <> ""
    locale i = position("[", reste)
    locale j = position("]", reste)
    si i = 0 ou j < i
      inserer(p.runs, {t = reste})
      sortir
    finsi
    si i > 1
      inserer(p.runs, {t = gauche(reste, i - 1)})
    finsi
    inserer(p.runs, {t = "¤", champ = "fusion:" + souschaine(reste, i + 1, j - i - 1)})
    reste = souschaine(reste, j + 1)
  fintantque
  si #p.runs = 0
    p.runs = {{t = ""}}
  finsi
retourner p

fonction TX_MODELES_ETIQUETTES()
  && {nom, colonnes, lignes, largeur, hauteur, marge haut, marge gauche, pas h, pas v} en mm
retourner {{"Avery L7160 (3 × 7, 63,5 × 38,1)", 3, 7, 63.5, 38.1, 15.1, 7.2, 66, 38.1}, ;
           {"Avery L7163 (2 × 7, 99,1 × 38,1)", 2, 7, 99.1, 38.1, 15.1, 4.7, 101.6, 38.1}, ;
           {"Avery L7651 (5 × 13, 38,1 × 21,2)", 5, 13, 38.1, 21.2, 10.7, 4.7, 40.6, 21.2}, ;
           {"Avery L7162 (2 × 8, 99,1 × 33,9)", 2, 8, 99.1, 33.9, 12.9, 4.7, 101.6, 33.9}, ;
           {"Avery L7165 (2 × 4, 99,1 × 67,7)", 2, 4, 99.1, 67.7, 13.1, 4.7, 101.6, 67.7}}

procedure TX_CMD_ETIQUETTES(ev)
  locale noms = {}
  pour chaque m dans TX_MODELES_ETIQUETTES()
    inserer(noms, m[1])
  suivant
  locale b = BD_BASE_COURANTE()
  locale modele = "[Prénom] [Nom]" + car(10) + "[Adresse]" + car(10) + "[Code postal] [Ville]"
  si b <> nul
    locale l = {}
    pour chaque c dans b.champs
      si #l < 4
        inserer(l, "[" + c.nom + "]")
      finsi
    suivant
    modele = joindre(l, car(10))
  finsi
  FORMULAIRE("Étiquettes", { ;
    {cle = "modele", libelle = "Planche", genre = "combo", choix = noms, valeur = noms[1]}, ;
    {cle = "texte", libelle = "Texte de l'étiquette", genre = "multiligne", valeur = modele, hauteur = 110}, ;
    {cle = "taille", libelle = "Taille du texte (pt)", genre = "combo", choix = {"8", "9", "10", "11", "12"}, valeur = "10"}, ;
    {cle = "source", libelle = "Source", genre = "radio", choix = {"Base ouverte (une étiquette par fiche)", "Même texte sur toute la planche"}, valeur = sisinon(b = nul, 2, 1)}, ;
    {cle = "info", libelle = "Les [Champs] viennent de la base ouverte dans le module Base de données ; résultat : PDF prêt à imprimer à 100 %.", genre = "info"} ;
  }, @TX_CMD_ETIQUETTES_OK, 640, 440)
retourner

procedure TX_CMD_ETIQUETTES_OK(v)
  locale m = nul
  pour chaque x dans TX_MODELES_ETIQUETTES()
    si x[1] = v.modele
      m = x
    finsi
  suivant
  locale mm = 72 / 25.4
  locale b = BD_BASE_COURANTE()
  locale textes = {}
  si v.source = 1 et b <> nul
    pour chaque i dans BD_INDICES_VISIBLES(b)
      inserer(textes, TX_REMPLIR_MODELE(v.texte, BD_ENREG_TABLE(b, i)))
    suivant
  sinon
    pour k = 1 a m[2] * m[3]
      inserer(textes, TX_REMPLIR_MODELE(v.texte, nul))
    suivant
  finsi
  locale taille = NOMBRE_FR(v.taille) ou 10
  locale pages = {}
  locale par_page = m[2] * m[3]
  locale k = 0
  tantque k < #textes
    locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='595.28' height='841.89' viewBox='0 0 595.28 841.89'><rect width='595.28' height='841.89' fill='#FFFFFF'/>"}
    pour j = 0 a par_page - 1
      si k + j < #textes
        locale col = j % m[2]
        locale lig = entier(j / m[2])
        locale x = (m[7] + col * m[8]) * mm + 8
        locale y = (m[6] + lig * m[9]) * mm
        locale ls = decouper(textes[k + j + 1], car(10))
        locale y0 = y + (m[5] * mm - #ls * taille * 1.25) / 2 + taille
        pour chaque s dans ls
          inserer(l, "<text x='" + F2(x) + "' y='" + F2(y0) + "' font-family='Poppins' font-size='" + taille + "' fill='#000000'>" + XESC(s) + "</text>")
          y0 += taille * 1.25
        suivant
      finsi
    suivant
    inserer(l, "</svg>")
    inserer(pages, joindre(l, ""))
    k += par_page
  fintantque
  locale c = ui.enregistrerfichier{titre = "PDF des étiquettes", dossier = DOSSIER_DOCUMENTS(), nom = "etiquettes.pdf", filtre = "PDF|*.pdf"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  pub.pdfsvg(AVEC_EXTENSION(c, "pdf"), pages, {titre = "Étiquettes", qualite = "standard"})
  STATUT(PLURIEL(#textes, "étiquette") + " sur " + PLURIEL(#pages, "planche") + " → " + c)
  OUVRIR_EXTERNE(AVEC_EXTENSION(c, "pdf"))
retourner

fonction TX_REMPLIR_MODELE(t, enreg)
  locale r = t
  locale garde = 0
  tantque position("[", r) > 0 et garde < 50
    garde += 1
    locale i = position("[", r)
    locale j = position("]", souschaine(r, i))
    si j = 0
      sortir
    finsi
    locale nom = souschaine(r, i + 1, j - 2)
    locale v = ""
    si enreg <> nul et enreg[nom] <> nul
      v = chaine(enreg[nom])
    sinonsi enreg = nul
      v = "‹" + nom + "›"
    finsi
    r = gauche(r, i - 1) + v + souschaine(r, i + j)
  fintantque
retourner r

&& ------------------------------------------------------------------ modèles de documents (lanceur)

fonction TX_DOC_MODELE(nom)
  locale doc = TX_NOUVEAU(nom)
  doc.blocs = {}
  locale B = doc.blocs
  locale a = AUJOURDHUI()
  faire cas
  cas nom = "Lettre"
    pour chaque l dans {"Camille Martin", "12 rue des Lilas", "69003 Lyon", "camille.martin@exemple.fr"}
      inserer(B, TX_PARA("Adresse", l))
    suivant
    inserer(B, TX_PARA("Normal", ""))
    pour chaque l dans {"Société Exemple", "Service clients", "4 avenue du Port", "13002 Marseille"}
      locale p = TX_PARA("Adresse", l)
      p.rg = 260
      inserer(B, p)
    suivant
    locale d = TX_PARA("Normal", "Lyon, le ")
    inserer(d.runs, {t = "¤", champ = "datelongue"})
    d.al = "d"
    d.av = 24
    inserer(B, d)
    inserer(B, TX_PARA("Normal", "Objet : ", {g = vrai}))
    B[#B].runs[2] = {t = "demande de renseignements"}
    inserer(B, TX_PARA("Normal", ""))
    inserer(B, TX_PARA("Normal", "Madame, Monsieur,"))
    inserer(B, TX_PARA("Normal", "Rédigez ici le corps de votre lettre. Les styles « Adresse » et « Normal » sont déjà appliqués ; l'en-tête et le pied de page se règlent dans le menu Format."))
    inserer(B, TX_PARA("Normal", "Je vous prie d'agréer, Madame, Monsieur, l'expression de mes salutations distinguées."))
    locale s = TX_PARA("Normal", "Camille Martin")
    s.rg = 260
    s.av = 24
    inserer(B, s)
  cas nom = "Curriculum vitæ"
    inserer(B, TX_PARA("Titre", "Camille Martin"))
    inserer(B, TX_PARA("Sous-titre", "Chargée de projet · Lyon · camille.martin@exemple.fr"))
    inserer(B, {genre = "filet"})
    inserer(B, TX_PARA("Titre 2", "Expérience"))
    inserer(B, TX_PARA("Normal", "2021 – aujourd'hui · Cheffe de projet, Atelier Exemple", {g = vrai}))
    pour chaque l dans {"Coordination d'une équipe de six personnes", "Suivi budgétaire et planification", "Mise en place d'outils partagés"}
      locale p = TX_PARA("Normal", l)
      p.liste = {type = "puce", niveau = 1}
      inserer(B, p)
    suivant
    inserer(B, TX_PARA("Normal", "2017 – 2021 · Assistante de projet, Studio Fictif", {g = vrai}))
    inserer(B, TX_PARA("Titre 2", "Formation"))
    inserer(B, TX_PARA("Normal", "Master de gestion de projet — Université (fictive) de Lyon, 2017"))
    inserer(B, TX_PARA("Titre 2", "Compétences"))
    inserer(B, {genre = "tableau", cellules = {{"Domaine", "Niveau"}, {"Gestion de projet", "Expert"}, {"Bureautique (Popcorn)", "Avancé"}, {"Anglais", "Courant"}}, entete = vrai, couleur_entete = "#DCE6F1", taille = 10, police = "Poppins", v = 0})
  cas nom = "Télécopie"
    inserer(B, TX_PARA("Titre", "Télécopie"))
    inserer(B, {genre = "tableau", cellules = {{"À :", "", "De :", ""}, {"Télécopie :", "", "Pages :", "1"}, {"Téléphone :", "", "Date :", DATE_FR(a)}, {"Objet :", "", "Copie :", ""}}, entete = faux, bordure = faux, taille = 10, police = "Poppins", v = 0})
    inserer(B, {genre = "filet"})
    inserer(B, TX_PARA("Normal", "☐ Urgent   ☐ Pour relecture   ☐ Merci de commenter   ☐ Merci de répondre"))
    inserer(B, TX_PARA("Normal", "Message :"))
  cas nom = "Note de service"
    inserer(B, TX_PARA("Titre", "Note de service"))
    pour chaque l dans {"À : l'ensemble de l'équipe", "De : direction", "Date : " + DATE_FR(a), "Objet : "}
      inserer(B, TX_PARA("Adresse", l))
    suivant
    inserer(B, {genre = "filet"})
    inserer(B, TX_PARA("Normal", "Texte de la note."))
  cas nom = "Rapport"
    inserer(B, TX_PARA("Titre", "Titre du rapport"))
    inserer(B, TX_PARA("Sous-titre", "Sous-titre ou résumé en une ligne"))
    inserer(B, TX_PARA("Titre 1", "1. Introduction"))
    inserer(B, TX_PARA("Normal", "Contexte et objectifs du rapport."))
    inserer(B, TX_PARA("Titre 1", "2. Analyse"))
    inserer(B, TX_PARA("Titre 2", "2.1 Constats"))
    inserer(B, TX_PARA("Normal", "Développez ici vos constats."))
    inserer(B, TX_PARA("Citation", "« Une citation mise en valeur. »"))
    inserer(B, TX_PARA("Titre 1", "3. Conclusion"))
    inserer(B, TX_PARA("Normal", "Synthèse et recommandations."))
    doc.page.entete = TX_PARA_MODELE("[titre]", "d")
    doc.page.pied = TX_PARA_MODELE("Page [page] sur [pages]", "c")
    doc.page.premiere_differente = vrai
    doc.props.titre = "Titre du rapport"
  cas nom = "Bulletin"
    doc.page.colonnes = 2
    inserer(B, TX_PARA("Titre", "La Gazette du quartier"))
    inserer(B, TX_PARA("Sous-titre", "Numéro 1 · " + DATE_LONGUE(a)))
    inserer(B, TX_PARA("Titre 2", "À la une"))
    inserer(B, TX_PARA("Normal", "Un bulletin sur deux colonnes : le texte passe automatiquement d'une colonne à l'autre. Remplacez ce texte par vos articles, ajoutez des images (Insertion > Image) et des encadrés (Format > Bordures et trame)."))
    inserer(B, TX_PARA("Titre 2", "Agenda"))
    pour chaque l dans {"Samedi : marché aux livres", "Dimanche : vide-grenier", "Mercredi : atelier vélo"}
      locale p = TX_PARA("Normal", l)
      p.liste = {type = "puce", niveau = 1}
      inserer(B, p)
    suivant
    locale enc = TX_PARA("Normal", "Encadré : informations pratiques, horaires, contacts.")
    enc.bord = vrai
    enc.trame = "#FFF8D6"
    inserer(B, enc)
  autrement
    inserer(B, TX_PARA("Normal", ""))
  fincas
retourner doc

&& ------------------------------------------------------------------ outils de texte (sans expressions régulières)

fonction EST_LETTRE(c)
  si c = nul ou c = ""
    retourner faux
  finsi
retourner minuscule(c) <> majuscule(c) ou contient("0123456789", c)

fonction SEULEMENT(t, permis)
  pour chaque c dans caracteres(t)
    si non contient(permis, c)
      retourner faux
    finsi
  suivant
retourner vrai

fonction MD_NUMERO(l)
  && « 12. texte » ou « 3) texte »
  locale r = rogner(l)
  locale k = 1
  tantque k <= #r et contient("0123456789", souschaine(r, k, 1))
    k += 1
  fintantque
retourner k > 1 et contient(".)", souschaine(r, k, 1)) et souschaine(r, k + 1, 1) = " "

fonction MOT_REPETE(t)
  locale prec = ""
  pour chaque m dans decouper(minuscule(t), " ")
    si m <> "" et m = prec et EST_LETTRE(gauche(m, 1))
      retourner vrai
    finsi
    prec = m
  suivant
retourner faux

fonction TYPO_INSECABLES(t)
  && espace insécable avant ; : ! ? » et après « (deux-points des heures et des nombres épargnés)
  locale cs = caracteres(t)
  locale r = {}
  locale n = #cs
  pour i = 1 a n
    locale c = cs[i]
    si contient(";:!?»", c)
      locale suiv = sisinon(i < n, cs[i + 1], " ")
      locale ok = vrai
      si c = ":" et (suiv <> " " et suiv <> car(9) et i < n)
        ok = faux
      finsi
      si i = 1
        ok = faux
      finsi
      si ok
        tantque #r > 0 et (r[#r] = " " ou r[#r] = car(160) ou r[#r] = car(8239))
          retirer(r)
        fintantque
        si #r > 0
          && insécable avant : et », fine insécable avant ; ! ?
          inserer(r, sisinon(c = ":" ou c = "»", car(160), car(8239)))
        finsi
      finsi
      inserer(r, c)
    sinonsi c = "«"
      inserer(r, c)
      inserer(r, car(160))
      tantque i < n et (cs[i + 1] = " " ou cs[i + 1] = car(160) ou cs[i + 1] = car(8239))
        i += 1
        cs[i] = ""
      fintantque
    sinon
      inserer(r, c)
    finsi
  suivant
retourner joindre(r, "")

fonction TYPO_GUILLEMETS(t)
  && "texte" → « texte »
  locale cs = caracteres(t)
  locale ouvert = faux
  pour i = 1 a #cs
    si cs[i] = "\""
      cs[i] = sisinon(ouvert, "»", "«")
      ouvert = non ouvert
    finsi
  suivant
retourner joindre(cs, "")

fonction HTML_EN_MD(h)
  && balises HTML → Markdown simple (titres, listes, gras, italique, paragraphes)
  locale r = {}
  locale k = 1
  locale n = #h
  locale saute = ""
  tantque k <= n
    locale c = souschaine(h, k, 1)
    si c = "<"
      locale f = position(">", souschaine(h, k))
      si f = 0
        sortir
      finsi
      locale tag = minuscule(souschaine(h, k + 1, f - 2))
      locale nom = decouper(tag, " ")[1]
      k += f
      si saute <> ""
        si nom = "/" + saute
          saute = ""
        finsi
      sinonsi nom = "script" ou nom = "style" ou nom = "head"
        saute = nom
      sinonsi nom = "h1"
        inserer(r, car(10) + "# ")
      sinonsi nom = "h2"
        inserer(r, car(10) + "## ")
      sinonsi contient({"h3", "h4", "h5", "h6"}, nom)
        inserer(r, car(10) + "### ")
      sinonsi nom = "li"
        inserer(r, car(10) + "- ")
      sinonsi contient({"b", "/b", "strong", "/strong"}, nom)
        inserer(r, "**")
      sinonsi contient({"i", "/i", "em", "/em"}, nom)
        inserer(r, "*")
      sinonsi contient({"br", "br/", "/p", "/h1", "/h2", "/h3", "/h4", "/h5", "/h6", "/li", "/div", "/tr", "p"}, nom)
        inserer(r, car(10))
      finsi
    sinon
      si saute = ""
        inserer(r, c)
      finsi
      k += 1
    finsi
  fintantque
retourner joindre(r, "")

&& ------------------------------------------------------------------ registre des commandes du traitement de texte

procedure TX_COMMANDES()
  locale T = "texte"
  COMMANDE("tx.nouveau", "Fichier", "Nouveau document de texte", T, "Cmd+N", @TX_CMD_NOUVEAU)
  COMMANDE("tx.ouvrir", "Fichier", "Ouvrir…", T, "Cmd+O", @CMD_OUVRIR)
  COMMANDE("tx.enr", "Fichier", "Enregistrer", T, "Cmd+S", @TX_CMD_ENREGISTRER)
  COMMANDE("tx.enrsous", "Fichier", "Enregistrer sous…", T, "", @TX_CMD_ENREGISTRER_SOUS)
  COMMANDE("tx.exporter", "Fichier", "Exporter (PDF, texte, Markdown, HTML)…", T, "", @TX_CMD_EXPORTER)
  COMMANDE("tx.fermer", "Fichier", "Fermer le document", T, "Cmd+W", @TX_CMD_FERMER)
  COMMANDE("-", "Fichier", "-", T, "", nul)
  COMMANDE("tx.page", "Fichier", "Mise en page…", T, "", @TX_DLG_MISE_EN_PAGE)
  COMMANDE("tx.apercu", "Fichier", "Aperçu avant impression", T, "", @TX_CMD_APERCU)
  COMMANDE("tx.imprimer", "Fichier", "Imprimer…", T, "Cmd+P", @TX_CMD_IMPRIMER)
  COMMANDE("tx.props", "Fichier", "Propriétés…", T, "", @TX_DLG_PROPRIETES)
  COMMANDE("tx.annuler", "Édition", "Annuler", T, "Cmd+Z", @TX_CMD_ANNULER)
  COMMANDE("tx.retablir", "Édition", "Rétablir", T, "Cmd+Y", @TX_CMD_RETABLIR)
  COMMANDE("-", "Édition", "-", T, "", nul)
  COMMANDE("tx.couper", "Édition", "Couper", T, "Cmd+X", @TX_CMD_COUPER)
  COMMANDE("tx.copier", "Édition", "Copier", T, "Cmd+C", @TX_CMD_COPIER)
  COMMANDE("tx.coller", "Édition", "Coller", T, "Cmd+V", @TX_CMD_COLLER)
  COMMANDE("tx.tout", "Édition", "Sélectionner tout", T, "Cmd+A", @TX_CMD_TOUT)
  COMMANDE("-", "Édition", "-", T, "", nul)
  COMMANDE("tx.chercher", "Édition", "Rechercher…", T, "Cmd+F", @TX_CMD_RECHERCHER)
  COMMANDE("tx.suivant", "Édition", "Rechercher le suivant", T, "F3", @TX_CMD_SUIVANT)
  COMMANDE("tx.remplacer", "Édition", "Remplacer…", T, "Cmd+H", @TX_CMD_REMPLACER)
  COMMANDE("tx.atteindre", "Édition", "Atteindre la page…", T, "", @TX_CMD_ATTEINDRE)
  COMMANDE("tx.zplus", "Affichage", "Zoom avant", T, "Cmd+=", @TX_CMD_ZOOM_PLUS)
  COMMANDE("tx.zmoins", "Affichage", "Zoom arrière", T, "Cmd+-", @TX_CMD_ZOOM_MOINS)
  COMMANDE("tx.z100", "Affichage", "Zoom 100 %", T, "", @TX_CMD_ZOOM_100)
  COMMANDE("tx.zlarg", "Affichage", "Largeur de page", T, "", @TX_CMD_ZOOM_LARGEUR)
  COMMANDE("tx.zpage", "Affichage", "Page entière", T, "", @TX_CMD_ZOOM_PAGE)
  COMMANDE("-", "Affichage", "-", T, "", nul)
  COMMANDE("tx.marques", "Affichage", "Afficher les marques de mise en forme", T, "", @TX_CMD_MARQUES)
  COMMANDE("tx.reperes", "Affichage", "Afficher les limites du texte", T, "", @TX_CMD_REPERES)
  COMMANDE("tx.saut", "Insertion", "Saut de page", T, "Cmd+Entrée", @TX_CMD_SAUT_PAGE)
  COMMANDE("tx.numpages", "Insertion", "Numéros de page (pied)", T, "", @TX_CMD_NUMEROTER)
  COMMANDE("tx.cpage", "Insertion", "Champ : numéro de page", T, "", @TX_CMD_CHAMP_PAGE)
  COMMANDE("tx.cpages", "Insertion", "Champ : nombre de pages", T, "", @TX_CMD_CHAMP_PAGES)
  COMMANDE("tx.cfichier", "Insertion", "Champ : nom du fichier", T, "", @TX_CMD_CHAMP_FICHIER)
  COMMANDE("tx.date", "Insertion", "Date et heure…", T, "", @TX_CMD_DATE_HEURE)
  COMMANDE("tx.car", "Insertion", "Caractères spéciaux…", T, "", @TX_CMD_CARACTERES)
  COMMANDE("-", "Insertion", "-", T, "", nul)
  COMMANDE("tx.note", "Insertion", "Note de bas de page…", T, "", @TX_CMD_NOTE)
  COMMANDE("tx.lien", "Insertion", "Lien hypertexte…", T, "", @TX_CMD_LIEN)
  COMMANDE("tx.image", "Insertion", "Image…", T, "", @TX_CMD_IMAGE)
  COMMANDE("tx.filet", "Insertion", "Ligne horizontale", T, "", @TX_CMD_FILET)
  COMMANDE("tx.plage", "Insertion", "Plage du tableur (en tableau)", T, "", @TX_CMD_TABLEAU_DEPUIS_TABLEUR)
  COMMANDE("tx.tableau", "Tableau", "Insérer un tableau…", T, "", @TX_CMD_TABLEAU)
  COMMANDE("tx.modtab", "Tableau", "Modifier le tableau…", T, "", @TX_CMD_MODIFIER_TABLEAU)
  COMMANDE("tx.police", "Format", "Police…", T, "", @TX_DLG_POLICE)
  COMMANDE("tx.para", "Format", "Paragraphe…", T, "", @TX_DLG_PARAGRAPHE)
  COMMANDE("tx.puces", "Format", "Puces et numérotation…", T, "", @TX_DLG_PUCES)
  COMMANDE("tx.bord", "Format", "Bordures et trame…", T, "", @TX_DLG_BORDURES)
  COMMANDE("tx.entete", "Format", "En-tête et pied de page…", T, "", @TX_DLG_ENTETE)
  COMMANDE("tx.colonnes", "Format", "Colonnes et marges…", T, "", @TX_DLG_MISE_EN_PAGE)
  COMMANDE("-", "Format", "-", T, "", nul)
  COMMANDE("tx.styles", "Format", "Modifier le style…", T, "", @TX_DLG_STYLES)
  COMMANDE("tx.nvstyle", "Format", "Nouveau style d'après la sélection…", T, "", @TX_CMD_STYLE_DEPUIS_SELECTION)
  COMMANDE("tx.casse", "Format", "Modifier la casse…", T, "", @TX_CMD_CASSE)
  COMMANDE("tx.exposant", "Format", "Exposant", T, "", @TX_CMD_EXPOSANT)
  COMMANDE("tx.indice", "Format", "Indice", T, "", @TX_CMD_INDICE)
  COMMANDE("tx.effacer", "Format", "Effacer la mise en forme", T, "", @TX_CMD_EFFACER_FORMAT)
  COMMANDE("tx.ortho", "Outils", "Orthographe…", T, "F7", @TX_CMD_ORTHOGRAPHE)
  COMMANDE("tx.orthoauto", "Outils", "Souligner les fautes d'orthographe (oui / non)", T, "", @TX_CMD_ORTHO_AUTO)
  COMMANDE("tx.dicoperso", "Outils", "Dictionnaire personnel…", T, "", @TX_CMD_DICO_PERSO)
  COMMANDE("tx.remede", "Outils", "Choisir le dictionnaire Remède…", T, "", @TX_CMD_CHOISIR_REMEDE)
  COMMANDE("-", "Outils", "-", T, "", nul)
  COMMANDE("tx.typo", "Outils", "Vérifier la typographie", T, "", @TX_CMD_TYPOGRAPHIE)
  COMMANDE("tx.corrtypo", "Outils", "Corriger la typographie", T, "", @TX_CMD_CORRIGER_TYPO)
  COMMANDE("tx.stats", "Outils", "Statistiques", T, "", @TX_CMD_STATISTIQUES)
  COMMANDE("-", "Outils", "-", T, "", nul)
  COMMANDE("tx.fusion", "Outils", "Publipostage : insérer un champ de fusion…", T, "", @TX_CMD_PUBLIPOSTAGE)
  COMMANDE("tx.fusionap", "Outils", "Publipostage : aperçu de l'enregistrement suivant", T, "", @TX_CMD_FUSION_APERCU)
  COMMANDE("tx.fusionch", "Outils", "Publipostage : afficher les champs de fusion", T, "", @TX_CMD_FUSION_CHAMPS)
  COMMANDE("tx.fusionpdf", "Outils", "Publipostage : fusionner vers PDF…", T, "", @TX_CMD_FUSION_PDF)
  COMMANDE("tx.enveloppe", "Outils", "Enveloppes…", T, "", @TX_CMD_ENVELOPPE)
  COMMANDE("tx.etiquettes", "Outils", "Étiquettes…", T, "", @TX_CMD_ETIQUETTES)
  && libellés du menu contextuel
  COMMANDE("tx.ctx1", "-", "Police…", T, "", @TX_DLG_POLICE)
  COMMANDE("tx.ctx2", "-", "Insérer un lien…", T, "", @TX_CMD_LIEN)
  COMMANDE("tx.ctx3", "-", "Insérer une note de bas de page", T, "", @TX_CMD_NOTE)
retourner

procedure TX_CMD_MODIFIER_TABLEAU(ev)
  locale c = TXS.sel.c
  pour k = c.b a max(1, c.b - 1) pas -1
    si TXS.doc.blocs[k].genre = "tableau"
      TX_DIALOGUE_TABLEAU(k)
      retourner
    finsi
  suivant
  STATUT("Placez le curseur sur un tableau (cliquez dessus) pour le modifier.")
retourner

fonction DEMANDER_CHOIX(titre, question, choix)
  locale r = ui.demander(question + car(10) + joindre(choix, " · ") + car(10) + "(numéro de 1 à " + #choix + ")", "1")
  fen:premierplan()
  locale n = NOMBRE_FR(r)
  si n = nul ou n < 1 ou n > #choix
    retourner nul
  finsi
retourner entier(n)
