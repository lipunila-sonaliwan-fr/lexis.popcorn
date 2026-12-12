&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Tableur : commandes (édition, format, insertion, tri, séries, somme automatique, feuilles,
&& recherche), impression PDF, CSV, modèles, registre des commandes

&& ------------------------------------------------------------------ sélection

fonction TB_SEL_UTILE(f)
  && sélection bornée à la zone utilisée (colonnes ou lignes entières)
  locale s = f.sel
  locale e = TB_ETENDUE(f)
retourner {r1 = s.r1, c1 = s.c1, r2 = sisinon(s.r2 > 100000, max(s.r1, e.r), s.r2), c2 = sisinon(s.c2 >= 1024, max(s.c1, e.c), s.c2)}

procedure TB_POUR_SEL(cle, valeur)
  && met une propriété de format sur toutes les cellules de la sélection
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      si cel.fmt = nul
        cel.fmt = {}
      finsi
      cel.fmt[majuscule(cle)] = valeur
    suivant
  suivant
  TB_MODIFIE()
retourner

fonction TB_FMT_ACTIF(cle)
  locale f = TB_F()
  locale cel = TB_CEL(f, f.sel.r, f.sel.c)
  si cel = nul ou cel.fmt = nul
    retourner nul
  finsi
retourner cel.fmt[majuscule(cle)]

procedure TB_BASCULE(cle)
  TB_POUR_SEL(cle, sisinon(TB_FMT_ACTIF(cle) = vrai, nul, vrai))
retourner

procedure TB_CMD_GRAS(ev)
  TB_BASCULE("g")
retourner
procedure TB_CMD_ITALIQUE(ev)
  TB_BASCULE("i")
retourner
procedure TB_CMD_SOULIGNE(ev)
  TB_BASCULE("s")
retourner
procedure TB_CMD_AL_G(ev)
  TB_POUR_SEL("al", "g")
retourner
procedure TB_CMD_AL_C(ev)
  TB_POUR_SEL("al", "c")
retourner
procedure TB_CMD_AL_D(ev)
  TB_POUR_SEL("al", "d")
retourner

procedure TB_FORMAT_NUM(num, dec, autres)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      si cel.fmt = nul
        cel.fmt = {}
      finsi
      cel.fmt.num = num
      cel.fmt.dec = dec
      pour chaque k, v dans autres ou {}
        cel.fmt[k] = v
      suivant
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_MONETAIRE(ev)
  TB_FORMAT_NUM("monetaire", 2, nul)
retourner
procedure TB_CMD_POURCENT(ev)
  TB_FORMAT_NUM("pourcent", 0, nul)
retourner
procedure TB_CMD_MILLIERS(ev)
  TB_FORMAT_NUM("nombre", 2, {MILLIERS = vrai})
retourner

procedure TB_CMD_DECIMALES(delta)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      si cel.fmt = nul
        cel.fmt = {}
      finsi
      si cel.fmt.num = nul ou cel.fmt.num = "general"
        cel.fmt.num = "nombre"
        cel.fmt.milliers = faux
        cel.fmt.dec = sisinon(type(cel.val) = "nombre" et cel.val <> entier(cel.val), 2, 0)
      finsi
      cel.fmt.dec = BORNER((cel.fmt.dec ou 2) + delta, 0, 10)
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_DEC_PLUS(ev)
  TB_CMD_DECIMALES(1)
retourner
procedure TB_CMD_DEC_MOINS(ev)
  TB_CMD_DECIMALES(-1)
retourner

procedure TB_CMD_BORDURES(ev)
  && contour de la sélection
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      si cel.fmt = nul
        cel.fmt = {}
      finsi
      locale b = cel.fmt.bord ou {}
      b.h = b.h ou r = s.r1
      b.b = b.b ou r = s.r2
      b.g = b.g ou c = s.c1
      b.d = b.d ou c = s.c2
      cel.fmt.bord = b
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_TRAME(ev)
  locale c = CHOISIR_COULEUR("Couleur de fond (Blanc : aucune)", "#FFF2CC")
  si c <> nul
    TB_POUR_SEL("fond", sisinon(c = "#FFFFFF", nul, c))
  finsi
  TBW.saisie:focus()
retourner

&& ------------------------------------------------------------------ format des cellules

fonction TB_FORMATS_NUM()
retourner {{"Standard", "general", nul}, {"Nombre", "nombre", nul}, {"Monétaire (€)", "monetaire", nul}, {"Pourcentage", "pourcent", nul}, ;
           {"Scientifique", "scientifique", nul}, {"Fraction", "fraction", nul}, {"Date (31/12/2026)", "date", "court"}, ;
           {"Date longue", "date", "long"}, {"Mois et année", "date", "mois"}, {"Date ISO (2026-12-31)", "date", "iso"}, ;
           {"Heure (14:30)", "heure", nul}, {"Heure (14:30:15)", "heure", "s"}, {"Texte", "texte", nul}}

procedure TB_CMD_FORMAT_CELLULES(ev)
  locale fm = COPIE(TB_FMT_ACTIF_TOUT())
  locale noms = {}
  locale actuel = "Standard"
  pour chaque x dans TB_FORMATS_NUM()
    inserer(noms, x[1])
    si x[2] = (fm.num ou "general") et (x[3] = nul ou x[3] = fm.style ou (x[3] = "s" et fm.secondes))
      actuel = x[1]
    finsi
  suivant
  FORMULAIRE("Format des cellules", { ;
    {cle = "t1", libelle = "Nombre", genre = "titre"}, ;
    {cle = "num", libelle = "Format", genre = "combo", choix = noms, valeur = actuel}, ;
    {cle = "dec", libelle = "Décimales", genre = "nombre", valeur = fm.dec ou 2}, ;
    {cle = "milliers", libelle = "Séparateur de milliers", genre = "case", valeur = fm.milliers <> faux}, ;
    {cle = "rouge", libelle = "Nombres négatifs en rouge", genre = "case", valeur = fm.rouge = vrai}, ;
    {cle = "t2", libelle = "Alignement et police", genre = "titre"}, ;
    {cle = "al", libelle = "Alignement horizontal", genre = "radio", choix = {"Standard", "Gauche", "Centré", "Droite"}, valeur = max(1, INDEX_DE({"", "g", "c", "d"}, fm.al ou ""))}, ;
    {cle = "renvoi", libelle = "Texte", genre = "case", texte = "ne pas déborder sur les cellules voisines", valeur = fm.renvoi = vrai}, ;
    {cle = "police", libelle = "Police", genre = "combo", choix = POLICES(), valeur = fm.police ou "Poppins"}, ;
    {cle = "taille", libelle = "Taille", genre = "combo", choix = TAILLES(), valeur = "" + (fm.taille ou 10)}, ;
    {cle = "g", libelle = "Gras", genre = "case", valeur = fm.g = vrai}, ;
    {cle = "i", libelle = "Italique", genre = "case", valeur = fm.i = vrai}, ;
    {cle = "s", libelle = "Souligné", genre = "case", valeur = fm.s = vrai}, ;
    {cle = "coul", libelle = "Couleur du texte", genre = "couleur", valeur = fm.coul ou "#111827"}, ;
    {cle = "t3", libelle = "Bordure et trame", genre = "titre"}, ;
    {cle = "bord", libelle = "Bordure", genre = "combo", choix = {"Inchangée", "Aucune", "Contour", "Toutes les cellules", "Trait épais en bas", "Double en bas (total)"}, valeur = "Inchangée"}, ;
    {cle = "fond", libelle = "Trame", genre = "combo", choix = {"Inchangée", "Aucune", "Jaune pâle", "Bleu pâle", "Vert pâle", "Gris", "Orange pâle"}, valeur = "Inchangée"} ;
  }, @TB_CMD_FORMAT_CELLULES_OK, 560, 720)
