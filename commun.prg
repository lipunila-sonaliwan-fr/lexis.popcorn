&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn : utilitaires communs (touches, dates, nombres, couleurs, polices, copie profonde, réglages)

&& ------------------------------------------------------------------ clavier

&& codes des touches (SDL)
fonction TOUCHES()
retourner {entree = 13, echap = 27, retour = 8, tab = 9, suppr = 127, droite = 1073741903, gauche = 1073741904, ;
           bas = 1073741905, haut = 1073741906, debut = 1073741898, fin = 1073741901, pageh = 1073741899, ;
           pageb = 1073741902, f1 = 1073741882, f2 = 1073741883, f5 = 1073741886, f7 = 1073741888, f9 = 1073741890, ;
           pave_entree = 1073741912}

&& modificateurs : {cmd, maj, alt} (Cmd sur macOS, Ctrl ailleurs)
fonction MODS(ev)
  locale m = sisinon(ev = nul ou ev.modificateurs = nul, 0, ev.modificateurs)
  locale ctrl = (m % 256) >= 64
  locale gui = (m % 2048) >= 1024
  locale maj = (m % 4) >= 1
  locale alt = (m % 1024) >= 256
retourner {cmd = ctrl ou gui, maj = maj, alt = alt}

&& ------------------------------------------------------------------ textes

fonction XESC(s)
  && échappement XML (texte et attributs)
  s = chaine(s)
  si non contient(s, "&") et non contient(s, "<") et non contient(s, ">") et non contient(s, '"')
    retourner s
  finsi
