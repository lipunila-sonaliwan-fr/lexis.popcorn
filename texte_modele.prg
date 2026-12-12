&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Traitement de texte : modèle du document (blocs, paragraphes, segments de texte, styles)
&&
&& document : {genre = "texte", chemin, titre, modifie, page, blocs, props, notes}
&& bloc     : paragraphe {genre = "p", style, runs, al, rg, rd, r1, av, ap, il, liste, bord, trame, saut}
&&            tableau {genre = "tableau", cellules (lignes de textes), largeurs, entete, bordure}
&&            image {genre = "image", donnees (PNG/JPEG), nom, largeur, hauteur (pt), al}
&&            saut de page {genre = "saut"}, filet {genre = "filet"}
&& segment  : {t = texte, police, taille, g, i, s, b, coul, fond, pos, lien, champ, note}

fonction TX_STYLES()
  && styles de paragraphe (« mises en forme rapides » de Works)
  si TXS.styles = nul
    locale s = {}
    && Standard : Poppins Light 12 ; titres en Poppins Medium / Bold (contraste de graisse avec le
    && texte léger), citation en Lora italique, code en DejaVu Sans Mono ; tailles et espacements
    && proportionnés au corps de 12 points
    s["Normal"] = {car = {police = POLICE_STANDARD(), taille = TAILLE_STANDARD()}, par = {al = "g", av = 0, ap = 8, il = 1.15}, suivant = "Normal"}
    s["Titre"] = {car = {police = "Poppins Medium", taille = 28, coul = "#1F4E79"}, par = {al = "g", av = 0, ap = 14, il = 1}, suivant = "Normal"}
    s["Sous-titre"] = {car = {police = "Poppins Light", taille = 16, coul = "#5A6B7B"}, par = {al = "g", av = 0, ap = 14, il = 1.1}, suivant = "Normal"}
    s["Titre 1"] = {car = {police = "Poppins", taille = 20, g = vrai, coul = "#1F4E79"}, par = {al = "g", av = 20, ap = 8, il = 1.1}, suivant = "Normal"}
    s["Titre 2"] = {car = {police = "Poppins Medium", taille = 16, coul = "#2E75B6"}, par = {al = "g", av = 14, ap = 6, il = 1.1}, suivant = "Normal"}
    s["Titre 3"] = {car = {police = "Poppins Medium", taille = 13, coul = "#2E75B6"}, par = {al = "g", av = 12, ap = 4, il = 1.1}, suivant = "Normal"}
    s["Citation"] = {car = {police = "Lora", taille = 12, i = vrai, coul = "#404040"}, par = {al = "g", av = 8, ap = 8, il = 1.2, rg = 28, rd = 28}, suivant = "Normal"}
    s["Code"] = {car = {police = "DejaVu Sans Mono", taille = 10.5}, par = {al = "g", av = 0, ap = 0, il = 1.1, trame = "#F2F2F2"}, suivant = "Code"}
    s["Légende"] = {car = {police = "Poppins Light", taille = 10, i = vrai, coul = "#595959"}, par = {al = "c", av = 4, ap = 10, il = 1}, suivant = "Normal"}
    s["Adresse"] = {car = {police = "Poppins Light", taille = 12}, par = {al = "g", av = 0, ap = 0, il = 1.15}, suivant = "Adresse"}
    s["Note de bas de page"] = {car = {police = "Poppins Light", taille = 10}, par = {al = "g", av = 0, ap = 2, il = 1.05}, suivant = "Note de bas de page"}
    s["En-tête"] = {car = {police = "Poppins Light", taille = 9.5, coul = "#595959"}, par = {al = "c", av = 0, ap = 0, il = 1}, suivant = "En-tête"}
    TXS.styles = s
    TXS.ordre_styles = {"Normal", "Titre", "Sous-titre", "Titre 1", "Titre 2", "Titre 3", "Citation", "Code", "Légende", "Adresse", "Note de bas de page", "En-tête"}
  finsi
retourner TXS.styles

fonction TX_FORMATS_PAGE()
  && formats de papier (points)
retourner {{"A4", 595.28, 841.89}, {"A5", 419.53, 595.28}, {"A3", 841.89, 1190.55}, {"Lettre US", 612, 792}, {"Légal US", 612, 1008}, ;
           {"Enveloppe DL", 311.81, 623.62}, {"Enveloppe C5", 459.21, 649.13}, {"B5", 498.9, 708.66}}