retourner

fonction TB_FMT_ACTIF_TOUT()
  locale f = TB_F()
  locale cel = TB_CEL(f, f.sel.r, f.sel.c)
  si cel = nul ou cel.fmt = nul
    retourner {}
  finsi
retourner cel.fmt

procedure TB_CMD_FORMAT_CELLULES_OK(v)
  locale f = TB_F()
  TB_MEMO()
  locale x = nul
  pour chaque fmt dans TB_FORMATS_NUM()
    si fmt[1] = v.num
      x = fmt
    finsi
  suivant
  locale fonds = {nul, "#FFF2CC", "#DDEBF7", "#E2EFDA", "#EDEDED", "#FCE4D6"}
  locale ifond = INDEX_DE({"Aucune", "Jaune pâle", "Bleu pâle", "Vert pâle", "Gris", "Orange pâle"}, v.fond)
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      locale fm = cel.fmt ou {}
      si x <> nul
        fm.num = x[2]
        fm.style = sisinon(x[2] = "date", x[3], nul)
        fm.secondes = sisinon(x[3] = "s", vrai, nul)
      finsi
      fm.dec = entier(v.dec ou 2)
      fm.milliers = v.milliers
      fm.rouge = sisinon(v.rouge, vrai, nul)
      fm.al = {nul, "g", "c", "d"}[v.al ou 1]
      fm.renvoi = sisinon(v.renvoi, vrai, nul)
      fm.police = sisinon(v.police = "Poppins", nul, POLICE_VALIDE(v.police))
      fm.taille = sisinon(NOMBRE_FR(v.taille) = 10, nul, NOMBRE_FR(v.taille))
      fm.g = sisinon(v.g, vrai, nul)
      fm.i = sisinon(v.i, vrai, nul)
      fm.s = sisinon(v.s, vrai, nul)
      fm.coul = sisinon(v.coul = "#111827", nul, v.coul)
      faire cas
      cas v.bord = "Aucune"
        fm.bord = nul
      cas v.bord = "Contour"
        fm.bord = {h = r = s.r1, b = r = s.r2, g = c = s.c1, d = c = s.c2}
      cas v.bord = "Toutes les cellules"
        fm.bord = {h = vrai, b = vrai, g = vrai, d = vrai}
      cas v.bord = "Trait épais en bas"
        fm.bord = {b = vrai, epais = vrai}
      cas v.bord = "Double en bas (total)"
        fm.bord = {h = vrai, b = vrai, epais = vrai}
      fincas
      si ifond > 0
        fm.fond = fonds[ifond]
      finsi
      cel.fmt = fm
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_LARGEUR(ev)
  locale f = TB_F()
  FORMULAIRE("Largeur de colonne", {{cle = "w", libelle = "Largeur (pixels)", genre = "nombre", valeur = TB_LARGEUR(f, f.sel.c)}}, @TB_CMD_LARGEUR_OK, 420, 150)
retourner

procedure TB_CMD_LARGEUR_OK(v)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour c = s.c1 a s.c2
    f.larg[c] = BORNER(entier(v.w ou 80), 8, 2000)
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_HAUTEUR(ev)
  locale f = TB_F()
  FORMULAIRE("Hauteur de ligne", {{cle = "h", libelle = "Hauteur (pixels)", genre = "nombre", valeur = TB_HAUTEUR(f, f.sel.r)}}, @TB_CMD_HAUTEUR_OK, 420, 150)
retourner

procedure TB_CMD_HAUTEUR_OK(v)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    f.haut[r] = BORNER(entier(v.h ou 21), 8, 400)
  suivant
  TB_MODIFIE()
retourner

procedure TB_AJUSTER_COLONNE(c)
  && largeur ajustée au contenu le plus long
  locale f = TB_F()
  locale m = 30
  pour chaque k, cel dans f.cel
    si k % 4096 = c
      locale fm = cel.fmt ou {}
      locale t = TB_FORMATER(cel.val, fm)
      m = max(m, TB_MESURE_APPROX(t, fm.police ou "Poppins", (fm.taille ou 10) * 1.3333, fm.g) + 12)
    finsi
  suivant
  f.larg[c] = min(600, entier(m))
  TB_MODIFIE()
retourner

procedure TB_CMD_AJUSTER(ev)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour c = s.c1 a s.c2
    TB_AJUSTER_COLONNE(c)
  suivant
retourner

&& ------------------------------------------------------------------ mise en forme automatique

procedure TB_CMD_AUTOFORMAT(ev)
  FORMULAIRE("Mise en forme automatique", { ;
    {cle = "style", libelle = "Style", genre = "combo", choix = {"Classique bleu", "Vert", "Orange", "Sobre (gris)", "Comptable"}, valeur = "Classique bleu"}, ;
    {cle = "total", libelle = "Dernière ligne", genre = "case", texte = "est une ligne de totaux", valeur = faux}, ;
    {cle = "info", libelle = "S'applique à la sélection : première ligne = en-têtes, lignes alternées colorées.", genre = "info"} ;
  }, @TB_CMD_AUTOFORMAT_OK, 520, 200)
retourner

procedure TB_CMD_AUTOFORMAT_OK(v)
  locale i = max(1, INDEX_DE({"Classique bleu", "Vert", "Orange", "Sobre (gris)", "Comptable"}, v.style))
  locale ent = {"#1F4E79", "#375623", "#C55A11", "#404040", "#FFFFFF"}[i]
  locale ent_t = {"#FFFFFF", "#FFFFFF", "#FFFFFF", "#FFFFFF", "#111827"}[i]
  locale bande = {"#DDEBF7", "#E2EFDA", "#FCE4D6", "#F2F2F2", nul}[i]
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL_CREER(f, r, c)
      locale fm = cel.fmt ou {}
      fm.fond = nul
      fm.g = nul
      fm.coul = nul
      fm.bord = nul
      si r = s.r1
        fm.fond = sisinon(i = 5, nul, ent)
        fm.coul = ent_t
        fm.g = vrai
        fm.al = "c"
        fm.bord = {b = vrai, epais = i = 5}
      sinonsi v.total et r = s.r2
        fm.g = vrai
        fm.bord = {h = vrai, b = vrai, epais = vrai}
      sinonsi (r - s.r1) % 2 = 0 et bande <> nul
        fm.fond = bande
      finsi
      cel.fmt = fm
    suivant
  suivant
  TB_MODIFIE()
retourner

&& ------------------------------------------------------------------ presse-papiers

procedure TB_CMD_COPIER(ev)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  locale cels = {}
  locale lignes = {}
  pour r = s.r1 a s.r2
    locale rr = {}
    locale tt = {}
    pour c = s.c1 a s.c2
      locale cel = TB_CEL(f, r, c)
      inserer(rr, sisinon(cel = nul, {}, {val = cel.val, f = cel.f, fmt = COPIE(cel.fmt)}))
      inserer(tt, sisinon(cel = nul, "", TB_FORMATER(cel.val, cel.fmt)))
    suivant
    inserer(cels, rr)
    inserer(lignes, joindre(tt, car(9)))
  suivant
  TBS.presse = {cels = cels, r0 = s.r1, c0 = s.c1, texte = joindre(lignes, car(10))}
  PRESSE_PAPIERS(TBS.presse.texte)
  STATUT("Copié : " + ADRESSE(s.r1, s.c1) + ":" + ADRESSE(s.r2, s.c2) + " (Cmd+V pour coller)")