retourner remplacertexte(remplacertexte(remplacertexte(remplacertexte(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), '"', "&quot;")

fonction PLURIEL(n, mot, pluriel)
  si n = 1 ou n = 0
    retourner n + " " + mot
  finsi
retourner n + " " + (pluriel ou mot + "s")

fonction REPETER(s, n)
  si n <= 0
    retourner ""
  finsi
retourner repliquer(s, n)

fonction NOMBRE_FR(s)
  && « 1 234,5 » ou « 1234.5 » → 1234.5 ; nul si ce n'est pas un nombre
  si s = nul
    retourner nul
  finsi
  si type(s) = "nombre"
    retourner s
  finsi
  locale t = rogner(chaine(s))
  si t = ""
    retourner nul
  finsi
  t = remplacertexte(remplacertexte(remplacertexte(t, " ", ""), car(160), ""), car(8239), "")
  si contient(t, ",") et non contient(t, ".")
    t = remplacertexte(t, ",", ".")
  finsi
  si contient(t, "x") ou contient(t, "X")
    retourner nul
  finsi
  locale c1 = gauche(t, 1)
  si non contient("0123456789.-+", c1)
    retourner nul
  finsi
retourner nombre(t)

fonction FMT_NOMBRE(v, dec, milliers)
  && 1234.5 → « 1 234,50 » (dec décimales ; milliers = vrai : séparateur d'espace fine)
  si type(v) <> "nombre"
    retourner chaine(v)
  finsi
  si v <> v
    retourner "#NOMBRE!"
  finsi
  locale neg = v < 0
  locale a = abs(v)
  locale s = ""
  si dec = nul
    && général : jusqu'à 10 chiffres significatifs, sans zéros inutiles
    si a <> 0 et (a >= 1e15 ou a < 1e-9)
      retourner remplacertexte(chaine(v), ".", ",")
    finsi
    s = chaine(arrondi(a * 1e10) / 1e10)
    si contient(s, "e")
      retourner remplacertexte(chaine(v), ".", ",")
    finsi
  sinon
    s = chaine(a, 1, dec)
  finsi
  locale ent = s, frac = ""
  locale p = position(".", s)
  si p > 0
    ent = gauche(s, p - 1)
    frac = souschaine(s, p + 1)
  finsi
  si milliers et #ent > 3
    locale r = ""
    locale n = #ent
    pour i = 1 a n
      r = r + souschaine(ent, i, 1)
      si (n - i) % 3 = 0 et i < n
        r = r + car(160)
      finsi
    suivant
    ent = r
  finsi
  s = ent
  si frac <> ""
    s = s + "," + frac
  finsi
  si neg et s <> "0"
    s = "-" + s
  finsi
retourner s

&& ------------------------------------------------------------------ dates (jours depuis le 1970-01-01)

fonction JOURS(a, m, j)
  locale y = a - sisinon(m <= 2, 1, 0)
  locale ere = plancher(y / 400)
  locale yoe = y - ere * 400
  locale mp = (m + 9) % 12
  locale doy = entier((153 * mp + 2) / 5) + j - 1
  locale doe = yoe * 365 + entier(yoe / 4) - entier(yoe / 100) + doy
retourner ere * 146097 + doe - 719468

fonction CIVIL(n)
  && jours → {a, m, j}
  locale z = n + 719468
  locale ere = plancher(z / 146097)
  locale doe = z - ere * 146097
  locale yoe = entier((doe - entier(doe / 1460) + entier(doe / 36524) - entier(doe / 146096)) / 365)
  locale y = yoe + ere * 400
  locale doy = doe - (365 * yoe + entier(yoe / 4) - entier(yoe / 100))
  locale mp = entier((5 * doy + 2) / 153)
  locale j = doy - entier((153 * mp + 2) / 5) + 1
  locale m = sisinon(mp < 10, mp + 3, mp - 9)
retourner {a = sisinon(m <= 2, y + 1, y), m = m, j = j}

fonction AUJOURDHUI()
  && jours depuis 1970 (date locale)
  locale d = date()
retourner JOURS(nombre(gauche(d, 4)), nombre(souschaine(d, 6, 2)), nombre(souschaine(d, 9, 2)))

fonction MINUTES_MAINTENANT()
  locale h = heure()
retourner nombre(gauche(h, 2)) * 60 + nombre(souschaine(h, 4, 2))

fonction JOUR_SEMAINE(n)
  && 0 = lundi … 6 = dimanche
retourner (n + 3) % 7

fonction NOMS_JOURS()
retourner {"lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"}

fonction NOMS_MOIS()
retourner {"janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"}

fonction ISO_DATE(n)
  locale c = CIVIL(n)
retourner c.a + "-" + Z2(c.m) + "-" + Z2(c.j)

fonction DATE_FR(n)
  locale c = CIVIL(n)
retourner Z2(c.j) + "/" + Z2(c.m) + "/" + c.a

fonction DATE_LONGUE(n)
  locale c = CIVIL(n)
retourner NOMS_JOURS()[JOUR_SEMAINE(n) + 1] + " " + c.j + sisinon(c.j = 1, "er", "") + " " + NOMS_MOIS()[c.m] + " " + c.a

fonction Z2(n)
retourner sisinon(n < 10, "0" + n, "" + n)

fonction HHMM(minutes)
  minutes = entier(minutes)
retourner Z2(entier(minutes / 60)) + ":" + Z2(minutes % 60)

fonction LIRE_DATE(s)
  && « 25/12/2026 », « 2026-12-25 », « 25/12 » (année courante) → jours ; nul sinon
  si s = nul
    retourner nul
  finsi
  s = rogner(chaine(s))
  si #s >= 10 et souschaine(s, 5, 1) = "-"
    locale a = nombre(gauche(s, 4)), m = nombre(souschaine(s, 6, 2)), j = nombre(souschaine(s, 9, 2))
    si a <> nul et m <> nul et j <> nul et m >= 1 et m <= 12 et j >= 1 et j <= 31
      retourner JOURS(a, m, j)
    finsi
    retourner nul
  finsi
  locale p = decouper(remplacertexte(remplacertexte(s, ".", "/"), "-", "/"), "/")
  si #p >= 2
    locale j = nombre(p[1]), m = nombre(p[2])
    locale a = CIVIL(AUJOURDHUI()).a
    si #p >= 3
      a = nombre(p[3])
      si a <> nul et a < 100
        a = a + 2000
      finsi
    finsi
    si j <> nul et m <> nul et a <> nul et m >= 1 et m <= 12 et j >= 1 et j <= 31
      retourner JOURS(a, m, j)
    finsi
  finsi
retourner nul

fonction LIRE_HEURE(s)
  && « 14:30 », « 14h30 », « 9h » → minutes ; nul sinon
  si s = nul
    retourner nul
  finsi
  s = minuscule(rogner(chaine(s)))
  s = remplacertexte(s, "h", ":")
  locale p = decouper(s, ":")
  locale h = nombre(p[1])
  locale m = 0
  si #p >= 2 et p[2] <> ""
    m = nombre(p[2])
  finsi
  si h = nul ou m = nul ou h < 0 ou h > 24 ou m < 0 ou m > 59
    retourner nul
  finsi
retourner h * 60 + m

fonction PAQUES(a)
  && dimanche de Pâques (algorithme de Butcher) → jours
  locale g = a % 19
  locale c = entier(a / 100)
  locale h = (c - entier(c / 4) - entier((8 * c + 13) / 25) + 19 * g + 15) % 30
  locale i = h - entier(h / 28) * (1 - entier(h / 28) * entier(29 / (h + 1)) * entier((21 - g) / 11))
  locale j = (a + entier(a / 4) + i + 2 - c + entier(c / 4)) % 7
  locale l = i - j
  locale m = 3 + entier((l + 40) / 44)
  locale d = l + 28 - 31 * entier(m / 4)
retourner JOURS(a, m, d)

fonction FERIES(a)
  && jours fériés en France : liste de {jour, nom}
  locale p = PAQUES(a)
  locale l = {}
  inserer(l, {jour = JOURS(a, 1, 1), nom = "Jour de l'An"})
  inserer(l, {jour = p + 1, nom = "Lundi de Pâques"})
  inserer(l, {jour = JOURS(a, 5, 1), nom = "Fête du Travail"})
  inserer(l, {jour = JOURS(a, 5, 8), nom = "Victoire 1945"})
  inserer(l, {jour = p + 39, nom = "Ascension"})
  inserer(l, {jour = p + 50, nom = "Lundi de Pentecôte"})
  inserer(l, {jour = JOURS(a, 7, 14), nom = "Fête nationale"})
  inserer(l, {jour = JOURS(a, 8, 15), nom = "Assomption"})
  inserer(l, {jour = JOURS(a, 11, 1), nom = "Toussaint"})
  inserer(l, {jour = JOURS(a, 11, 11), nom = "Armistice 1918"})
  inserer(l, {jour = JOURS(a, 12, 25), nom = "Noël"})
retourner l

fonction JOURS_DANS_MOIS(a, m)
  si m = 12
    retourner JOURS(a + 1, 1, 1) - JOURS(a, 12, 1)
  finsi
retourner JOURS(a, m + 1, 1) - JOURS(a, m, 1)

&& ------------------------------------------------------------------ couleurs et polices

fonction PALETTE_COULEURS()
  && les 16 couleurs de base, puis des teintes douces (surlignage, trames)
retourner {"#000000", "#7F7F7F", "#880015", "#ED1C24", "#FF7F27", "#FFC90E", "#22B14C", "#00A2E8", "#3F48CC", "#A349A4", ;
           "#FFFFFF", "#C3C3C3", "#B97A57", "#FFAEC9", "#FFF200", "#B5E61D", "#99D9EA", "#7092BE", "#C8BFE7", "#1F4E79"}

fonction NOMS_COULEURS()
retourner {"Noir", "Gris", "Bordeaux", "Rouge", "Orange", "Or", "Vert", "Turquoise", "Indigo", "Violet", ;
           "Blanc", "Gris clair", "Brun", "Rose", "Jaune", "Vert clair", "Bleu ciel", "Bleu-gris", "Lavande", "Bleu nuit"}

fonction POLICE_STANDARD()
  && police du style Normal (« Standard » en OpenDocument)
retourner "Poppins Light"

fonction TAILLE_STANDARD()
retourner 12

fonction POLICES()
  && familles disponibles, d'après le contenu du dossier ttf (publication.polices())
  si APP.polices = nul
    POLICES_CHARGER()
  finsi
retourner APP.polices

procedure POLICES_CHARGER()
  locale noms = {}
  locale info = {}
  essayer
    pour chaque p dans pub.polices()
      inserer(noms, p.nom)
      info[minuscule(p.nom)] = p
    suivant
  capturer e
    noms = {}
  finessayer
  si #noms = 0
    && runtime sans publication.polices() : polices livrées avec wdlexis+
    noms = {"DejaVu Sans Mono", "Lora", "Poppins", "Poppins Light", "Poppins Medium"}
    pour chaque n dans noms
      info[minuscule(n)] = {nom = n, chassefixe = contient(n, "Mono"), empattements = n = "Lora"}
    suivant
  finsi
  APP.polices = noms
  APP.polices_info = info
retourner

fonction POLICE_INFO(nom)
  && {nom, famille, chassefixe, empattements, gras, italique} d'une famille disponible (nul sinon)
  POLICES()
retourner APP.polices_info[minuscule(chaine(nom ou ""))]

fonction POLICE_DISPONIBLE(nom)
  && la famille si elle est disponible, sinon nul
  locale i = POLICE_INFO(nom)
  si i = nul
    retourner nul
  finsi
retourner i.nom

fonction POLICE_EQUIVALENTE(n)
  && équivalent libre métriquement compatible d'une police de Microsoft Office (nul si absent)
  locale eqs = {{"calibri", {"Carlito"}}, {"cambria", {"Caladea"}}, ;
                  {"times", {"Liberation Serif", "Tinos"}}, {"arial", {"Liberation Sans", "Arimo"}}, ;
                  {"helvetica", {"Liberation Sans", "Arimo"}}, {"courier", {"Liberation Mono", "Cousine"}}}
  pour chaque e dans eqs
    si contient(n, e[1])
      pour chaque p dans e[2]
        si POLICE_DISPONIBLE(p) <> nul
          retourner POLICE_DISPONIBLE(p)
        finsi
      suivant
    finsi
  suivant
retourner nul

fonction POLICE_VALIDE(nom)
  && ramène une police quelconque (fichier importé) à l'une des polices disponibles
  si nom = nul ou nom = ""
    retourner "Poppins"
  finsi
  locale n = minuscule(chaine(nom))
  si POLICE_INFO(n) <> nul
    retourner POLICE_INFO(n).nom
  finsi
  && famille disponible dont le nom commence la police demandée (« Lora Bold » -> Lora) : la plus longue
  locale meilleure = nul
  pour chaque p dans POLICES()
    si commencepar(n, minuscule(p)) et (meilleure = nul ou #p > #meilleure)
      meilleure = p
    finsi
  suivant
  si meilleure <> nul
    retourner meilleure
  finsi
  && polices de Microsoft Office : équivalents libres de mêmes chasses s'ils ont été ajoutés au
  && dossier ttf (la mise en page d'un document Word est alors conservée)
  locale eq = POLICE_EQUIVALENTE(n)
  si eq <> nul
    retourner eq
  finsi
  si contient(n, "mono") ou contient(n, "courier") ou contient(n, "consol") ou contient(n, "code") ou contient(n, "julia")
    retourner POLICE_DISPONIBLE("DejaVu Sans Mono") ou "DejaVu Sans Mono"
  finsi
  si contient(n, "lora") ou (contient(n, "serif") et non contient(n, "sans")) ou contient(n, "times") ou contient(n, "georgia") ou contient(n, "garamond") ou contient(n, "cambria") ou contient(n, "roman") ou contient(n, "book")
    si non contient(n, "lora") et POLICE_DISPONIBLE("Source Serif 4") <> nul
      retourner "Source Serif 4"
    finsi
    retourner POLICE_DISPONIBLE("Lora") ou "Lora"
  finsi
  si contient(n, "arial") ou contient(n, "helvetica") ou contient(n, "segoe") ou contient(n, "verdana") ou contient(n, "tahoma") ou contient(n, "calibri") ou contient(n, "open sans") ou contient(n, "noto sans") ou contient(n, "lato")
    retourner POLICE_DISPONIBLE("Fira Sans") ou POLICE_DISPONIBLE("Source Sans 3") ou "Poppins"
  finsi
  si contient(n, "light") ou contient(n, "léger") ou contient(n, "thin")
    retourner "Poppins Light"
  finsi
  si contient(n, "medium")
    retourner "Poppins Medium"
  finsi
retourner "Poppins"

fonction TAILLES()
retourner {"8", "9", "10", "11", "12", "14", "16", "18", "20", "22", "24", "28", "32", "36", "48", "72"}

&& ------------------------------------------------------------------ tables

fonction COPIE(v)
  && copie profonde (sans métatables)
  si type(v) <> "table"
    retourner v
  finsi
  locale r = {}
  pour chaque k, x dans v
    r[k] = COPIE(x)
  suivant
retourner r

fonction INDEX_DE(l, v)
  pour i = 1 a #l
    si l[i] = v
      retourner i
    finsi
  suivant
retourner 0

fonction BORNER(v, a, b)
  si v < a
    retourner a
  finsi
  si v > b
    retourner b
  finsi
retourner v

&& ------------------------------------------------------------------ fichiers

fonction DOSSIER_ETABLI()
  locale d = fichier.joindre(fichier.dossierperso(), "Popcorn")
  si non fichier.existe(d)
    fichier.creerdossier(d)
  finsi
retourner d

fonction DOSSIER_DOCUMENTS()
  si REG <> nul et REG.dossier <> nul et REG.dossier <> "" et fichier.existe(REG.dossier)
    retourner REG.dossier
  finsi
  locale d = fichier.joindre(DOSSIER_ETABLI(), "Documents")
  si non fichier.existe(d)
    fichier.creerdossier(d)
  finsi
retourner d

fonction EXTENSION(chemin)
  locale n = minuscule(fichier.nom(chemin))
  locale p = 0
  pour i = #n a 1 pas -1
    si souschaine(n, i, 1) = "."
      p = i
      sortir
    finsi
  suivant
  si p = 0
    retourner ""
  finsi
retourner souschaine(n, p + 1)

fonction SANS_EXTENSION(nom)
  locale p = 0
  pour i = #nom a 1 pas -1
    si souschaine(nom, i, 1) = "."
      p = i
      sortir
    finsi
  suivant
  si p <= 1
    retourner nom
  finsi
retourner gauche(nom, p - 1)

fonction AVEC_EXTENSION(chemin, ext)
  si EXTENSION(chemin) = ext
    retourner chemin
  finsi
retourner chemin + "." + ext

&& ------------------------------------------------------------------ réglages

fonction FICHIER_REGLAGES()
retourner fichier.joindre(DOSSIER_ETABLI(), "reglages.json")

fonction LIRE_REGLAGES()
  locale r = {sombre = vrai, recents = {}, historique = {}, projets = {}, feries = vrai, rappels = vrai, ;
              unite = "cm", auteur = "", dossier = "", zoom_texte = 100, police_defaut = "Poppins Light", taille_defaut = 12, ;
              ortho_auto = vrai, dico_perso = {}, remede = ""}
  locale p = FICHIER_REGLAGES()
  si fichier.existe(p)
    essayer
      pour chaque k, v dans dejson(fichier.lire(p))
        r[majuscule(k)] = v
      suivant
    capturer e
    finessayer
  finsi
retourner r

procedure ECRIRE_REGLAGES
  essayer
    fichier.ecrire(FICHIER_REGLAGES(), json(REG))
  capturer e
  finessayer
retourner

procedure HISTORIQUE_AJOUTER(chemin, genre, titre)
  && fichiers récents (lanceur de tâches et menu Fichier)
  si chemin = nul ou chemin = ""
    retourner
  finsi
  locale h = {}
  inserer(h, {chemin = chemin, genre = genre, titre = titre ou fichier.nom(chemin), date = maintenant()})
  pour chaque x dans REG.historique ou {}
    si x.chemin <> chemin et #h < 60
      inserer(h, x)
    finsi
  suivant
  REG.historique = h
  ECRIRE_REGLAGES()
retourner

fonction GENRE_DE_FICHIER(chemin)
  locale e = EXTENSION(chemin)
  si e = "odt" ou e = "ott" ou e = "txt" ou e = "md" ou e = "markdown" ou e = "html" ou e = "htm"
    retourner "texte"
  finsi
  si e = "ods" ou e = "ots" ou e = "csv" ou e = "tsv"
    retourner "tableur"
  finsi
  si e = "ics" ou e = "ical"
    retourner "calendrier"
  finsi
retourner nul

fonction ICONE_GENRE(g)
  faire cas
  cas g = "texte"
    retourner "¶"
  cas g = "tableur"
    retourner "▦"
  cas g = "base"
    retourner "☰"
  cas g = "calendrier"
    retourner "◷"
  fincas
retourner "◆"

fonction NOM_GENRE(g)
  faire cas
  cas g = "texte"
    retourner "Traitement de texte"
  cas g = "tableur"
    retourner "Tableur"
  cas g = "base"
    retourner "Base de données"
  cas g = "calendrier"
    retourner "Calendrier"
  fincas
retourner "Document"

fonction CM_DE(pt)
  && points → centimètres (nombre)
retourner arrondi((pt ou 0) / 28.3464567, 2)

fonction PT_DE_CM(cm)
  && centimètres → points (nombre)
retourner (cm ou 0) * 28.3464567

procedure OUVRIR_EXTERNE(f)
  && ouvre un fichier avec l'application du système (lecteur PDF pour imprimer…)
  locale pl = systeme.plateforme()
  essayer
    faire cas
    cas pl = "macosx"
      systeme.executer('open "' + f + '"')
    cas pl = "windows"
      systeme.executer('start "" "' + f + '"')
    autrement
      systeme.executer('xdg-open "' + f + '" >/dev/null 2>&1 &')
    fincas
  capturer e
    STATUT("Ouverture impossible : " + chaine(e))
  finessayer
retourner