fonction TX_NOUVEAU(titre)
  locale m = 70.87
  locale d = {genre = "texte", chemin = nul, titre = titre ou "Sans titre", modifie = faux, ;
              page = {format = "A4", largeur = 595.28, hauteur = 841.89, paysage = faux, marges = {haut = m, bas = m, gauche = m, droite = m}, ;
                      colonnes = 1, ecart = 21.26, entete = nul, pied = nul, premiere_differente = faux, numero_debut = 1, ;
                      dist_entete = 28, dist_pied = 28}, ;
              blocs = {}, props = {titre = "", sujet = "", auteur = REG.auteur ou "", motscles = "", commentaires = ""}, notes = {}, ;
              annuler = {}, retablir = {}, version = 0}
  inserer(d.blocs, TX_PARA("Normal", ""))
retourner d

fonction TX_PARA(style, texte, props)
  locale p = {genre = "p", style = style ou "Normal", runs = {}}
  locale r = {t = texte ou ""}
  si props <> nul
    pour chaque k, v dans props
      r[k] = v
    suivant
  finsi
  inserer(p.runs, r)
retourner p

&& ------------------------------------------------------------------ propriétés effectives

fonction TX_PAR(p, cle)
  && propriété de paragraphe : directe, sinon celle du style, sinon valeur par défaut
  locale K = majuscule(cle)
  locale v = p[K]
  si v <> nul
    retourner v
  finsi
  locale st = TX_STYLES()[p.style ou "Normal"] ou TX_STYLES()["Normal"]
  v = st.par[K]
  si v <> nul
    retourner v
  finsi
  faire cas
  cas cle = "al"
    retourner "g"
  cas cle = "il"
    retourner 1.15
  fincas
retourner 0

fonction TX_CAR(p, r, cle)
  && propriété de caractère d'un segment : directe, sinon celle du style du paragraphe
  locale K = majuscule(cle)
  locale v = nul
  si r <> nul
    v = r[K]
  finsi
  si v <> nul
    retourner v
  finsi
  locale st = TX_STYLES()[p.style ou "Normal"] ou TX_STYLES()["Normal"]
  v = st.car[K]
  si v <> nul
    retourner v
  finsi
  faire cas
  cas cle = "police"
    retourner POLICE_STANDARD()
  cas cle = "taille"
    retourner TAILLE_STANDARD()
  cas cle = "coul"
    retourner "#000000"
  fincas
retourner faux

fonction TX_CLES_CAR()
retourner {"POLICE", "TAILLE", "G", "I", "S", "B", "COUL", "FOND", "POS", "LIEN", "CHAMP", "NOTE", "MAJ"}

&& ------------------------------------------------------------------ texte d'un paragraphe

fonction P_TXT(p)
  locale l = {}
  pour chaque r dans p.runs
    inserer(l, r.t)
  suivant
retourner joindre(l, "")

fonction P_LONG(p)
  si p.genre <> "p"
    retourner 0
  finsi
  locale n = 0
  pour chaque r dans p.runs
    n += #r.t
  suivant
retourner n

fonction RUN_EGAUX(a, b)
  pour chaque k dans TX_CLES_CAR()
    locale x = a[k], y = b[k]
    si x = faux
      x = nul
    finsi
    si y = faux
      y = nul
    finsi
    si x <> y
      retourner faux
    finsi
  suivant
retourner vrai

