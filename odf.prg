&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn : XML (analyse en arbre) et paquets OpenDocument (ISO/IEC 26300)
&&   un paquet ODF est une archive zip : « mimetype » en premier et non compressé,
&&   META-INF/manifest.xml, content.xml, styles.xml, meta.xml, settings.xml, Pictures/…

&& ------------------------------------------------------------------ XML → arbre

&& nœud : {n = "text:p", a = {attributs}, e = {enfants : nœuds ou textes}}

fonction XML_ANALYSER(s)
  locale cs = caracteres(s)
  locale n = #cs
  locale racine = {n = "#document", a = {}, e = {}}
  locale pile = {racine}
  locale i = 1
  locale texte_ = {}
  tantque i <= n
    locale c = cs[i]
    si c <> "<"
      locale j = i
      tantque j <= n et cs[j] <> "<"
        j += 1
      fintantque
      locale t = {}
      pour k = i a j - 1
        inserer(t, cs[k])
      suivant
      locale brut = joindre(t, "")
      inserer(pile[#pile].e, XML_ENTITES(brut))
      i = j
      boucler
    finsi
    locale c2 = cs[i + 1]
    si c2 = "?"
      tantque i <= n et non (cs[i] = "?" et cs[i + 1] = ">")
        i += 1
      fintantque
      i += 2
      boucler
    finsi
    si c2 = "!"
      si cs[i + 2] = "-" et cs[i + 3] = "-"
        i += 4
        tantque i <= n et non (cs[i] = "-" et cs[i + 1] = "-" et cs[i + 2] = ">")
          i += 1
        fintantque
        i += 3
        boucler
      finsi
      si cs[i + 2] = "["
        && CDATA
        locale j = i + 9
        locale t = {}
        tantque j <= n et non (cs[j] = "]" et cs[j + 1] = "]" et cs[j + 2] = ">")
          inserer(t, cs[j])
          j += 1
        fintantque
        inserer(pile[#pile].e, joindre(t, ""))
        i = j + 3
        boucler
      finsi
      tantque i <= n et cs[i] <> ">"
        i += 1
      fintantque
      i += 1
      boucler
    finsi
    si c2 = "/"
      tantque i <= n et cs[i] <> ">"
        i += 1
      fintantque
      i += 1
      si #pile > 1
        retirer(pile)
      finsi
      boucler
    finsi
    && balise ouvrante
    locale j = i + 1
    locale nom = {}
    tantque j <= n et cs[j] <> " " et cs[j] <> ">" et cs[j] <> "/" et cs[j] <> car(10) et cs[j] <> car(9) et cs[j] <> car(13)
      inserer(nom, cs[j])
      j += 1
    fintantque
    locale el = {n = joindre(nom, ""), a = {}, e = {}}
    locale ferme = faux
    tantque j <= n
      locale d = cs[j]
      si d = ">"
        j += 1
        sortir
      finsi
      si d = "/" et cs[j + 1] = ">"
        ferme = vrai
        j += 2
        sortir
      finsi
      si d = " " ou d = car(10) ou d = car(9) ou d = car(13)
        j += 1
        boucler
      finsi
      locale an = {}
      tantque j <= n et cs[j] <> "=" et cs[j] <> " " et cs[j] <> ">" et cs[j] <> "/"
        inserer(an, cs[j])
        j += 1
      fintantque
      tantque j <= n et cs[j] <> '"' et cs[j] <> "'" et cs[j] <> ">"
        j += 1
      fintantque
      si cs[j] = '"' ou cs[j] = "'"
        locale q = cs[j]
        j += 1
        locale av = {}
        tantque j <= n et cs[j] <> q
          inserer(av, cs[j])
          j += 1
        fintantque
        j += 1
        el.a[joindre(an, "")] = XML_ENTITES(joindre(av, ""))
      sinon
        el.a[joindre(an, "")] = ""
      finsi
    fintantque
    inserer(pile[#pile].e, el)
    si non ferme
      inserer(pile, el)
    finsi
    i = j
  fintantque
retourner racine

fonction XML_ENTITES(s)
  si non contient(s, "&")
    retourner s
  finsi
  s = remplacertexte(s, "&lt;", "<")
  s = remplacertexte(s, "&gt;", ">")
  s = remplacertexte(s, "&quot;", '"')
  s = remplacertexte(s, "&apos;", "'")
  && entités numériques
  tantque contient(s, "&#")
    locale p = position("&#", s)
    locale q = p + 2
    locale num = ""
    tantque q <= #s et souschaine(s, q, 1) <> ";" et q - p < 10
      num = num + souschaine(s, q, 1)
      q += 1
    fintantque
    locale v = nul
    si gauche(num, 1) = "x" ou gauche(num, 1) = "X"
      v = nombre("0x" + souschaine(num, 2))
    sinon
      v = nombre(num)
    finsi
    si v = nul
      s = gauche(s, p - 1) + "#" + souschaine(s, p + 2)
    sinon
      s = gauche(s, p - 1) + car(v) + souschaine(s, q + 1)
    finsi
  fintantque
  s = remplacertexte(s, "&amp;", "&")
retourner s

fonction XML_ENFANTS(el, nom)
  && enfants (éléments) d'un nom donné ; nom = nul : tous les éléments
  locale r = {}
  pour chaque x dans el.e ou {}
    si type(x) = "table" et (nom = nul ou x.n = nom)
      inserer(r, x)
    finsi
  suivant
retourner r

fonction XML_PREMIER(el, nom)
  pour chaque x dans el.e ou {}
    si type(x) = "table" et x.n = nom
      retourner x
    finsi
  suivant
retourner nul

fonction XML_CHERCHER(el, nom)
  && premier descendant de ce nom (en profondeur)
  si el = nul
    retourner nul
  finsi
  pour chaque x dans el.e ou {}
    si type(x) = "table"
      si x.n = nom
        retourner x
      finsi
      locale r = XML_CHERCHER(x, nom)
      si r <> nul
        retourner r
      finsi
    finsi
  suivant
retourner nul

fonction XML_TOUS(el, nom, r)
  && tous les descendants de ce nom
  r = r ou {}
  pour chaque x dans el.e ou {}
    si type(x) = "table"
      si x.n = nom
        inserer(r, x)
      finsi
      XML_TOUS(x, nom, r)
    finsi
  suivant
retourner r

fonction XML_TEXTE(el)
  && texte brut d'un élément (text:s, text:tab et text:line-break compris)
  si type(el) = "chaine"
    retourner el
  finsi
  locale r = {}
  pour chaque x dans el.e ou {}
    si type(x) = "chaine"
      inserer(r, x)
    sinonsi x.n = "text:s"
      inserer(r, REPETER(" ", nombre(x.a["text:c"] ou "1") ou 1))
    sinonsi x.n = "text:tab"
      inserer(r, car(9))
    sinonsi x.n = "text:line-break"
      inserer(r, car(10))
    sinonsi x.n <> "text:note" et x.n <> "office:annotation"
      inserer(r, XML_TEXTE(x))
    finsi
  suivant
retourner joindre(r, "")

&& ------------------------------------------------------------------ paquet ODF : écriture

fonction ODF_MANIFESTE(mimetype, fichiers)
  locale l = {'<?xml version="1.0" encoding="UTF-8"?>', '<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0" manifest:version="1.3">', ;
              ' <manifest:file-entry manifest:full-path="/" manifest:version="1.3" manifest:media-type="' + mimetype + '"/>'}
  pour chaque f dans fichiers
    inserer(l, ' <manifest:file-entry manifest:full-path="' + XESC(f.nom) + '" manifest:media-type="' + f.type + '"/>')
  suivant
  inserer(l, "</manifest:manifest>")
retourner joindre(l, car(10))

fonction ODF_META(props, generateur)
  props = props ou {}
  locale l = {'<?xml version="1.0" encoding="UTF-8"?>', ;
              '<office:document-meta xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:meta="urn:oasis:names:tc:opendocument:xmlns:meta:1.0" xmlns:dc="http://purl.org/dc/elements/1.1/" office:version="1.3">', ;
              "<office:meta>", "<meta:generator>" + XESC(generateur) + "</meta:generator>"}
  si props.titre <> nul et props.titre <> ""
    inserer(l, "<dc:title>" + XESC(props.titre) + "</dc:title>")
  finsi
  si props.sujet <> nul et props.sujet <> ""
    inserer(l, "<dc:subject>" + XESC(props.sujet) + "</dc:subject>")
  finsi
  si props.auteur <> nul et props.auteur <> ""
    inserer(l, "<meta:initial-creator>" + XESC(props.auteur) + "</meta:initial-creator>")
    inserer(l, "<dc:creator>" + XESC(props.auteur) + "</dc:creator>")
  finsi
  si props.commentaires <> nul et props.commentaires <> ""
    inserer(l, "<dc:description>" + XESC(props.commentaires) + "</dc:description>")
  finsi
  si props.motscles <> nul et props.motscles <> ""
    pour chaque m dans decouper(props.motscles, ",")
      si rogner(m) <> ""
        inserer(l, "<meta:keyword>" + XESC(rogner(m)) + "</meta:keyword>")
      finsi
    suivant
  finsi
  locale d = remplacertexte(maintenant(), " ", "T")
  inserer(l, "<meta:creation-date>" + XESC(props.cree ou d) + "</meta:creation-date>")
  inserer(l, "<dc:date>" + d + "</dc:date>")
  si props.statistiques <> nul
    inserer(l, props.statistiques)
  finsi
  inserer(l, "</office:meta></office:document-meta>")
retourner joindre(l, car(10))

fonction ODF_LIRE_META(arch)
  && propriétés du document (meta.xml)
  locale p = {titre = "", sujet = "", auteur = "", motscles = "", commentaires = ""}
  si non arch:existe("meta.xml")
    retourner p
  finsi
  locale x = XML_ANALYSER(arch:lire("meta.xml"))
  locale t = XML_CHERCHER(x, "dc:title")
  si t <> nul
    p.titre = XML_TEXTE(t)
  finsi
  t = XML_CHERCHER(x, "dc:subject")
  si t <> nul
    p.sujet = XML_TEXTE(t)
  finsi
  t = XML_CHERCHER(x, "meta:initial-creator") ou XML_CHERCHER(x, "dc:creator")
  si t <> nul
    p.auteur = XML_TEXTE(t)
  finsi
  t = XML_CHERCHER(x, "dc:description")
  si t <> nul
    p.commentaires = XML_TEXTE(t)
  finsi
  locale mots = {}
  pour chaque k dans XML_TOUS(x, "meta:keyword")
    inserer(mots, XML_TEXTE(k))
  suivant
  p.motscles = joindre(mots, ", ")
  t = XML_CHERCHER(x, "meta:creation-date")
  si t <> nul
    p.cree = XML_TEXTE(t)
  finsi
retourner p

procedure ODF_ECRIRE(chemin, mimetype, parties)
  && parties : liste de {nom, contenu, type} ; « mimetype » est écrit en premier, sans compression
  locale w = archive.creer(chemin, {format = "zip", niveau = 0})
  w:ajoutertexte("mimetype", mimetype)
  locale entrees = {}
  pour chaque p dans parties
    w:ajoutertexte(p.nom, p.contenu)
    inserer(entrees, {nom = p.nom, type = p.type ou "text/xml"})
  suivant
  w:ajoutertexte("META-INF/manifest.xml", ODF_MANIFESTE(mimetype, entrees))
  w:fermer()
retourner

fonction ODF_OUVRIR(chemin, attendu)
  && ouvre un paquet ODF ; vérifie le type (mimetype)
  locale a = archive.ouvrir(chemin)
  si non a:existe("content.xml")
    erreur "« " + fichier.nom(chemin) + " » n'est pas un document OpenDocument (content.xml absent)."
  finsi
  locale mt = a:lire("mimetype") ou ""
  si attendu <> nul et mt <> "" et non contient(mt, attendu)
    erreur "« " + fichier.nom(chemin) + " » est de type " + mt + ", et non " + attendu + "."
  finsi
retourner a

&& ------------------------------------------------------------------ longueurs ODF

fonction LONGUEUR_PT(s, defaut)
  && « 2.5cm », « 12pt », « 0.5in », « 10mm », « 1.2em » → points
  si s = nul ou s = ""
    retourner defaut
  finsi
  s = minuscule(rogner(s))
  locale unites = {{"cm", 28.3464567}, {"mm", 2.83464567}, {"in", 72}, {"pt", 1}, {"pc", 12}, {"px", 0.75}}
  pour chaque u dans unites
    si finitpar(s, u[1])
      locale v = nombre(gauche(s, #s - #u[1]))
      si v = nul
        retourner defaut
      finsi
      retourner v * u[2]
    finsi
  suivant
  locale v = nombre(s)
  si v = nul
    retourner defaut
  finsi
retourner v

fonction CM(pt)
  && points → « 2.5cm »
retourner chaine(arrondi(pt / 28.3464567 * 1000) / 1000) + "cm"

fonction PT(v)
retourner chaine(arrondi(v * 100) / 100) + "pt"

&& ------------------------------------------------------------------ espaces de noms

fonction ODF_NS()
retourner 'xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" ' + ;
       'xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" xmlns:table="urn:oasis:names:tc:opendocument:xmlns:table:1.0" ' + ;
       'xmlns:draw="urn:oasis:names:tc:opendocument:xmlns:drawing:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" ' + ;
       'xmlns:xlink="http://www.w3.org/1999/xlink" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:meta="urn:oasis:names:tc:opendocument:xmlns:meta:1.0" ' + ;
       'xmlns:number="urn:oasis:names:tc:opendocument:xmlns:datastyle:1.0" xmlns:svg="urn:oasis:names:tc:opendocument:xmlns:svg-compatible:1.0" ' + ;
       'xmlns:of="urn:oasis:names:tc:opendocument:xmlns:of:1.2" xmlns:loext="urn:org:documentfoundation:names:experimental:office:xmlns:loext:1.0" office:version="1.3"'

fonction ODF_POLICES_DECL()
  && déclarations des polices de la suite
  locale l = {"<office:font-face-decls>"}
  pour chaque p dans POLICES()
    locale inf = POLICE_INFO(p) ou {}
    locale fam = sisinon(inf.chassefixe, "modern", sisinon(inf.empattements, "roman", "swiss"))
    inserer(l, '<style:font-face style:name="' + XESC(p) + '" svg:font-family="' + XESC("'" + p + "'") + '" style:font-family-generic="' + fam + '" style:font-pitch="' + sisinon(inf.chassefixe, "fixed", "variable") + '"/>')
  suivant
  inserer(l, "</office:font-face-decls>")
retourner joindre(l, "")