retourner

procedure TB_CMD_COUPER(ev)
  TB_CMD_COPIER(nul)
  TBS.presse.couper = vrai
  TBS.presse.feuille = TB_F()
retourner

procedure TB_CMD_COLLER(ev)
  && presse-papiers du système (cellules copiées dans Popcorn : formules et formats gardés)
  locale t = LIRE_PRESSE_PAPIERS()
  si t <> nul et t <> ""
    TB_COLLER_TEXTE(t)
  sinonsi TBS.presse <> nul
    TB_COLLER_INTERNE(faux)
  finsi
retourner

procedure TB_CMD_COLLER_VALEURS(ev)
  si TBS.presse <> nul
    TB_COLLER_INTERNE(vrai)
  finsi
retourner

procedure TB_COLLER_INTERNE(valeurs)
  locale f = TB_F()
  locale p = TBS.presse
  TB_MEMO()
  locale r0 = f.sel.r1, c0 = f.sel.c1
  && une cellule copiée sur une sélection : recopiée partout
  locale nr = #p.cels, nc = #p.cels[1]
  locale tr = nr, tc = nc
  si nr = 1 et nc = 1
    locale su = TB_SEL_UTILE(f)
    tr = su.r2 - su.r1 + 1
    tc = su.c2 - su.c1 + 1
  finsi
  si p.couper et p.feuille <> nul
    pour i = 1 a nr
      pour j = 1 a nc
        p.feuille.cel[CLE(p.r0 + i - 1, p.c0 + j - 1)] = nul
      suivant
    suivant
  finsi
  pour i = 1 a tr
    pour j = 1 a tc
      locale src = p.cels[(i - 1) % nr + 1][(j - 1) % nc + 1]
      locale r = r0 + i - 1, c = c0 + j - 1
      locale cel = {fmt = COPIE(src.fmt)}
      si src.f <> nul et non valeurs
        cel.f = sisinon(p.couper, src.f, TB_REECRIRE(src.f, r - (p.r0 + (i - 1) % nr), c - (p.c0 + (j - 1) % nc), nul))
      sinonsi src.f <> nul
        cel.val = src.val
      sinon
        cel.val = src.val
      finsi
      f.cel[CLE(r, c)] = cel
    suivant
  suivant
  si p.couper
    TBS.presse = nul
  finsi
  f.sel = {r1 = r0, c1 = c0, r2 = r0 + tr - 1, c2 = c0 + tc - 1, r = r0, c = c0, ar = r0, ac = c0}
  TB_MODIFIE()
retourner