procedure P_NORMALISER(p)
  && fusionne les segments voisins identiques, retire les vides (au moins un segment reste)
  locale r = {}
  pour chaque x dans p.runs
    si x.t <> "" ou #p.runs = 1
      si #r > 0 et RUN_EGAUX(r[#r], x) et x.champ = nul et r[#r].champ = nul et x.note = nul et r[#r].note = nul
        r[#r].t = r[#r].t + x.t
      sinon
        inserer(r, x)
      finsi
    finsi
  suivant
  si #r = 0
    locale vide = COPIE(p.runs[1] ou {})
    vide.t = ""
    vide.champ = nul
    vide.note = nul
    inserer(r, vide)
  finsi
  p.runs = r
  p.v = TX_VERSION()
retourner

fonction P_COUPER(p, o)
  && garantit une frontière de segment à la position o ; renvoie l'index du segment qui commence en o
  locale pos_ = 0
  pour i = 1 a #p.runs
    locale r = p.runs[i]
    locale n = #r.t
    si o = pos_
      retourner i
    finsi
    si o > pos_ et o < pos_ + n
      locale r2 = COPIE(r)
      r2.t = souschaine(r.t, o - pos_ + 1)
      r.t = gauche(r.t, o - pos_)
      inserer(p.runs, r2, i + 1)
      retourner i + 1
    finsi
    pos_ += n
  suivant
retourner #p.runs + 1

fonction P_PROPS_A(p, o)
  && propriétés de caractère à la position o (celles du caractère précédent)
  locale pos_ = 0
  locale dernier = p.runs[1]
  pour chaque r dans p.runs
    locale n = #r.t
    si o > pos_ et o <= pos_ + n
      retourner r
    finsi
    si o = 0 et n >= 0
      retourner r
    finsi
    pos_ += n
    dernier = r
  suivant
retourner dernier

fonction PROPS_SANS_TEXTE(r)
  locale c = {}
  pour chaque k dans TX_CLES_CAR()
    si r[k] <> nul et k <> "CHAMP" et k <> "NOTE"
      c[k] = r[k]
    finsi
  suivant
retourner c

procedure P_INSERER(p, o, texte, props)
  && insère du texte en o avec les propriétés données (ou celles du caractère précédent)
  si texte = ""
    retourner
  finsi
  locale st = props
  si st = nul
    st = PROPS_SANS_TEXTE(P_PROPS_A(p, o))
  finsi
  locale i = P_COUPER(p, o)
  locale r = COPIE(st)
  r.t = texte
  inserer(p.runs, r, i)
  P_NORMALISER(p)
retourner

procedure P_INSERER_RUNS(p, o, runs)
  && insère des segments (collage) en o
  locale i = P_COUPER(p, o)
  pour chaque r dans runs
    inserer(p.runs, COPIE(r), i)
    i += 1
  suivant
  P_NORMALISER(p)
retourner

procedure P_SUPPRIMER(p, a, b)
  && retire les caractères [a, b)
  si b <= a
    retourner
  finsi
  locale i = P_COUPER(p, a)
  locale j = P_COUPER(p, b)
  pour k = j - 1 a i pas -1
    retirer(p.runs, k)
  suivant
  si #p.runs = 0
    inserer(p.runs, {t = ""})
  finsi
  P_NORMALISER(p)
retourner

fonction P_EXTRAIRE(p, a, b)
  && copie des segments [a, b)
  locale r = {}
  locale pos_ = 0
  pour chaque x dans p.runs
    locale n = #x.t
    locale d = max(a, pos_), f = min(b, pos_ + n)
    si f > d
      locale c = COPIE(x)
      c.t = souschaine(x.t, d - pos_ + 1, f - d)
      inserer(r, c)
    finsi
    pos_ += n
  suivant
retourner r

procedure P_APPLIQUER(p, a, b, cle, valeur)
  && met une propriété de caractère sur [a, b)
  si b <= a
    retourner
  finsi
  locale i = P_COUPER(p, a)
  locale j = P_COUPER(p, b)
  pour k = i a j - 1
    p.runs[k][majuscule(cle)] = valeur
  suivant
  P_NORMALISER(p)
retourner

fonction P_COPIE_VIDE(p)
  && nouveau paragraphe qui hérite du style et de la mise en forme de p
  locale n = {genre = "p", style = p.style, runs = {}}
  pour chaque k dans {"AL", "RG", "RD", "R1", "AV", "AP", "IL", "BORD", "TRAME"}
    n[k] = p[k]
  suivant
  si p.liste <> nul
    n.liste = COPIE(p.liste)
  finsi
retourner n

&& ------------------------------------------------------------------ sélection

fonction POS(b, o)
retourner {b = b, o = o}

fonction POS_AVANT(x, y)
  && x strictement avant y
retourner x.b < y.b ou (x.b = y.b et x.o < y.o)

fonction POS_EGALES(x, y)
retourner x.b = y.b et x.o = y.o

fonction SEL_BORNES(s)
  && {debut, fin} ordonnés
  si POS_AVANT(s.c, s.a)
    retourner {d = s.c, z = s.a}
  finsi
retourner {d = s.a, z = s.c}

fonction SEL_VIDE(s)
retourner POS_EGALES(s.a, s.c)

fonction TX_VERSION()
  && numéro de version unique (tous documents confondus) : sert de clé aux caches de mise en page et d'affichage
  TXS.vcompteur = (TXS.vcompteur ou 0) + 1
retourner TXS.vcompteur