procedure TB_COLLER_TEXTE(t)
  && collage de texte tabulé (autre tableur, page web, traitement de texte)
  si TBS.presse <> nul et t = TBS.presse.texte
    TB_COLLER_INTERNE(faux)
    retourner
  finsi
  locale f = TB_F()
  TB_MEMO()
  locale lignes = decouper(remplacertexte(t, car(13), ""), car(10))
  si #lignes > 1 et lignes[#lignes] = ""
    retirer(lignes)
  finsi
  locale r = f.sel.r
  pour chaque l dans lignes
    locale c = f.sel.c
    pour chaque v dans decouper(l, car(9))
      TB_ECRIRE(f, r, c, v)
      c += 1
    suivant
    r += 1
  suivant
  TB_MODIFIE()
  STATUT(PLURIEL(#lignes, "ligne") + " collée" + sisinon(#lignes > 1, "s", "") + ".")
retourner

procedure TB_CMD_EFFACER(ev)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL(f, r, c)
      si cel <> nul
        si cel.fmt = nul
          f.cel[CLE(r, c)] = nul
        sinon
          cel.val = nul
          cel.f = nul
          cel.ast = nul
        finsi
      finsi
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_EFFACER_FORMAT(ev)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  pour r = s.r1 a s.r2
    pour c = s.c1 a s.c2
      locale cel = TB_CEL(f, r, c)
      si cel <> nul
        cel.fmt = nul
      finsi
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_TOUT(ev)
  locale f = TB_F()
  f.sel = {r1 = 1, c1 = 1, r2 = 1048576, c2 = 1024, r = f.sel.r, c = f.sel.c, ar = 1, ac = 1}
  TB_AFFICHER()
  TB_UI_ETAT()
retourner

&& ------------------------------------------------------------------ recopie et séries

procedure TB_CMD_RECOPIER_BAS(ev)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  si s.r2 = s.r1
    retourner
  finsi
  TB_MEMO()
  pour c = s.c1 a s.c2
    locale src = TB_CEL(f, s.r1, c)
    pour r = s.r1 + 1 a s.r2
      si src = nul
        f.cel[CLE(r, c)] = nul
      sinon
        f.cel[CLE(r, c)] = {val = src.val, f = sisinon(src.f <> nul, TB_REECRIRE(src.f, r - s.r1, 0, nul), nul), fmt = COPIE(src.fmt)}
      finsi
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_RECOPIER_DROITE(ev)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  si s.c2 = s.c1
    retourner
  finsi
  TB_MEMO()
  pour r = s.r1 a s.r2
    locale src = TB_CEL(f, r, s.c1)
    pour c = s.c1 + 1 a s.c2
      si src = nul
        f.cel[CLE(r, c)] = nul
      sinon
        f.cel[CLE(r, c)] = {val = src.val, f = sisinon(src.f <> nul, TB_REECRIRE(src.f, 0, c - s.c1, nul), nul), fmt = COPIE(src.fmt)}
      finsi
    suivant
  suivant
  TB_MODIFIE()
retourner

procedure TB_CMD_SERIE(ev)
  FORMULAIRE("Remplissage en série", { ;
    {cle = "info", libelle = "La première cellule de la sélection donne la valeur de départ.", genre = "info"}, ;
    {cle = "sens", libelle = "Sens", genre = "radio", choix = {"Vers le bas", "Vers la droite"}, valeur = 1}, ;
    {cle = "type", libelle = "Type", genre = "combo", choix = {"Nombres", "Jours", "Jours ouvrés", "Semaines", "Mois", "Années", "Noms des jours", "Noms des mois"}, valeur = "Nombres"}, ;
    {cle = "pas", libelle = "Pas", genre = "nombre", valeur = 1} ;
  }, @TB_CMD_SERIE_OK, 480, 260)
retourner

procedure TB_CMD_SERIE_OK(v)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  locale src = TB_CEL(f, s.r1, s.c1)
  si src = nul ou src.val = nul
    STATUT("Tapez d'abord la valeur de départ dans la première cellule de la sélection.")
    retourner
  finsi
  TB_MEMO()
  locale pas = v.pas ou 1
  locale bas = v.sens = 1
  locale n = sisinon(bas, s.r2 - s.r1, s.c2 - s.c1)
  locale x = src.val
  locale jours = NOMS_JOURS()
  locale mois = NOMS_MOIS()
  locale ij = INDEX_DE(jours, minuscule(TB_TXT(x)))
  locale im = INDEX_DE(mois, minuscule(TB_TXT(x)))
  pour k = 1 a n
    locale r = sisinon(bas, s.r1 + k, s.r1)
    locale c = sisinon(bas, s.c1, s.c1 + k)
    locale val = nul
    faire cas
    cas v.type = "Noms des jours"
      val = jours[((max(ij, 1) - 1 + k * entier(pas)) % 7 + 7) % 7 + 1]
    cas v.type = "Noms des mois"
      val = mois[((max(im, 1) - 1 + k * entier(pas)) % 12 + 12) % 12 + 1]
    cas type(x) <> "nombre"
      val = x
    cas v.type = "Jours"
      val = x + k * pas
    cas v.type = "Semaines"
      val = x + 7 * k * pas
    cas v.type = "Jours ouvrés"
      locale j = JOURS_DE_SERIE(x)
      locale compte = 0
      tantque compte < k * pas
        j += 1
        si JOUR_SEMAINE(j) < 5
          compte += 1
        finsi
      fintantque
      val = SERIE_DE_JOURS(j)
    cas v.type = "Mois" ou v.type = "Années"
      locale cv = CIVIL(JOURS_DE_SERIE(x))
      locale m = cv.m - 1 + k * entier(pas) * sisinon(v.type = "Années", 12, 1)
      locale a = cv.a + plancher(m / 12)
      m = (m % 12 + 12) % 12 + 1
      val = SERIE_DE_JOURS(JOURS(a, m, min(cv.j, JOURS_DANS_MOIS(a, m))))
    autrement
      val = x + k * pas
    fincas
    f.cel[CLE(r, c)] = {val = val, fmt = COPIE(src.fmt)}
  suivant
  TB_MODIFIE()
retourner

&& ------------------------------------------------------------------ somme automatique, fonctions, noms

procedure TB_CMD_SOMME_AUTO(ev)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  TB_MEMO()
  si s.r1 = s.r2 et s.c1 = s.c2
    && au-dessus, sinon à gauche
    locale r = s.r1 - 1
    tantque r >= 1 et TB_CEL(f, r, s.c1) <> nul et type(TB_CEL(f, r, s.c1).val) = "nombre"
      r -= 1
    fintantque
    si r < s.r1 - 1
      TB_ECRIRE(f, s.r1, s.c1, "=SOMME(" + ADRESSE(r + 1, s.c1) + ":" + ADRESSE(s.r1 - 1, s.c1) + ")")
    sinon
      locale c = s.c1 - 1
      tantque c >= 1 et TB_CEL(f, s.r1, c) <> nul et type(TB_CEL(f, s.r1, c).val) = "nombre"
        c -= 1
      fintantque
      si c < s.c1 - 1
        TB_ECRIRE(f, s.r1, s.c1, "=SOMME(" + ADRESSE(s.r1, c + 1) + ":" + ADRESSE(s.r1, s.c1 - 1) + ")")
      sinon
        TB_ECRIRE(f, s.r1, s.c1, "=SOMME()")
      finsi
    finsi
  sinon
    && une plage : totaux sous chaque colonne
    pour c = s.c1 a s.c2
      TB_ECRIRE(f, s.r2 + 1, c, "=SOMME(" + ADRESSE(s.r1, c) + ":" + ADRESSE(s.r2, c) + ")")
      locale cel = TB_CEL(f, s.r2 + 1, c)
      cel.fmt = COPIE((TB_CEL(f, s.r2, c) ou {}).fmt) ou {}
      cel.fmt.g = vrai
    suivant
  finsi
  TB_MODIFIE()
retourner

procedure TB_CMD_FONCTION(ev)
  locale items = {}
  pour chaque x dans TB_FONCTIONS()
    inserer(items, {libelle = x.fr, detail = x.cat + " · " + x.syntaxe, valeur = x})
  suivant
  QUICKPICK("Insérer une fonction (" + #items + " fonctions)", items, @TB_CMD_FONCTION_OK)
retourner

procedure TB_CMD_FONCTION_OK(x)
  locale v = TBW.saisie.valeur ou ""
  TBS.ignorer_saisie = vrai
  si TBS.edition et commencepar(v, "=")
    TBW.saisie.valeur = v + x.fr + "("
  sinon
    TBW.saisie.valeur = "=" + x.fr + "("
  finsi
  TBS.texte_edition = TBW.saisie.valeur
  TBS.ignorer_saisie = faux
  TBS.edition = vrai
  TB_AFFICHER()
  TBW.saisie:focus()
  STATUT(x.syntaxe)
retourner

procedure TB_CMD_NOMMER(ev)
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  locale n = ui.demander("Nom de la plage " + ADRESSE(s.r1, s.c1) + ":" + ADRESSE(s.r2, s.c2) + " (lettres, sans espace) :", "")
  fen:premierplan()
  si n = nul ou rogner(n) = ""
    retourner
  finsi
  n = majuscule(remplacertexte(rogner(n), " ", "_"))
  si LIRE_ADRESSE(n) <> nul
    ui.alerte("Ce nom ressemble à une adresse de cellule ; choisissez-en un autre.", "attention", "Popcorn")
    retourner
  finsi
  TBS.cl.noms[n] = {feuille = f.nom, r1 = s.r1, c1 = s.c1, r2 = s.r2, c2 = s.c2}
  TB_MODIFIE()
  STATUT("Nom « " + n + " » défini : utilisable dans les formules (=SOMME(" + n + ")).")
retourner

procedure TB_CMD_ATTEINDRE(ev)
  TBW.adresse:focus()
  STATUT("Tapez une adresse (B12), une plage (A1:C9) ou un nom, puis Entrée.")
retourner

&& ------------------------------------------------------------------ lignes et colonnes

procedure TB_DECALER(genre, a, n)
  && insère (n > 0) ou supprime (n < 0) des lignes ou colonnes à partir de a ; formules ajustées
  locale cl = TBS.cl
  locale f = TB_F()
  locale nouv = {}
  pour chaque k, cel dans f.cel
    locale r = entier(k / 4096), c = k % 4096
    locale p = sisinon(genre = "lignes", r, c)
    si n < 0 et p >= a et p < a - n
      && supprimée
    sinon
      si p >= a
        p = p + n
      finsi
      locale nr = sisinon(genre = "lignes", p, r)
      locale nc = sisinon(genre = "colonnes", p, c)
      nouv[CLE(nr, nc)] = cel
    finsi
  suivant
  f.cel = nouv
  locale dims = sisinon(genre = "lignes", f.haut, f.larg)
  locale nd = {}
  pour chaque k, v dans dims
    si non (n < 0 et k >= a et k < a - n)
      nd[sisinon(k >= a, k + n, k)] = v
    finsi
  suivant
  si genre = "lignes"
    f.haut = nd
  sinon
    f.larg = nd
  finsi
  && formules de toutes les feuilles qui visent cette feuille
  pour chaque g dans cl.feuilles
    pour chaque k, cel dans g.cel
      si cel.f <> nul et (g = f)
        cel.f = TB_REECRIRE(cel.f, 0, 0, {genre = genre, a = a, n = n})
        cel.ast = nul
      finsi
    suivant
  suivant
retourner

procedure TB_CMD_INSERER_LIGNE(ev)
  locale f = TB_F()
  TB_MEMO()
  TB_DECALER("lignes", f.sel.r1, min(f.sel.r2, f.sel.r1 + 500) - f.sel.r1 + 1)
  TB_MODIFIE()
retourner

procedure TB_CMD_INSERER_COLONNE(ev)
  locale f = TB_F()
  TB_MEMO()
  TB_DECALER("colonnes", f.sel.c1, min(f.sel.c2, f.sel.c1 + 100) - f.sel.c1 + 1)
  TB_MODIFIE()
retourner

procedure TB_CMD_SUPPRIMER_LIGNE(ev)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  TB_DECALER("lignes", s.r1, -(s.r2 - s.r1 + 1))
  TB_MODIFIE()
retourner

procedure TB_CMD_SUPPRIMER_COLONNE(ev)
  locale f = TB_F()
  TB_MEMO()
  locale s = TB_SEL_UTILE(f)
  TB_DECALER("colonnes", s.c1, -(s.c2 - s.c1 + 1))
  TB_MODIFIE()
retourner

&& ------------------------------------------------------------------ tri

fonction TB_ZONE_COURANTE(f)
  && sélection, ou bloc de données autour de la cellule active
  locale s = TB_SEL_UTILE(f)
  si s.r1 <> s.r2 ou s.c1 <> s.c2
    retourner s
  finsi
  locale r1 = s.r1, r2 = s.r1, c1 = s.c1, c2 = s.c1
  locale change = vrai
  tantque change
    change = faux
    si r1 > 1 et TB_LIGNE_OCCUPEE(f, r1 - 1, c1, c2)
      r1 -= 1
      change = vrai
    finsi
    si TB_LIGNE_OCCUPEE(f, r2 + 1, c1, c2)
      r2 += 1
      change = vrai
    finsi
    si c1 > 1 et TB_COL_OCCUPEE(f, c1 - 1, r1, r2)
      c1 -= 1
      change = vrai
    finsi
    si TB_COL_OCCUPEE(f, c2 + 1, r1, r2)
      c2 += 1
      change = vrai
    finsi
  fintantque
retourner {r1 = r1, r2 = r2, c1 = c1, c2 = c2}

fonction TB_LIGNE_OCCUPEE(f, r, c1, c2)
  pour c = c1 a c2
    locale x = TB_CEL(f, r, c)
    si x <> nul et (x.val <> nul ou x.f <> nul)
      retourner vrai
    finsi
  suivant
retourner faux

fonction TB_COL_OCCUPEE(f, c, r1, r2)
  pour r = r1 a r2
    locale x = TB_CEL(f, r, c)
    si x <> nul et (x.val <> nul ou x.f <> nul)
      retourner vrai
    finsi
  suivant
retourner faux

procedure TB_CMD_TRI_CROISSANT(ev)
  locale f = TB_F()
  locale z = TB_ZONE_COURANTE(f)
  TB_TRIER(z, {{c = f.sel.c, croissant = vrai}}, TB_A_ENTETE(f, z))
retourner

procedure TB_CMD_TRI_DECROISSANT(ev)
  locale f = TB_F()
  locale z = TB_ZONE_COURANTE(f)
  TB_TRIER(z, {{c = f.sel.c, croissant = faux}}, TB_A_ENTETE(f, z))
retourner

fonction TB_A_ENTETE(f, z)
  && première ligne de texte au-dessus de nombres : ligne d'en-têtes
  si z.r2 <= z.r1
    retourner faux
  finsi
  locale a = TB_CEL(f, z.r1, z.c1)
  locale b = TB_CEL(f, z.r1 + 1, z.c1)
retourner a <> nul et type(a.val) = "chaine" et (b = nul ou type(b.val) <> "chaine" ou (a.fmt <> nul et a.fmt.g))

procedure TB_CMD_TRIER(ev)
  locale f = TB_F()
  locale z = TB_ZONE_COURANTE(f)
  locale noms = {"(aucune)"}
  locale ent = TB_A_ENTETE(f, z)
  pour c = z.c1 a z.c2
    locale t = COL_NOM(c)
    si ent
      t = t + " — " + TB_TXT((TB_CEL(f, z.r1, c) ou {}).val)
    finsi
    inserer(noms, t)
  suivant
  FORMULAIRE("Trier " + ADRESSE(z.r1, z.c1) + ":" + ADRESSE(z.r2, z.c2), { ;
    {cle = "k1", libelle = "Trier par", genre = "combo", choix = noms, valeur = noms[max(2, f.sel.c - z.c1 + 2)]}, ;
    {cle = "o1", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1}, ;
    {cle = "k2", libelle = "Puis par", genre = "combo", choix = noms, valeur = "(aucune)"}, ;
    {cle = "o2", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1}, ;
    {cle = "k3", libelle = "Puis par", genre = "combo", choix = noms, valeur = "(aucune)"}, ;
    {cle = "o3", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1}, ;
    {cle = "entete", libelle = "En-têtes", genre = "case", texte = "la première ligne contient des titres", valeur = ent} ;
  }, @TB_CMD_TRIER_OK, 560, 360, {z = z, noms = noms})
retourner

procedure TB_CMD_TRIER_OK(v)
  locale ctx = v.contexte_
  locale cles = {}
  pour chaque p dans {{v.k1, v.o1}, {v.k2, v.o2}, {v.k3, v.o3}}
    locale i = INDEX_DE(ctx.noms, p[1])
    si i > 1
      inserer(cles, {c = ctx.z.c1 + i - 2, croissant = p[2] <> 2})
    finsi
  suivant
  si #cles > 0
    TB_TRIER(ctx.z, cles, v.entete)
  finsi
retourner

procedure TB_TRIER(z, cles, entete)
  locale f = TB_F()
  TB_MEMO()
  locale r1 = z.r1 + sisinon(entete, 1, 0)
  locale lignes = {}
  pour r = r1 a z.r2
    locale l = {r = r, cels = {}}
    pour c = z.c1 a z.c2
      inserer(l.cels, TB_CEL(f, r, c))
    suivant
    inserer(lignes, l)
  suivant
  TBS.tri_cles = cles
  TBS.tri_c1 = z.c1
  trier(lignes, @TB_TRI_COMPARER)
  pour i = 1 a #lignes
    locale r = r1 + i - 1
    locale l = lignes[i]
    pour j = 1 a #l.cels
      locale cel = l.cels[j]
      si cel <> nul et cel.f <> nul et l.r <> r
        cel.f = TB_REECRIRE(cel.f, r - l.r, 0, nul)
        cel.ast = nul
      finsi
      f.cel[CLE(r, z.c1 + j - 1)] = cel
    suivant
  suivant
  TB_MODIFIE()
  STATUT(PLURIEL(#lignes, "ligne") + " triée" + sisinon(#lignes > 1, "s", "") + ".")
retourner

fonction TB_TRI_COMPARER(a, b)
  pour chaque k dans TBS.tri_cles
    locale ca = a.cels[k.c - TBS.tri_c1 + 1]
    locale cb = b.cels[k.c - TBS.tri_c1 + 1]
    locale va = sisinon(ca = nul, nul, ca.val)
    locale vb = sisinon(cb = nul, nul, cb.val)
    && les cellules vides vont toujours à la fin
    si va = nul et vb <> nul
      retourner faux
    finsi
    si vb = nul et va <> nul
      retourner vrai
    finsi
    locale c = TB_COMPARER(va, vb)
    si c <> 0
      retourner sisinon(k.croissant, c < 0, c > 0)
    finsi
  suivant
retourner a.r < b.r

&& ------------------------------------------------------------------ affichage

procedure TB_CMD_QUADRILLAGE(ev)
  TB_F().quadrillage = non TB_F().quadrillage
  TB_AFFICHER()
retourner

procedure TB_CMD_FORMULES(ev)
  TBS.formules = non TBS.formules
  TB_AFFICHER()
retourner

procedure TB_CMD_FIGER(ev)
  locale f = TB_F()
  si f.figer <> nul
    f.figer = nul
    STATUT("Volets libérés.")
  sinon
    f.figer = {r = f.sel.r, c = f.sel.c}
    f.vue.l0 = max(f.vue.l0, f.sel.r)
    f.vue.c0 = max(f.vue.c0, f.sel.c)
    STATUT("Lignes au-dessus et colonnes à gauche de " + ADRESSE(f.sel.r, f.sel.c) + " figées.")
  finsi
  TB_AFFICHER()
retourner

&& ------------------------------------------------------------------ feuilles

procedure TB_CMD_FEUILLE_AJOUTER(ev)
  locale cl = TBS.cl
  locale n = #cl.feuilles + 1
  tantque TB_FEUILLE_NOMMEE_DANS(cl, "Feuille" + n) <> nul
    n += 1
  fintantque
  inserer(cl.feuilles, TB_NOUVELLE_FEUILLE("Feuille" + n))
  cl.active = #cl.feuilles
  TB_LISTES()
  TB_MODIFIE()
retourner

fonction TB_FEUILLE_NOMMEE_DANS(cl, nom)
  pour chaque f dans cl.feuilles
    si minuscule(f.nom) = minuscule(nom)
      retourner f
    finsi
  suivant
retourner nul

procedure TB_CMD_FEUILLE_RENOMMER(ev)
  locale f = TB_F()
  locale n = ui.demander("Nouveau nom de la feuille :", f.nom)
  fen:premierplan()
  si n = nul ou rogner(n) = "" ou contient(n, "!")
    retourner
  finsi
  locale ancien = f.nom
  f.nom = rogner(n)
  && les formules qui citent l'ancien nom suivent
  pour chaque g dans TBS.cl.feuilles
    pour chaque k, cel dans g.cel
      si cel.f <> nul et contient(cel.f, ancien + "!")
        cel.f = remplacertexte(cel.f, ancien + "!", sisinon(contient(f.nom, " "), "'" + f.nom + "'", f.nom) + "!")
        cel.ast = nul
      finsi
    suivant
  suivant
  TB_LISTES()
  TB_MODIFIE()
retourner

procedure TB_CMD_FEUILLE_SUPPRIMER(ev)
  locale cl = TBS.cl
  si #cl.feuilles = 1
    STATUT("Un classeur garde au moins une feuille.")
    retourner
  finsi
  si non ui.confirmer("Supprimer la feuille « " + TB_F().nom + " » et son contenu ?", "question")
    retourner
  finsi
  retirer(cl.feuilles, cl.active)
  cl.active = min(cl.active, #cl.feuilles)
  TB_LISTES()
  TB_MODIFIE()
retourner

&& ------------------------------------------------------------------ rechercher, remplacer

procedure TB_CMD_RECHERCHER(ev)
  TB_RECHERCHE(faux)
retourner

procedure TB_CMD_REMPLACER(ev)
  TB_RECHERCHE(vrai)
retourner

procedure TB_RECHERCHE(remplacer_)
  locale r = ui.rechercher{texte = TBS.recherche ou "", remplacement = TBS.remplacement ou "", remplacer = remplacer_}
  fen:premierplan()
  TBW.saisie:focus()
  si r = nul ou (r.texte ou "") = ""
    retourner
  finsi
  TBS.recherche = r.texte
  TBS.remplacement = r.remplacement
  locale f = TB_F()
  locale motif = minuscule(r.texte)
  si r.action = "toutremplacer" ou r.action = "remplacer"
    TB_MEMO()
    locale n = 0
    pour chaque k, cel dans f.cel
      si cel.f = nul et type(cel.val) = "chaine" et contient(minuscule(cel.val), motif)
        cel.val = TB_REMPLACER_INSENSIBLE(cel.val, r.texte, r.remplacement ou "")
        n += 1
      sinonsi cel.f <> nul et contient(cel.f, r.texte)
        cel.f = remplacertexte(cel.f, r.texte, r.remplacement ou "")
        cel.ast = nul
        n += 1
      finsi
    suivant
    TB_MODIFIE()
    STATUT(PLURIEL(n, "cellule") + " modifiée" + sisinon(n > 1, "s", "") + ".")
    retourner
  finsi
  && cherche après la cellule active, ligne par ligne
  locale trouve = nul
  locale meilleur = nul
  locale depart = CLE(f.sel.r, f.sel.c)
  pour chaque k, cel dans f.cel
    locale t = minuscule(sisinon(cel.f <> nul, cel.f, TB_FORMATER(cel.val, cel.fmt)))
    si contient(t, motif)
      locale ordre = entier(k / 4096) * 10000 + k % 4096
      locale o0 = f.sel.r * 10000 + f.sel.c
      locale rang = sisinon(ordre > o0, ordre, ordre + 1e12)
      si meilleur = nul ou rang < meilleur
        meilleur = rang
        trouve = k
      finsi
    finsi
  suivant
  si trouve = nul
    STATUT("« " + r.texte + " » introuvable.")
  sinon
    TB_ALLER(entier(trouve / 4096), trouve % 4096, faux)
  finsi
retourner

fonction TB_REMPLACER_INSENSIBLE(t, a, b)
  locale r = ""
  locale reste = t
  locale p = position(minuscule(a), minuscule(reste))
  tantque p > 0
    r = r + gauche(reste, p - 1) + b
    reste = souschaine(reste, p + #a)
    p = position(minuscule(a), minuscule(reste))
  fintantque
retourner r + reste

&& ------------------------------------------------------------------ fichiers

procedure TB_CMD_NOUVEAU(ev)
  OUVRIR_ESPACE("tableur")
  TBS.compteur = (TBS.compteur ou 0) + 1
  TB_OUVRIR_CLASSEUR(TB_NOUVEAU("Classeur " + TBS.compteur))
retourner

procedure TB_OUVRIR_CHEMIN(chemin)
  pour chaque c dans TBS.classeurs
    si c.chemin = chemin
      OUVRIR_ESPACE("tableur")
      TB_ACTIVER(c)
      retourner
    finsi
  suivant
  locale cl = nul
  locale ext = EXTENSION(chemin)
  si ext = "csv" ou ext = "tsv" ou ext = "txt"
    cl = TB_LIRE_CSV(chemin)
  sinon
    cl = ODS_LIRE(chemin)
  finsi
  cl.titre = fichier.nom(chemin)
  cl.chemin = sisinon(ext = "ods", chemin, nul)
  cl.modifie = faux
  && remplace un classeur vide non modifié
  si #TBS.classeurs = 1 et non TBS.classeurs[1].modifie et TBS.classeurs[1].chemin = nul et TB_ETENDUE(TBS.classeurs[1].feuilles[1]).r = 0
    TBS.classeurs = {}
  finsi
  OUVRIR_ESPACE("tableur")
  TB_OUVRIR_CLASSEUR(cl)
  HISTORIQUE_AJOUTER(chemin, "tableur", cl.titre)
  STATUT("Ouvert : " + chemin)
retourner

procedure TB_CMD_ENREGISTRER(ev)
  TB_VALIDER_SAISIE()
  locale cl = TBS.cl
  si cl.chemin = nul
    TB_CMD_ENREGISTRER_SOUS(nul)
    retourner
  finsi
  TB_ECRIRE_FICHIER(cl, cl.chemin)
retourner

procedure TB_CMD_ENREGISTRER_SOUS(ev)
  TB_VALIDER_SAISIE()
  locale cl = TBS.cl
  locale c = ui.enregistrerfichier{titre = "Enregistrer le classeur", dossier = DOSSIER_DOCUMENTS(), nom = AVEC_EXTENSION(SANS_EXTENSION(cl.titre), "ods"), filtre = "Classeur OpenDocument|*.ods|Modèle OpenDocument|*.ots|CSV (feuille active)|*.csv"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  si EXTENSION(c) = ""
    c = c + ".ods"
  finsi
  TB_ECRIRE_FICHIER(cl, c)
retourner

procedure TB_ECRIRE_FICHIER(cl, c)
  locale ext = EXTENSION(c)
  essayer
    si ext = "csv"
      fichier.ecrire(c, TB_VERS_CSV(TB_F(), ";"))
      STATUT("Feuille active exportée en CSV : " + c)
      retourner
    finsi
    ODS_ECRIRE(cl, c)
  capturer e
    ui.alerte("Enregistrement impossible :" + car(10) + chaine(e), "stop", "Popcorn")
    retourner
  finessayer
  si ext = "ods"
    cl.chemin = c
    cl.titre = fichier.nom(c)
    cl.modifie = faux
    HISTORIQUE_AJOUTER(c, "tableur", cl.titre)
  finsi
  TBS.liste_marquee = faux
  TB_LISTES()
  TB_UI_ETAT()
  TITRE_FENETRE()
  STATUT("Enregistré : " + c)
retourner

procedure TB_CMD_FERMER(ev)
  locale cl = TBS.cl
  si cl.modifie et ui.confirmer("« " + cl.titre + " » a été modifié. L'enregistrer ?", "question")
    TB_CMD_ENREGISTRER(nul)
  finsi
  retirer(TBS.classeurs, INDEX_DE(TBS.classeurs, cl))
  si #TBS.classeurs = 0
    inserer(TBS.classeurs, TB_NOUVEAU("Classeur"))
  finsi
  TB_ACTIVER(TBS.classeurs[1])
retourner

fonction TB_VERS_CSV(f, sep)
  locale e = TB_ETENDUE(f)
  locale l = {}
  pour r = 1 a e.r
    locale x = {}
    pour c = 1 a e.c
      locale cel = TB_CEL(f, r, c)
      locale t = sisinon(cel = nul, "", TB_FORMATER(cel.val, cel.fmt))
      si contient(t, sep) ou contient(t, "\"") ou contient(t, car(10))
        t = "\"" + remplacertexte(t, "\"", "\"\"") + "\""
      finsi
      inserer(x, t)
    suivant
    inserer(l, joindre(x, sep))
  suivant
retourner joindre(l, car(13) + car(10))

fonction CSV_ANALYSER(t, sep)
  && lignes de champs (guillemets gérés) ; séparateur deviné si nul
  t = remplacertexte(t, car(13), "")
  si commencepar(t, car(65279))
    t = souschaine(t, 2)
  finsi
  si sep = nul
    locale premiere = decouper(t, car(10))[1] ou ""
    locale n1 = #decouper(premiere, ";"), n2 = #decouper(premiere, ","), n3 = #decouper(premiere, car(9))
    sep = sisinon(n3 > n1 et n3 > n2, car(9), sisinon(n1 >= n2, ";", ","))
  finsi
  locale lignes = {}
  locale champ_ = {}
  locale ligne = {}
  locale guill = faux
  locale cs = caracteres(t)
  locale i = 1
  tantque i <= #cs
    locale c = cs[i]
    si guill
      si c = "\""
        si i < #cs et cs[i + 1] = "\""
          inserer(champ_, "\"")
          i += 1
        sinon
          guill = faux
        finsi
      sinon
        inserer(champ_, c)
      finsi
    sinonsi c = "\""
      guill = vrai
    sinonsi c = sep
      inserer(ligne, joindre(champ_, ""))
      champ_ = {}
    sinonsi c = car(10)
      inserer(ligne, joindre(champ_, ""))
      inserer(lignes, ligne)
      ligne = {}
      champ_ = {}
    sinon
      inserer(champ_, c)
    finsi
    i += 1
  fintantque
  si #champ_ > 0 ou #ligne > 0
    inserer(ligne, joindre(champ_, ""))
    inserer(lignes, ligne)
  finsi
retourner lignes

fonction TB_LIRE_CSV(chemin)
  locale cl = TB_NOUVEAU(fichier.nom(chemin))
  locale f = cl.feuilles[1]
  f.nom = SANS_EXTENSION(fichier.nom(chemin))
  locale lignes = CSV_ANALYSER(fichier.lire(chemin), nul)
  pour r = 1 a #lignes
    pour c = 1 a #lignes[r]
      si lignes[r][c] <> ""
        TB_ECRIRE(f, r, c, lignes[r][c])
      finsi
    suivant
  suivant
retourner cl

procedure TB_CMD_IMPORTER_CSV(ev)
  locale c = ui.ouvrirfichier{titre = "Importer un fichier CSV", filtre = "CSV|*.csv;*.tsv;*.txt"}
  fen:premierplan()
  si c <> nul
    TB_OUVRIR_CHEMIN(c)
  finsi
retourner

&& ------------------------------------------------------------------ impression

procedure TB_CMD_MISE_EN_PAGE(ev)
  locale p = TB_F().page
  FORMULAIRE("Mise en page de la feuille", { ;
    {cle = "paysage", libelle = "Orientation", genre = "radio", choix = {"Portrait", "Paysage"}, valeur = sisinon(p.paysage, 2, 1)}, ;
    {cle = "quad", libelle = "Quadrillage", genre = "case", texte = "imprimer le quadrillage", valeur = p.quadrillage <> faux}, ;
    {cle = "ent", libelle = "En-têtes", genre = "case", texte = "imprimer les numéros de lignes et lettres de colonnes", valeur = p.entetes = vrai}, ;
    {cle = "ajuster", libelle = "Largeur", genre = "case", texte = "réduire pour tenir sur la largeur de la page", valeur = p.ajuster <> faux}, ;
    {cle = "entete", libelle = "En-tête", genre = "texte", valeur = p.entete ou "", aide = "[feuille] [classeur] [date] [page]"}, ;
    {cle = "pied", libelle = "Pied de page", genre = "texte", valeur = p.pied ou "", aide = "Page [page] sur [pages]"} ;
  }, @TB_CMD_MISE_EN_PAGE_OK, 560, 330)
retourner

procedure TB_CMD_MISE_EN_PAGE_OK(v)
  locale p = TB_F().page
  p.paysage = v.paysage = 2
  p.quadrillage = v.quad
  p.entetes = v.ent
  p.ajuster = v.ajuster
  p.entete = v.entete
  p.pied = v.pied
  TBS.cl.modifie = vrai
retourner

fonction TB_TEXTE_BANDEAU(t, f, page, pages)
  t = remplacertexte(t ou "", "[feuille]", f.nom)
  t = remplacertexte(t, "[classeur]", TBS.cl.titre)
  t = remplacertexte(t, "[date]", DATE_FR(AUJOURDHUI()))
  t = remplacertexte(t, "[pages]", "" + pages)
retourner remplacertexte(t, "[page]", "" + page)

fonction TB_PAGES_SVG(f)
  && feuille → pages A4 (SVG, points) : colonnes puis lignes
  locale p = f.page
  locale W = sisinon(p.paysage, 841.89, 595.28)
  locale H = sisinon(p.paysage, 595.28, 841.89)
  locale marge = 36
  locale e = TB_ETENDUE(f)
  si e.r = 0
    e = {r = 1, c = 1}
  finsi
  locale ech = 0.75
  locale entw = sisinon(p.entetes, 30, 0)
  locale total = 0
  pour c = 1 a e.c
    total += TB_LARGEUR(f, c) * ech
  suivant
  si p.ajuster <> faux et total > W - 2 * marge - entw
    ech = ech * (W - 2 * marge - entw) / total
  finsi
  && découpage en bandes de colonnes et de lignes
  locale bandes_c = {}
  locale c = 1
  tantque c <= e.c
    locale x = 0
    locale debut = c
    tantque c <= e.c et (x + TB_LARGEUR(f, c) * ech <= W - 2 * marge - entw ou c = debut)
      x += TB_LARGEUR(f, c) * ech
      c += 1
    fintantque
    inserer(bandes_c, {c1 = debut, c2 = c - 1})
  fintantque
  locale bandes_r = {}
  locale r = 1
  tantque r <= e.r
    locale y = 0
    locale debut = r
    tantque r <= e.r et (y + TB_HAUTEUR(f, r) * ech <= H - 2 * marge - 40 ou r = debut)
      y += TB_HAUTEUR(f, r) * ech
      r += 1
    fintantque
    inserer(bandes_r, {r1 = debut, r2 = r - 1})
  fintantque
  locale pages = {}
  locale npages = #bandes_c * #bandes_r
  locale zoom_garde = TBS.zoom
  locale form_garde = TBS.formules
  TBS.zoom = ech
  TBS.formules = faux
  locale num = 0
  pour chaque bc dans bandes_c
    pour chaque br dans bandes_r
      num += 1
      locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + F2(W) + "' height='" + F2(H) + "' viewBox='0 0 " + F2(W) + " " + F2(H) + "'><rect width='" + F2(W) + "' height='" + F2(H) + "' fill='#FFFFFF'/>"}
      locale cols = {}
      locale x = marge + entw
      pour c = bc.c1 a bc.c2
        inserer(cols, {c = c, x = x, w = TB_LARGEUR(f, c) * ech})
        x += TB_LARGEUR(f, c) * ech
      suivant
      locale lignes = {}
      locale y = marge + 20
      pour r = br.r1 a br.r2
        inserer(lignes, {r = r, y = y, h = TB_HAUTEUR(f, r) * ech})
        y += TB_HAUTEUR(f, r) * ech
      suivant
      && fonds
      pour chaque rr dans lignes
        pour chaque cc dans cols
          locale cel = TB_CEL(f, rr.r, cc.c)
          si cel <> nul et cel.fmt <> nul et cel.fmt.fond <> nul
            inserer(l, "<rect x='" + F2(cc.x) + "' y='" + F2(rr.y) + "' width='" + F2(cc.w) + "' height='" + F2(rr.h) + "' fill='" + cel.fmt.fond + "'/>")
          finsi
        suivant
      suivant
      si p.quadrillage <> faux
        pour chaque cc dans cols
          inserer(l, "<line x1='" + F2(cc.x + cc.w) + "' y1='" + F2(marge + 20) + "' x2='" + F2(cc.x + cc.w) + "' y2='" + F2(y) + "' stroke='#C8CCD2' stroke-width='0.4'/>")
        suivant
        pour chaque rr dans lignes
          inserer(l, "<line x1='" + F2(marge + entw) + "' y1='" + F2(rr.y + rr.h) + "' x2='" + F2(x) + "' y2='" + F2(rr.y + rr.h) + "' stroke='#C8CCD2' stroke-width='0.4'/>")
        suivant
        inserer(l, "<rect x='" + F2(marge + entw) + "' y='" + F2(marge + 20) + "' width='" + F2(x - marge - entw) + "' height='" + F2(y - marge - 20) + "' fill='none' stroke='#C8CCD2' stroke-width='0.4'/>")
      finsi
      si p.entetes
        pour chaque cc dans cols
          inserer(l, "<text x='" + F2(cc.x + cc.w / 2) + "' y='" + F2(marge + 16) + "' font-family='Poppins' font-size='7' text-anchor='middle' fill='#555555'>" + COL_NOM(cc.c) + "</text>")
        suivant
        pour chaque rr dans lignes
          inserer(l, "<text x='" + F2(marge + entw - 3) + "' y='" + F2(rr.y + rr.h * 0.7) + "' font-family='Poppins' font-size='7' text-anchor='end' fill='#555555'>" + rr.r + "</text>")
        suivant
      finsi
      pour chaque rr dans lignes
        locale idx = 1
        pour chaque cc dans cols
          locale cel = TB_CEL(f, rr.r, cc.c)
          si cel <> nul
            TB_SVG_CELLULE(l, f, cel, rr, cc, cols, idx)
          finsi
          idx += 1
        suivant
      suivant
      locale ent = TB_TEXTE_BANDEAU(p.entete, f, num, npages)
      si ent <> ""
        inserer(l, "<text x='" + F2(W / 2) + "' y='" + F2(marge) + "' font-family='Poppins' font-size='9' text-anchor='middle' fill='#404040'>" + XESC(ent) + "</text>")
      finsi
      locale pd = TB_TEXTE_BANDEAU(p.pied, f, num, npages)
      si pd <> ""
        inserer(l, "<text x='" + F2(W / 2) + "' y='" + F2(H - marge / 2) + "' font-family='Poppins' font-size='9' text-anchor='middle' fill='#404040'>" + XESC(pd) + "</text>")
      finsi
      inserer(l, "</svg>")
      inserer(pages, joindre(l, ""))
    suivant
  suivant
  TBS.zoom = zoom_garde
  TBS.formules = form_garde
retourner pages

procedure TB_CMD_EXPORTER_PDF(ev)
  TB_VALIDER_SAISIE()
  locale c = ui.enregistrerfichier{titre = "Exporter la feuille en PDF", dossier = DOSSIER_DOCUMENTS(), nom = SANS_EXTENSION(TBS.cl.titre) + ".pdf", filtre = "PDF|*.pdf"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  pub.pdfsvg(AVEC_EXTENSION(c, "pdf"), TB_PAGES_SVG(TB_F()), {titre = TBS.cl.titre, qualite = "standard"})
  STATUT("PDF écrit : " + c)
retourner

procedure TB_CMD_IMPRIMER(ev)
  TB_VALIDER_SAISIE()
  locale c = fichier.joindre(fichier.dossiertemp(), "popcorn-impression-" + SANS_EXTENSION(TBS.cl.titre) + ".pdf")
  pub.pdfsvg(c, TB_PAGES_SVG(TB_F()), {titre = TBS.cl.titre, qualite = "standard"})
  STATUT("PDF d'impression prêt : " + c)
  OUVRIR_EXTERNE(c)
retourner

procedure TB_CMD_APERCU(ev)
  TB_VALIDER_SAISIE()
  locale pages = TB_PAGES_SVG(TB_F())
  locale f = ui.fenetre{titre = "Aperçu — " + TB_F().nom + " (" + PLURIEL(#pages, "page") + ")", largeur = 980, hauteur = 760, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
  locale r = f:ajouter(ui.rangee())
  r.ancrage = "haut"
  r.marge = 4
  ICONE(r, "imprimer", "Imprimer", "Imprimer (PDF)", @TB_CMD_IMPRIMER)
  ICONE(r, "pdf", "PDF", "Exporter en PDF", @TB_CMD_EXPORTER_PDF)
  ICONE(r, "k-settings", "Mise en page", "Mise en page", @TB_CMD_MISE_EN_PAGE)
  locale t = f:ajouter(ui.toile{mode = "galerie"})
  t.ancrage = "centre"
  t:chargerpages(pages, {colonnes = sisinon(#pages > 1, 2, 1), ecart = 24})
retourner

&& ------------------------------------------------------------------ pont vers le traitement de texte

fonction TB_SELECTION_TEXTES()
  si TBS.cl = nul
    retourner nul
  finsi
  locale f = TB_F()
  locale s = TB_SEL_UTILE(f)
  si s.r1 = s.r2 et s.c1 = s.c2
    s = TB_ZONE_COURANTE(f)
  finsi
  locale l = {}
  pour r = s.r1 a min(s.r2, s.r1 + 300)
    locale rr = {}
    pour c = s.c1 a min(s.c2, s.c1 + 12)
      locale cel = TB_CEL(f, r, c)
      inserer(rr, sisinon(cel = nul, "", TB_FORMATER(cel.val, cel.fmt)))
    suivant
    inserer(l, rr)
  suivant
  si #l = 1 et #l[1] = 1 et l[1][1] = ""
    retourner nul
  finsi
retourner l
