&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Tableur : moteur de calcul. Formules en français (=SOMME(A1:A9;2)), références relatives
&& et absolues ($A$1), autres feuilles (Feuille2!B3), noms de plages, 120 fonctions ; traduction
&& vers et depuis OpenFormula (ODF 1.3, ISO/IEC 26300-2) pour l'enregistrement en .ods.

&& ------------------------------------------------------------------ adresses

fonction COL_NOM(c)
  locale s = ""
  tantque c > 0
    locale r = (c - 1) % 26
    s = car(65 + r) + s
    c = entier((c - 1) / 26)
  fintantque
retourner s

fonction COL_NUM(s)
  locale n = 0
  pour chaque ch dans caracteres(majuscule(s))
    n = n * 26 + code(ch) - 64
  suivant
retourner n

fonction CLE(r, c)
retourner r * 4096 + c

fonction ADRESSE(r, c)
retourner COL_NOM(c) + r

fonction LIRE_ADRESSE(s)
  && « B12 » ou « $B$12 » → {r, c} ; nul sinon
  s = majuscule(remplacertexte(rogner(s ou ""), "$", ""))
  locale k = 1
  tantque k <= #s et code(s, k) >= 65 et code(s, k) <= 90
    k += 1
  fintantque
  si k = 1 ou k > #s ou k > 4
    retourner nul
  finsi
  locale r = nombre(souschaine(s, k))
  si r = nul ou r < 1 ou entier(r) <> r ou non SEULEMENT(souschaine(s, k), "0123456789")
    retourner nul
  finsi
retourner {r = r, c = COL_NUM(gauche(s, k - 1))}

fonction ERR(code_)
retourner {err = code_}

fonction EST_ERR(v)
retourner type(v) = "table" et v.err <> nul

&& ------------------------------------------------------------------ analyse lexicale

fonction TB_LEXER(s)
  && jetons : {t = num|str|ident|ref|op|lp|rp|sep|colon, v}
  locale cs = caracteres(s)
  locale n = #cs
  locale toks = {}
  locale i = 1
  tantque i <= n
    locale c = cs[i]
    faire cas
    cas c = " " ou c = car(9) ou c = car(10)
      i += 1
    cas c = "\""
      locale j = i + 1
      locale buf = {}
      tantque j <= n
        si cs[j] = "\""
          si j < n et cs[j + 1] = "\""
            inserer(buf, "\"")
            j += 2
          sinon
            sortir
          finsi
        sinon
          inserer(buf, cs[j])
          j += 1
        finsi
      fintantque
      inserer(toks, {t = "str", v = joindre(buf, "")})
      i = j + 1
    cas contient("0123456789", c) ou (c = "," et i < n et contient("0123456789", cs[i + 1]))
      locale j = i
      locale buf = {}
      tantque j <= n et (contient("0123456789", cs[j]) ou cs[j] = "," ou cs[j] = ".")
        inserer(buf, sisinon(cs[j] = ",", ".", cs[j]))
        j += 1
      fintantque
      si j <= n et (cs[j] = "E" ou cs[j] = "e") et j < n et (contient("0123456789", cs[j + 1]) ou ((cs[j + 1] = "-" ou cs[j + 1] = "+") et j + 1 < n))
        inserer(buf, "e")
        j += 1
        inserer(buf, cs[j])
        j += 1
        tantque j <= n et contient("0123456789", cs[j])
          inserer(buf, cs[j])
          j += 1
        fintantque
      finsi
      && « 12:30 » n'est pas un nombre mais une plage de lignes : non géré, on garde le nombre
      inserer(toks, {t = "num", v = nombre(joindre(buf, "")) ou 0})
      i = j
    cas c = "'"
      && nom de feuille entre apostrophes : 'Ma feuille'!A1
      locale j = i + 1
      locale buf = {}
      tantque j <= n et cs[j] <> "'"
        inserer(buf, cs[j])
        j += 1
      fintantque
      inserer(toks, {t = "feuille", v = joindre(buf, "")})
      i = j + 1
      si i <= n et cs[i] = "!"
        i += 1
      finsi
    cas EST_LETTRE(c) ou c = "$" ou c = "_"
      locale j = i
      locale buf = {}
      tantque j <= n et (EST_LETTRE(cs[j]) ou cs[j] = "$" ou cs[j] = "_" ou cs[j] = ".")
        inserer(buf, cs[j])
        j += 1
      fintantque
      locale mot = joindre(buf, "")
      si j <= n et cs[j] = "!"
        inserer(toks, {t = "feuille", v = mot})
        i = j + 1
      sinon
        locale a = nul
        si non contient(mot, ".")
          a = LIRE_ADRESSE(mot)
        finsi
        si a <> nul et (j > n ou cs[j] <> "(")
          locale parts = TB_DOLLARS(mot)
          inserer(toks, {t = "ref", r = a.r, c = a.c, ar = parts.ar, ac = parts.ac})
        sinon
          inserer(toks, {t = "ident", v = majuscule(mot)})
        finsi
        i = j
      finsi
    cas c = "("
      inserer(toks, {t = "lp"})
      i += 1
    cas c = ")"
      inserer(toks, {t = "rp"})
      i += 1
    cas c = ";"
      inserer(toks, {t = "sep"})
      i += 1
    cas c = ":"
      inserer(toks, {t = "colon"})
      i += 1
    cas c = "<" ou c = ">"
      si i < n et (cs[i + 1] = "=" ou (c = "<" et cs[i + 1] = ">"))
        inserer(toks, {t = "op", v = c + cs[i + 1]})
        i += 2
      sinon
        inserer(toks, {t = "op", v = c})
        i += 1
      finsi
    cas contient("+-*/^&=%", c)
      inserer(toks, {t = "op", v = c})
      i += 1
    autrement
      erreur "caractère inattendu « " + c + " »"
    fincas
  fintantque
retourner toks

fonction TB_DOLLARS(mot)
  && $A$1 : colonne absolue (ac), ligne absolue (ar)
  locale ac = commencepar(mot, "$")
  locale reste = sisinon(ac, souschaine(mot, 2), mot)
retourner {ac = ac, ar = contient(reste, "$")}

&& ------------------------------------------------------------------ analyse syntaxique

fonction TB_ANALYSER(formule)
  && formule sans le « = » → arbre
  locale P = {toks = TB_LEXER(formule), i = 1}
  locale a = TBP_COMPARAISON(P)
  si P.i <= #P.toks
    erreur "élément inattendu dans la formule"
  finsi
retourner a

fonction TBP_VOIR(P)
retourner P.toks[P.i]

fonction TBP_OP(P, ops)
  locale t = P.toks[P.i]
  si t <> nul et t.t = "op" et contient(ops, t.v)
    P.i += 1
    retourner t.v
  finsi
retourner nul

fonction TBP_COMPARAISON(P)
  locale a = TBP_CONCAT(P)
  locale o = TBP_OP(P, {"=", "<>", "<", ">", "<=", ">="})
  tantque o <> nul
    a = {k = "op", o = o, a = a, b = TBP_CONCAT(P)}
    o = TBP_OP(P, {"=", "<>", "<", ">", "<=", ">="})
  fintantque
retourner a

fonction TBP_CONCAT(P)
  locale a = TBP_ADD(P)
  tantque TBP_OP(P, {"&"}) <> nul
    a = {k = "op", o = "&", a = a, b = TBP_ADD(P)}
  fintantque
retourner a

fonction TBP_ADD(P)
  locale a = TBP_MUL(P)
  locale o = TBP_OP(P, {"+", "-"})
  tantque o <> nul
    a = {k = "op", o = o, a = a, b = TBP_MUL(P)}
    o = TBP_OP(P, {"+", "-"})
  fintantque
retourner a

fonction TBP_MUL(P)
  locale a = TBP_PUIS(P)
  locale o = TBP_OP(P, {"*", "/"})
  tantque o <> nul
    a = {k = "op", o = o, a = a, b = TBP_PUIS(P)}
    o = TBP_OP(P, {"*", "/"})
  fintantque
retourner a

fonction TBP_PUIS(P)
  locale a = TBP_UNAIRE(P)
  tantque TBP_OP(P, {"^"}) <> nul
    a = {k = "op", o = "^", a = a, b = TBP_UNAIRE(P)}
  fintantque
retourner a

fonction TBP_UNAIRE(P)
  si TBP_OP(P, {"-"}) <> nul
    retourner {k = "neg", a = TBP_UNAIRE(P)}
  finsi
  si TBP_OP(P, {"+"}) <> nul
    retourner TBP_UNAIRE(P)
  finsi
  locale a = TBP_PRIMAIRE(P)
  tantque TBP_OP(P, {"%"}) <> nul
    a = {k = "pct", a = a}
  fintantque
retourner a

fonction TBP_PRIMAIRE(P)
  locale t = P.toks[P.i]
  si t = nul
    erreur "formule incomplète"
  finsi
  P.i += 1
  faire cas
  cas t.t = "num"
    retourner {k = "n", v = t.v}
  cas t.t = "str"
    retourner {k = "s", v = t.v}
  cas t.t = "lp"
    locale a = TBP_COMPARAISON(P)
    TBP_ATTENDRE(P, "rp")
    retourner a
  cas t.t = "feuille"
    locale r = P.toks[P.i]
    si r = nul ou r.t <> "ref"
      erreur "référence attendue après « " + t.v + "! »"
    finsi
    P.i += 1
    retourner TBP_PLAGE(P, {k = "ref", f = t.v, r = r.r, c = r.c, ar = r.ar, ac = r.ac})
  cas t.t = "ref"
    retourner TBP_PLAGE(P, {k = "ref", r = t.r, c = t.c, ar = t.ar, ac = t.ac})
  cas t.t = "ident"
    locale s = P.toks[P.i]
    si s <> nul et s.t = "lp"
      P.i += 1
      locale args = {}
      si P.toks[P.i] <> nul et P.toks[P.i].t = "rp"
        P.i += 1
      sinon
        tantque vrai
          && argument vide : FONCTION(a;;b)
          si P.toks[P.i] <> nul et (P.toks[P.i].t = "sep" ou P.toks[P.i].t = "rp")
            inserer(args, {k = "vide"})
          sinon
            inserer(args, TBP_COMPARAISON(P))
          finsi
          locale u = P.toks[P.i]
          si u = nul
            erreur "parenthèse fermante manquante"
          finsi
          P.i += 1
          si u.t = "rp"
            sortir
          finsi
          si u.t <> "sep"
            erreur "« ; » attendu entre les arguments"
          finsi
        fintantque
      finsi
      retourner {k = "fn", nom = t.v, args = args}
    finsi
    si t.v = "VRAI" ou t.v = "TRUE"
      retourner {k = "b", v = vrai}
    finsi
    si t.v = "FAUX" ou t.v = "FALSE"
      retourner {k = "b", v = faux}
    finsi
    retourner {k = "nom", v = t.v}
  fincas
  erreur "élément inattendu"
retourner nul

procedure TBP_ATTENDRE(P, genre)
  locale t = P.toks[P.i]
  si t = nul ou t.t <> genre
    erreur "parenthèse fermante manquante"
  finsi
  P.i += 1
retourner

fonction TBP_PLAGE(P, a)
  locale t = P.toks[P.i]
  si t <> nul et t.t = "colon"
    P.i += 1
    locale b = P.toks[P.i]
    si b = nul ou b.t <> "ref"
      erreur "fin de plage attendue après « : »"
    finsi
    P.i += 1
    retourner {k = "plage", f = a.f, r1 = min(a.r, b.r), c1 = min(a.c, b.c), r2 = max(a.r, b.r), c2 = max(a.c, b.c)}
  finsi
retourner a

&& ------------------------------------------------------------------ valeurs

fonction TB_FEUILLE_NOMMEE(nom)
  pour chaque f dans TBS.calc_cl.feuilles
    si minuscule(f.nom) = minuscule(nom)
      retourner f
    finsi
  suivant
retourner nul

fonction TB_VALEUR(f, r, c)
  && valeur d'une cellule (formule calculée à la demande, cycles détectés)
  locale cel = f.cel[CLE(r, c)]
  si cel = nul
    retourner nul
  finsi
  si cel.f = nul
    retourner cel.val
  finsi
  si cel.passe = TBS.passe
    retourner cel.val
  finsi
  si cel.encours
    retourner ERR("#RÉF!")
  finsi
  cel.encours = vrai
  locale v = nul
  essayer
    si cel.ast = nul
      cel.ast = TB_ANALYSER(souschaine(cel.f, 2))
    finsi
    locale ctx = {f = f, r = r, c = c}
    v = TB_SCALAIRE(TB_EVAL(cel.ast, ctx), ctx)
  capturer e
    v = ERR(sisinon(type(e) = "table" et e.err <> nul, e.err, "#NOM?"))
    cel.message = chaine(e)
  finessayer
  cel.encours = faux
  cel.val = v
  cel.passe = TBS.passe
retourner v

fonction TB_SCALAIRE(v, ctx)
  && une plage utilisée comme valeur : intersection implicite, sinon première cellule
  si type(v) = "table" et v.plage
    si v.r1 = v.r2 et v.c1 = v.c2
      retourner TB_VALEUR(v.f, v.r1, v.c1)
    finsi
    si v.c1 = v.c2 et ctx.r >= v.r1 et ctx.r <= v.r2
      retourner TB_VALEUR(v.f, ctx.r, v.c1)
    finsi
    si v.r1 = v.r2 et ctx.c >= v.c1 et ctx.c <= v.c2
      retourner TB_VALEUR(v.f, v.r1, ctx.c)
    finsi
    retourner ERR("#VALEUR!")
  finsi
retourner v

procedure TB_RECALCULER(cl)
  TBS.passe = (TBS.passe ou 0) + 1
  TBS.calc_cl = cl
  pour chaque f dans cl.feuilles
    pour chaque k, cel dans f.cel
      si cel.f <> nul
        TB_VALEUR(f, entier(k / 4096), k % 4096)
      finsi
    suivant
  suivant
retourner

fonction TB_EVAL(a, ctx)
  locale k = a.k
  faire cas
  cas k = "n" ou k = "s" ou k = "b"
    retourner a.v
  cas k = "vide"
    retourner nul
  cas k = "ref"
    locale f = ctx.f
    si a.f <> nul
      f = TB_FEUILLE_NOMMEE(a.f)
      si f = nul
        retourner ERR("#RÉF!")
      finsi
    finsi
    retourner {plage = vrai, f = f, r1 = a.r, c1 = a.c, r2 = a.r, c2 = a.c}
  cas k = "plage"
    locale f = ctx.f
    si a.f <> nul
      f = TB_FEUILLE_NOMMEE(a.f)
      si f = nul
        retourner ERR("#RÉF!")
      finsi
    finsi
    retourner {plage = vrai, f = f, r1 = a.r1, c1 = a.c1, r2 = a.r2, c2 = a.c2}
  cas k = "nom"
    locale def = (TBS.calc_cl.noms ou {})[a.v]
    si def = nul
      retourner ERR("#NOM?")
    finsi
    locale f = TB_FEUILLE_NOMMEE(def.feuille) ou ctx.f
    retourner {plage = vrai, f = f, r1 = def.r1, c1 = def.c1, r2 = def.r2, c2 = def.c2}
  cas k = "neg"
    locale x = TB_NUM(TB_SCALAIRE(TB_EVAL(a.a, ctx), ctx))
    si EST_ERR(x)
      retourner x
    finsi
    retourner -x
  cas k = "pct"
    locale x = TB_NUM(TB_SCALAIRE(TB_EVAL(a.a, ctx), ctx))
    si EST_ERR(x)
      retourner x
    finsi
    retourner x / 100
  cas k = "op"
    retourner TB_OPERATION(a.o, TB_SCALAIRE(TB_EVAL(a.a, ctx), ctx), TB_SCALAIRE(TB_EVAL(a.b, ctx), ctx))
  cas k = "fn"
    retourner TB_FONCTION(a.nom, a.args, ctx)
  fincas
retourner ERR("#VALEUR!")

fonction TB_NUM(v)
  && conversion en nombre (texte numérique accepté) ; erreur sinon
  si v = nul
    retourner 0
  finsi
  locale t = type(v)
  si t = "nombre"
    retourner v
  finsi
  si t = "logique"
    retourner sisinon(v, 1, 0)
  finsi
  si EST_ERR(v)
    retourner v
  finsi
  si t = "chaine"
    si rogner(v) = ""
      retourner 0
    finsi
    locale n = NOMBRE_FR(v)
    si n = nul
      retourner ERR("#VALEUR!")
    finsi
    retourner n
  finsi
retourner ERR("#VALEUR!")

fonction TB_TXT(v)
  si v = nul
    retourner ""
  finsi
  si type(v) = "logique"
    retourner sisinon(v, "VRAI", "FAUX")
  finsi
  si type(v) = "nombre"
    retourner FMT_NOMBRE(v)
  finsi
retourner chaine(v)

fonction TB_COMPARER(x, y)
  && -1, 0, 1 : nombres < textes < logiques (comme les tableurs)
  locale rx = sisinon(x = nul, 0, sisinon(type(x) = "nombre", 1, sisinon(type(x) = "chaine", 2, 3)))
  locale ry = sisinon(y = nul, 0, sisinon(type(y) = "nombre", 1, sisinon(type(y) = "chaine", 2, 3)))
  si rx = 0
    x = sisinon(ry = 2, "", sisinon(ry = 3, faux, 0))
    rx = max(ry, 1)
  finsi
  si ry = 0
    y = sisinon(rx = 2, "", sisinon(rx = 3, faux, 0))
    ry = rx
  finsi
  si rx <> ry
    retourner sisinon(rx < ry, -1, 1)
  finsi
  si rx = 2
    x = minuscule(x)
    y = minuscule(y)
  finsi
  si rx = 3
    x = sisinon(x, 1, 0)
    y = sisinon(y, 1, 0)
  finsi
  si x < y
    retourner -1
  finsi
  si x > y
    retourner 1
  finsi
retourner 0

fonction TB_OPERATION(o, x, y)
  si EST_ERR(x)
    retourner x
  finsi
  si EST_ERR(y)
    retourner y
  finsi
  si o = "&"
    retourner TB_TXT(x) + TB_TXT(y)
  finsi
  si contient({"=", "<>", "<", ">", "<=", ">="}, o)
    locale c = TB_COMPARER(x, y)
    faire cas
    cas o = "="
      retourner c = 0
    cas o = "<>"
      retourner c <> 0
    cas o = "<"
      retourner c < 0
    cas o = ">"
      retourner c > 0
    cas o = "<="
      retourner c <= 0
    fincas
    retourner c >= 0
  finsi
  locale a = TB_NUM(x)
  locale b = TB_NUM(y)
  si EST_ERR(a)
    retourner a
  finsi
  si EST_ERR(b)
    retourner b
  finsi
  faire cas
  cas o = "+"
    retourner a + b
  cas o = "-"
    retourner a - b
  cas o = "*"
    retourner a * b
  cas o = "/"
    si b = 0
      retourner ERR("#DIV/0!")
    finsi
    retourner a / b
  cas o = "^"
    si a < 0 et b <> entier(b)
      retourner ERR("#NOMBRE!")
    finsi
    retourner a ^ b
  fincas
retourner ERR("#VALEUR!")

&& ------------------------------------------------------------------ arguments

fonction TB_VALEURS(v)
  && toutes les valeurs d'une plage (ligne par ligne), ou la valeur seule
  si type(v) = "table" et v.plage
    locale l = {}
    pour r = v.r1 a min(v.r2, v.r1 + 100000)
      pour c = v.c1 a v.c2
        inserer(l, TB_VALEUR(v.f, r, c))
      suivant
    suivant
    retourner l
  finsi
retourner {v}

procedure TB_COLLECTER(args, ctx, sortie, mode)
  && mode « nb » : nombres seuls (texte des plages ignoré) ; « tout » : toutes les valeurs non vides
  pour chaque a dans args
    locale v = TB_EVAL(a, ctx)
    si type(v) = "table" et v.plage
      pour chaque x dans TB_VALEURS(v)
        si mode = "tout"
          si x <> nul et x <> ""
            inserer(sortie, x)
          finsi
        sinonsi type(x) = "nombre" ou EST_ERR(x)
          inserer(sortie, x)
        finsi
      suivant
    sinonsi a.k <> "vide"
      si mode = "tout"
        inserer(sortie, v)
      sinon
        inserer(sortie, TB_NUM(v))
      finsi
    finsi
  suivant
retourner

fonction TB_NOMBRES(args, ctx)
  locale l = {}
  TB_COLLECTER(args, ctx, l, "nb")
  pour chaque x dans l
    si EST_ERR(x)
      retourner x
    finsi
  suivant
retourner l

fonction TB_ARG(args, i, ctx)
  si args[i] = nul
    retourner nul
  finsi
retourner TB_SCALAIRE(TB_EVAL(args[i], ctx), ctx)

fonction TB_ARGN(args, i, ctx, defaut)
  si args[i] = nul ou args[i].k = "vide"
    retourner defaut
  finsi
retourner TB_NUM(TB_ARG(args, i, ctx))

fonction TB_CRITERE(x, crit)
  && critère de NB.SI, SOMME.SI : 5, ">5", "<>a", "=b", "pom*"
  si type(crit) = "nombre"
    retourner type(x) = "nombre" et x = crit
  finsi
  locale s = TB_TXT(crit)
  locale op = "="
  pour chaque o dans {"<>", ">=", "<=", "=", ">", "<"}
    si commencepar(s, o)
      op = o
      s = souschaine(s, #o + 1)
      sortir
    finsi
  suivant
  locale n = NOMBRE_FR(s)
  si n <> nul
    si type(x) = "chaine"
      x = NOMBRE_FR(x)
    finsi
    si type(x) <> "nombre"
      retourner op = "<>"
    finsi
    retourner TB_OPERATION(op, x, n) = vrai
  finsi
  locale tx = minuscule(TB_TXT(x))
  locale ts = minuscule(s)
  locale egal = faux
  si contient(ts, "*") ou contient(ts, "?")
    egal = JOKER(tx, ts)
  sinon
    egal = tx = ts
  finsi
  si op = "="
    retourner egal
  finsi
  si op = "<>"
    retourner non egal
  finsi
retourner TB_OPERATION(op, tx, ts) = vrai

fonction JOKER(t, m)
  && motif avec * et ?
  si m = ""
    retourner t = ""
  finsi
  locale c = gauche(m, 1)
  si c = "*"
    pour i = 0 a #t
      si JOKER(souschaine(t, i + 1), souschaine(m, 2))
        retourner vrai
      finsi
    suivant
    retourner faux
  finsi
  si t = ""
    retourner faux
  finsi
  si c = "?" ou c = gauche(t, 1)
    retourner JOKER(souschaine(t, 2), souschaine(m, 2))
  finsi
retourner faux

fonction TB_PLAGE_ARG(args, i, ctx)
  locale v = TB_EVAL(args[i], ctx)
  si type(v) = "table" et v.plage
    retourner v
  finsi
retourner nul

&& ------------------------------------------------------------------ dates (numéros de série : 1 = 31/12/1899)

fonction SERIE_DE_JOURS(j)
retourner j + 25569

fonction JOURS_DE_SERIE(s)
retourner plancher(s) - 25569

&& ------------------------------------------------------------------ fonctions

fonction TB_FONCTIONS()
  && nom français, nom OpenFormula, catégorie, syntaxe
  si TBS.fonctions <> nul
    retourner TBS.fonctions
  finsi
  locale l = {}
  locale d = { ;
    {"SOMME", "SUM", "Math", "SOMME(nombre1; nombre2; …)"}, {"MOYENNE", "AVERAGE", "Statistiques", "MOYENNE(nombre1; …)"}, ;
    {"MIN", "MIN", "Statistiques", "MIN(nombre1; …)"}, {"MAX", "MAX", "Statistiques", "MAX(nombre1; …)"}, ;
    {"NB", "COUNT", "Statistiques", "NB(valeur1; …)"}, {"NBVAL", "COUNTA", "Statistiques", "NBVAL(valeur1; …)"}, ;
    {"NB.VIDE", "COUNTBLANK", "Statistiques", "NB.VIDE(plage)"}, {"NB.SI", "COUNTIF", "Statistiques", "NB.SI(plage; critère)"}, ;
    {"SOMME.SI", "SUMIF", "Math", "SOMME.SI(plage; critère; [plage_somme])"}, {"MOYENNE.SI", "AVERAGEIF", "Statistiques", "MOYENNE.SI(plage; critère; [plage_moyenne])"}, ;
    {"SI", "IF", "Logique", "SI(test; si_vrai; si_faux)"}, {"ET", "AND", "Logique", "ET(test1; test2; …)"}, {"OU", "OR", "Logique", "OU(test1; …)"}, ;
    {"NON", "NOT", "Logique", "NON(test)"}, {"VRAI", "TRUE", "Logique", "VRAI()"}, {"FAUX", "FALSE", "Logique", "FAUX()"}, ;
    {"SIERREUR", "IFERROR", "Logique", "SIERREUR(valeur; si_erreur)"}, ;
    {"ARRONDI", "ROUND", "Math", "ARRONDI(nombre; décimales)"}, {"ARRONDI.SUP", "ROUNDUP", "Math", "ARRONDI.SUP(nombre; décimales)"}, ;
    {"ARRONDI.INF", "ROUNDDOWN", "Math", "ARRONDI.INF(nombre; décimales)"}, {"ARRONDI.AU.MULTIPLE", "MROUND", "Math", "ARRONDI.AU.MULTIPLE(nombre; multiple)"}, ;
    {"ENT", "INT", "Math", "ENT(nombre)"}, {"TRONQUE", "TRUNC", "Math", "TRONQUE(nombre; [décimales])"}, {"ABS", "ABS", "Math", "ABS(nombre)"}, ;
    {"SIGNE", "SIGN", "Math", "SIGNE(nombre)"}, {"RACINE", "SQRT", "Math", "RACINE(nombre)"}, {"PUISSANCE", "POWER", "Math", "PUISSANCE(nombre; puissance)"}, ;
    {"MOD", "MOD", "Math", "MOD(nombre; diviseur)"}, {"QUOTIENT", "QUOTIENT", "Math", "QUOTIENT(numérateur; dénominateur)"}, ;
    {"PGCD", "GCD", "Math", "PGCD(nombre1; …)"}, {"PPCM", "LCM", "Math", "PPCM(nombre1; …)"}, {"FACT", "FACT", "Math", "FACT(nombre)"}, ;
    {"PAIR", "EVEN", "Math", "PAIR(nombre)"}, {"IMPAIR", "ODD", "Math", "IMPAIR(nombre)"}, {"PLAFOND", "CEILING", "Math", "PLAFOND(nombre; [multiple])"}, ;
    {"PLANCHER", "FLOOR", "Math", "PLANCHER(nombre; [multiple])"}, {"PI", "PI", "Math", "PI()"}, {"ALEA", "RAND", "Math", "ALEA()"}, ;
    {"ALEA.ENTRE.BORNES", "RANDBETWEEN", "Math", "ALEA.ENTRE.BORNES(min; max)"}, {"PRODUIT", "PRODUCT", "Math", "PRODUIT(nombre1; …)"}, ;
    {"SOMMEPROD", "SUMPRODUCT", "Math", "SOMMEPROD(plage1; plage2; …)"}, {"SOMME.CARRES", "SUMSQ", "Math", "SOMME.CARRES(nombre1; …)"}, ;
    {"LN", "LN", "Math", "LN(nombre)"}, {"LOG", "LOG", "Math", "LOG(nombre; [base])"}, {"LOG10", "LOG10", "Math", "LOG10(nombre)"}, {"EXP", "EXP", "Math", "EXP(nombre)"}, ;
    {"SIN", "SIN", "Trigonométrie", "SIN(angle)"}, {"COS", "COS", "Trigonométrie", "COS(angle)"}, {"TAN", "TAN", "Trigonométrie", "TAN(angle)"}, ;
    {"ASIN", "ASIN", "Trigonométrie", "ASIN(nombre)"}, {"ACOS", "ACOS", "Trigonométrie", "ACOS(nombre)"}, {"ATAN", "ATAN", "Trigonométrie", "ATAN(nombre)"}, ;
    {"ATAN2", "ATAN2", "Trigonométrie", "ATAN2(x; y)"}, {"DEGRES", "DEGREES", "Trigonométrie", "DEGRES(radians)"}, {"RADIANS", "RADIANS", "Trigonométrie", "RADIANS(degrés)"}, ;
    {"AUJOURDHUI", "TODAY", "Date et heure", "AUJOURDHUI()"}, {"MAINTENANT", "NOW", "Date et heure", "MAINTENANT()"}, ;
    {"DATE", "DATE", "Date et heure", "DATE(année; mois; jour)"}, {"ANNEE", "YEAR", "Date et heure", "ANNEE(date)"}, {"MOIS", "MONTH", "Date et heure", "MOIS(date)"}, ;
    {"JOUR", "DAY", "Date et heure", "JOUR(date)"}, {"JOURSEM", "WEEKDAY", "Date et heure", "JOURSEM(date; [type])"}, ;
    {"HEURE", "HOUR", "Date et heure", "HEURE(heure)"}, {"MINUTE", "MINUTE", "Date et heure", "MINUTE(heure)"}, {"SECONDE", "SECOND", "Date et heure", "SECONDE(heure)"}, ;
    {"TEMPS", "TIME", "Date et heure", "TEMPS(heure; minute; seconde)"}, {"JOURS", "DAYS", "Date et heure", "JOURS(fin; début)"}, ;
    {"FIN.MOIS", "EOMONTH", "Date et heure", "FIN.MOIS(date; mois)"}, {"MOIS.DECALER", "EDATE", "Date et heure", "MOIS.DECALER(date; mois)"}, ;
    {"NB.JOURS.OUVRES", "NETWORKDAYS", "Date et heure", "NB.JOURS.OUVRES(début; fin)"}, ;
    {"CONCATENER", "CONCATENATE", "Texte", "CONCATENER(texte1; …)"}, {"GAUCHE", "LEFT", "Texte", "GAUCHE(texte; [n])"}, {"DROITE", "RIGHT", "Texte", "DROITE(texte; [n])"}, ;
    {"STXT", "MID", "Texte", "STXT(texte; début; n)"}, {"NBCAR", "LEN", "Texte", "NBCAR(texte)"}, {"MAJUSCULE", "UPPER", "Texte", "MAJUSCULE(texte)"}, ;
    {"MINUSCULE", "LOWER", "Texte", "MINUSCULE(texte)"}, {"NOMPROPRE", "PROPER", "Texte", "NOMPROPRE(texte)"}, {"SUPPRESPACE", "TRIM", "Texte", "SUPPRESPACE(texte)"}, ;
    {"TROUVE", "FIND", "Texte", "TROUVE(cherché; texte; [début])"}, {"CHERCHE", "SEARCH", "Texte", "CHERCHE(cherché; texte; [début])"}, ;
    {"SUBSTITUE", "SUBSTITUTE", "Texte", "SUBSTITUE(texte; ancien; nouveau)"}, {"REMPLACER", "REPLACE", "Texte", "REMPLACER(texte; début; n; nouveau)"}, ;
    {"REPT", "REPT", "Texte", "REPT(texte; n)"}, {"TEXTE", "TEXT", "Texte", "TEXTE(nombre; format)"}, {"CNUM", "VALUE", "Texte", "CNUM(texte)"}, ;
    {"CAR", "CHAR", "Texte", "CAR(code)"}, {"CODE", "CODE", "Texte", "CODE(texte)"}, {"EXACT", "EXACT", "Texte", "EXACT(texte1; texte2)"}, ;
    {"DEVISE", "DOLLAR", "Texte", "DEVISE(nombre; [décimales])"}, {"CTXT", "FIXED", "Texte", "CTXT(nombre; [décimales])"}, ;
    {"ESTNUM", "ISNUMBER", "Information", "ESTNUM(valeur)"}, {"ESTTEXTE", "ISTEXT", "Information", "ESTTEXTE(valeur)"}, {"ESTVIDE", "ISBLANK", "Information", "ESTVIDE(valeur)"}, ;
    {"ESTERREUR", "ISERROR", "Information", "ESTERREUR(valeur)"}, {"ESTLOGIQUE", "ISLOGICAL", "Information", "ESTLOGIQUE(valeur)"}, {"ESTNA", "ISNA", "Information", "ESTNA(valeur)"}, ;
    {"NA", "NA", "Information", "NA()"}, {"LIGNE", "ROW", "Information", "LIGNE([référence])"}, {"COLONNE", "COLUMN", "Information", "COLONNE([référence])"}, ;
    {"LIGNES", "ROWS", "Information", "LIGNES(plage)"}, {"COLONNES", "COLUMNS", "Information", "COLONNES(plage)"}, ;
    {"RECHERCHEV", "VLOOKUP", "Recherche", "RECHERCHEV(valeur; table; colonne; [approché])"}, {"RECHERCHEH", "HLOOKUP", "Recherche", "RECHERCHEH(valeur; table; ligne; [approché])"}, ;
    {"RECHERCHE", "LOOKUP", "Recherche", "RECHERCHE(valeur; plage_cherchée; [plage_résultat])"}, {"INDEX", "INDEX", "Recherche", "INDEX(plage; ligne; [colonne])"}, ;
    {"EQUIV", "MATCH", "Recherche", "EQUIV(valeur; plage; [type])"}, {"CHOISIR", "CHOOSE", "Recherche", "CHOISIR(index; valeur1; …)"}, ;
    {"VPM", "PMT", "Finances", "VPM(taux; nb_périodes; va; [vc]; [type])"}, {"VA", "PV", "Finances", "VA(taux; nb_périodes; vpm; [vc]; [type])"}, ;
    {"VC", "FV", "Finances", "VC(taux; nb_périodes; vpm; [va]; [type])"}, {"NPM", "NPER", "Finances", "NPM(taux; vpm; va; [vc]; [type])"}, ;
    {"TAUX", "RATE", "Finances", "TAUX(nb_périodes; vpm; va; [vc]; [type])"}, {"VAN", "NPV", "Finances", "VAN(taux; flux1; …)"}, ;
    {"TRI", "IRR", "Finances", "TRI(flux; [estimation])"}, {"AMORLIN", "SLN", "Finances", "AMORLIN(coût; valeur_résiduelle; durée)"}, ;
    {"DDB", "DDB", "Finances", "DDB(coût; résiduelle; durée; période; [facteur])"}, {"SYD", "SYD", "Finances", "SYD(coût; résiduelle; durée; période)"}, ;
    {"INTPER", "IPMT", "Finances", "INTPER(taux; période; nb_périodes; va)"}, {"PRINCPER", "PPMT", "Finances", "PRINCPER(taux; période; nb_périodes; va)"}, ;
    {"ECARTYPE", "STDEV", "Statistiques", "ECARTYPE(nombre1; …)"}, {"ECARTYPEP", "STDEVP", "Statistiques", "ECARTYPEP(nombre1; …)"}, ;
    {"VAR", "VAR", "Statistiques", "VAR(nombre1; …)"}, {"VAR.P", "VARP", "Statistiques", "VAR.P(nombre1; …)"}, {"MEDIANE", "MEDIAN", "Statistiques", "MEDIANE(nombre1; …)"}, ;
    {"MODE", "MODE", "Statistiques", "MODE(nombre1; …)"}, {"RANG", "RANK", "Statistiques", "RANG(nombre; plage; [ordre])"}, ;
    {"GRANDE.VALEUR", "LARGE", "Statistiques", "GRANDE.VALEUR(plage; k)"}, {"PETITE.VALEUR", "SMALL", "Statistiques", "PETITE.VALEUR(plage; k)"}}
  pour chaque x dans d
    inserer(l, {fr = x[1], of = x[2], cat = x[3], syntaxe = x[4]})
  suivant
  TBS.fonctions = l
  TBS.fr_of = {}
  TBS.of_fr = {}
  pour chaque x dans l
    TBS.fr_of[x.fr] = x.of
    TBS.of_fr[x.of] = x.fr
  suivant
retourner l

fonction TB_STAT(l, quoi)
  locale n = #l
  si n = 0
    retourner ERR("#DIV/0!")
  finsi
  locale s = 0
  pour chaque x dans l
    s += x
  suivant
  locale m = s / n
  si quoi = "moy"
    retourner m
  finsi
  locale q = 0
  pour chaque x dans l
    q += (x - m) ^ 2
  suivant
  faire cas
  cas quoi = "var"
    retourner sisinon(n < 2, ERR("#DIV/0!"), q / (n - 1))
  cas quoi = "varp"
    retourner q / n
  cas quoi = "et"
    retourner sisinon(n < 2, ERR("#DIV/0!"), racine(q / (n - 1)))
  fincas
retourner racine(q / n)

fonction TB_TRIE(l)
  locale c = COPIE(l)
  trier(c)
retourner c

fonction TB_VPM(t, n, va, vc, ty)
  si t = 0
    retourner -(va + vc) / n
  finsi
  locale p = (1 + t) ^ n
retourner -(va * p + vc) * t / ((1 + t * ty) * (p - 1))

fonction TB_VC(t, n, vpm, va, ty)
  si t = 0
    retourner -(va + vpm * n)
  finsi
  locale p = (1 + t) ^ n
retourner -(va * p + vpm * (1 + t * ty) * (p - 1) / t)

fonction TB_PREMIERE_ERREUR(l)
  pour chaque x dans l
    si EST_ERR(x)
      retourner x
    finsi
  suivant
retourner nul

fonction TB_FONCTION(nom, args, ctx)
  && fonctions anglaises (OpenFormula) acceptées aussi
  TB_FONCTIONS()
  si TBS.of_fr[nom] <> nul et TBS.fr_of[nom] = nul
    nom = TBS.of_fr[nom]
  finsi
  locale na = #args
  faire cas
  cas nom = "SOMME"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    locale s = 0
    pour chaque x dans l
      s += x
    suivant
    retourner s
  cas nom = "MOYENNE"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    retourner TB_STAT(l, "moy")
  cas nom = "MIN" ou nom = "MAX"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    si #l = 0
      retourner 0
    finsi
    locale m = l[1]
    pour chaque x dans l
      m = sisinon(nom = "MIN", min(m, x), max(m, x))
    suivant
    retourner m
  cas nom = "NB"
    locale l = {}
    TB_COLLECTER(args, ctx, l, "tout")
    locale n = 0
    pour chaque x dans l
      si type(x) = "nombre"
        n += 1
      finsi
    suivant
    retourner n
  cas nom = "NBVAL"
    locale l = {}
    TB_COLLECTER(args, ctx, l, "tout")
    retourner #l
  cas nom = "NB.VIDE"
    locale n = 0
    pour chaque x dans TB_VALEURS(TB_EVAL(args[1], ctx))
      si x = nul ou x = ""
        n += 1
      finsi
    suivant
    retourner n
  cas nom = "NB.SI" ou nom = "SOMME.SI" ou nom = "MOYENNE.SI"
    locale p = TB_PLAGE_ARG(args, 1, ctx)
    si p = nul
      retourner ERR("#VALEUR!")
    finsi
    locale crit = TB_ARG(args, 2, ctx)
    locale ps = p
    si na >= 3
      ps = TB_PLAGE_ARG(args, 3, ctx) ou p
    finsi
    locale n = 0, s = 0
    pour r = p.r1 a p.r2
      pour c = p.c1 a p.c2
        si TB_CRITERE(TB_VALEUR(p.f, r, c), crit)
          n += 1
          locale v = TB_VALEUR(ps.f, ps.r1 + r - p.r1, ps.c1 + c - p.c1)
          si type(v) = "nombre"
            s += v
          finsi
        finsi
      suivant
    suivant
    si nom = "NB.SI"
      retourner n
    finsi
    si nom = "SOMME.SI"
      retourner s
    finsi
    retourner sisinon(n = 0, ERR("#DIV/0!"), s / n)
  cas nom = "SI"
    locale t = TB_ARG(args, 1, ctx)
    si EST_ERR(t)
      retourner t
    finsi
    locale ok = faux
    si type(t) = "logique"
      ok = t
    sinon
      locale n = TB_NUM(t)
      si EST_ERR(n)
        retourner n
      finsi
      ok = n <> 0
    finsi
    si ok
      retourner sisinon(na >= 2, TB_ARG(args, 2, ctx), vrai)
    finsi
    retourner sisinon(na >= 3, TB_ARG(args, 3, ctx), faux)
  cas nom = "ET" ou nom = "OU"
    locale l = {}
    TB_COLLECTER(args, ctx, l, "tout")
    locale r = nom = "ET"
    pour chaque x dans l
      si EST_ERR(x)
        retourner x
      finsi
      locale b = sisinon(type(x) = "logique", x, TB_NUM(x) <> 0)
      si nom = "ET"
        r = r et b
      sinon
        r = r ou b
      finsi
    suivant
    retourner r
  cas nom = "NON"
    locale x = TB_ARG(args, 1, ctx)
    retourner non sisinon(type(x) = "logique", x, TB_NUM(x) <> 0)
  cas nom = "VRAI"
    retourner vrai
  cas nom = "FAUX"
    retourner faux
  cas nom = "SIERREUR"
    locale x = TB_ARG(args, 1, ctx)
    si EST_ERR(x)
      retourner TB_ARG(args, 2, ctx)
    finsi
    retourner x
  cas nom = "PI"
    retourner pi()
  cas nom = "ALEA"
    retourner aleatoire()
  cas nom = "AUJOURDHUI"
    retourner SERIE_DE_JOURS(AUJOURDHUI())
  cas nom = "MAINTENANT"
    retourner SERIE_DE_JOURS(AUJOURDHUI()) + MINUTES_MAINTENANT() / 1440
  cas nom = "NA"
    retourner ERR("#N/A")
  cas nom = "CONCATENER"
    locale l = {}
    pour i = 1 a na
      locale x = TB_ARG(args, i, ctx)
      si EST_ERR(x)
        retourner x
      finsi
      inserer(l, TB_TXT(x))
    suivant
    retourner joindre(l, "")
  cas nom = "PRODUIT"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    locale p = 1
    pour chaque x dans l
      p = p * x
    suivant
    retourner p
  cas nom = "SOMME.CARRES"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    locale s = 0
    pour chaque x dans l
      s += x * x
    suivant
    retourner s
  cas nom = "SOMMEPROD"
    locale ps = {}
    pour i = 1 a na
      inserer(ps, TB_VALEURS(TB_EVAL(args[i], ctx)))
    suivant
    locale s = 0
    pour k = 1 a #ps[1]
      locale p = 1
      pour chaque l dans ps
        locale x = l[k]
        p = p * sisinon(type(x) = "nombre", x, 0)
      suivant
      s += p
    suivant
    retourner s
  cas nom = "ECARTYPE" ou nom = "ECARTYPEP" ou nom = "VAR" ou nom = "VAR.P"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    retourner TB_STAT(l, sisinon(nom = "ECARTYPE", "et", sisinon(nom = "ECARTYPEP", "etp", sisinon(nom = "VAR", "var", "varp"))))
  cas nom = "MEDIANE"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    si #l = 0
      retourner ERR("#NOMBRE!")
    finsi
    l = TB_TRIE(l)
    locale m = entier((#l + 1) / 2)
    retourner sisinon(#l % 2 = 1, l[m], (l[m] + l[m + 1]) / 2)
  cas nom = "MODE"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    locale meilleur = nul, nmax = 1
    pour i = 1 a #l
      locale n = 0
      pour j = 1 a #l
        si l[j] = l[i]
          n += 1
        finsi
      suivant
      si n > nmax
        nmax = n
        meilleur = l[i]
      finsi
    suivant
    retourner sisinon(meilleur = nul, ERR("#N/A"), meilleur)
  cas nom = "GRANDE.VALEUR" ou nom = "PETITE.VALEUR"
    locale l = TB_NOMBRES({args[1]}, ctx)
    locale k = TB_ARGN(args, 2, ctx, 1)
    si EST_ERR(l) ou EST_ERR(k)
      retourner ERR("#VALEUR!")
    finsi
    l = TB_TRIE(l)
    si k < 1 ou k > #l
      retourner ERR("#NOMBRE!")
    finsi
    retourner sisinon(nom = "PETITE.VALEUR", l[entier(k)], l[#l - entier(k) + 1])
  cas nom = "RANG"
    locale x = TB_ARGN(args, 1, ctx, 0)
    locale l = TB_NOMBRES({args[2]}, ctx)
    locale ordre = TB_ARGN(args, 3, ctx, 0)
    locale r = 1
    pour chaque y dans l
      si (ordre = 0 et y > x) ou (ordre <> 0 et y < x)
        r += 1
      finsi
    suivant
    retourner r
  cas nom = "PGCD" ou nom = "PPCM"
    locale l = TB_NOMBRES(args, ctx)
    si EST_ERR(l)
      retourner l
    finsi
    locale g = entier(abs(l[1] ou 0))
    pour i = 2 a #l
      locale a = g, b = entier(abs(l[i]))
      locale x = a, y = b
      tantque y <> 0
        locale t = x % y
        x = y
        y = t
      fintantque
      g = sisinon(nom = "PGCD", x, sisinon(x = 0, 0, a * b / x))
    suivant
    retourner g
  cas nom = "CHOISIR"
    locale i = TB_ARGN(args, 1, ctx, 0)
    si EST_ERR(i) ou i < 1 ou i >= na
      retourner ERR("#VALEUR!")
    finsi
    retourner TB_ARG(args, entier(i) + 1, ctx)
  cas nom = "LIGNE" ou nom = "COLONNE"
    si na = 0
      retourner sisinon(nom = "LIGNE", ctx.r, ctx.c)
    finsi
    locale p = TB_PLAGE_ARG(args, 1, ctx)
    si p = nul
      retourner ERR("#VALEUR!")
    finsi
    retourner sisinon(nom = "LIGNE", p.r1, p.c1)
  cas nom = "LIGNES" ou nom = "COLONNES"
    locale p = TB_PLAGE_ARG(args, 1, ctx)
    si p = nul
      retourner 1
    finsi
    retourner sisinon(nom = "LIGNES", p.r2 - p.r1 + 1, p.c2 - p.c1 + 1)
  cas nom = "RECHERCHEV" ou nom = "RECHERCHEH"
    locale x = TB_ARG(args, 1, ctx)
    locale p = TB_PLAGE_ARG(args, 2, ctx)
    locale k = TB_ARGN(args, 3, ctx, 1)
    locale approche = vrai
    si na >= 4
      locale a4 = TB_ARG(args, 4, ctx)
      approche = sisinon(type(a4) = "logique", a4, TB_NUM(a4) <> 0)
    finsi
    si p = nul ou EST_ERR(k)
      retourner ERR("#VALEUR!")
    finsi
    locale v = nom = "RECHERCHEV"
    locale n = sisinon(v, p.r2 - p.r1 + 1, p.c2 - p.c1 + 1)
    locale trouve = 0
    pour i = 1 a n
      locale y = sisinon(v, TB_VALEUR(p.f, p.r1 + i - 1, p.c1), TB_VALEUR(p.f, p.r1, p.c1 + i - 1))
      si approche
        si y <> nul et TB_COMPARER(y, x) <= 0
          trouve = i
        sinonsi y <> nul
          sortir
        finsi
      sinonsi TB_COMPARER(y, x) = 0 ou (type(x) = "chaine" et (contient(x, "*") ou contient(x, "?")) et JOKER(minuscule(TB_TXT(y)), minuscule(x)))
        trouve = i
        sortir
      finsi
    suivant
    si trouve = 0
      retourner ERR("#N/A")
    finsi
    retourner sisinon(v, TB_VALEUR(p.f, p.r1 + trouve - 1, p.c1 + k - 1), TB_VALEUR(p.f, p.r1 + k - 1, p.c1 + trouve - 1))
  cas nom = "RECHERCHE"
    locale x = TB_ARG(args, 1, ctx)
    locale l = TB_VALEURS(TB_EVAL(args[2], ctx))
    locale res = l
    si na >= 3
      res = TB_VALEURS(TB_EVAL(args[3], ctx))
    finsi
    locale trouve = 0
    pour i = 1 a #l
      si l[i] <> nul et TB_COMPARER(l[i], x) <= 0
        trouve = i
      finsi
    suivant
    retourner sisinon(trouve = 0, ERR("#N/A"), res[trouve])
  cas nom = "INDEX"
    locale p = TB_PLAGE_ARG(args, 1, ctx)
    locale r = TB_ARGN(args, 2, ctx, 1)
    locale c = TB_ARGN(args, 3, ctx, 1)
    si p = nul ou EST_ERR(r) ou EST_ERR(c)
      retourner ERR("#VALEUR!")
    finsi
    si p.r1 = p.r2 et na = 2
      c = r
      r = 1
    finsi
    si r < 1 ou c < 1 ou p.r1 + r - 1 > p.r2 ou p.c1 + c - 1 > p.c2
      retourner ERR("#RÉF!")
    finsi
    retourner TB_VALEUR(p.f, p.r1 + entier(r) - 1, p.c1 + entier(c) - 1)
  cas nom = "EQUIV"
    locale x = TB_ARG(args, 1, ctx)
    locale l = TB_VALEURS(TB_EVAL(args[2], ctx))
    locale ty = TB_ARGN(args, 3, ctx, 1)
    locale trouve = 0
    pour i = 1 a #l
      locale c = TB_COMPARER(l[i], x)
      si ty = 0
        si c = 0
          trouve = i
          sortir
        finsi
      sinonsi ty > 0 et l[i] <> nul et c <= 0
        trouve = i
      sinonsi ty < 0 et l[i] <> nul et c >= 0
        trouve = i
      finsi
    suivant
    retourner sisinon(trouve = 0, ERR("#N/A"), trouve)
  cas nom = "VAN"
    locale t = TB_ARGN(args, 1, ctx, 0)
    locale reste = {}
    pour i = 2 a na
      inserer(reste, args[i])
    suivant
    locale l = TB_NOMBRES(reste, ctx)
    si EST_ERR(l) ou EST_ERR(t)
      retourner ERR("#VALEUR!")
    finsi
    locale s = 0
    pour i = 1 a #l
      s += l[i] / (1 + t) ^ i
    suivant
    retourner s
  cas nom = "TRI"
    locale l = TB_NOMBRES({args[1]}, ctx)
    locale t = TB_ARGN(args, 2, ctx, 0.1)
    pour k = 1 a 100
      locale f = 0, d = 0
      pour i = 1 a #l
        f += l[i] / (1 + t) ^ (i - 1)
        d += -(i - 1) * l[i] / (1 + t) ^ i
      suivant
      si d = 0
        retourner ERR("#NOMBRE!")
      finsi
      locale t2 = t - f / d
      si abs(t2 - t) < 1e-10
        retourner t2
      finsi
      t = t2
    suivant
    retourner ERR("#NOMBRE!")
  fincas
  && fonctions à arguments numériques (évalués d'abord)
  locale v = {}
  pour i = 1 a na
    inserer(v, TB_ARG(args, i, ctx))
  suivant
  locale e = TB_PREMIERE_ERREUR(v)
  si e <> nul et nom <> "ESTERREUR" et nom <> "ESTNA" et nom <> "ESTNUM" et nom <> "ESTTEXTE" et nom <> "ESTVIDE" et nom <> "ESTLOGIQUE"
    retourner e
  finsi
  retourner TB_FONCTION_VALEURS(nom, v, args, ctx)
retourner nul

fonction TB_N(v, i, defaut)
  si v[i] = nul
    retourner defaut
  finsi
retourner TB_NUM(v[i])

fonction TB_FONCTION_VALEURS(nom, v, args, ctx)
  locale x = TB_N(v, 1, 0)
  locale y = TB_N(v, 2, 0)
  && contrôle des arguments numériques
  si (EST_ERR(x) ou EST_ERR(y)) et non contient({"ESTNUM", "ESTTEXTE", "ESTVIDE", "ESTERREUR", "ESTLOGIQUE", "ESTNA", "GAUCHE", "DROITE", "STXT", "NBCAR", "MAJUSCULE", "MINUSCULE", "NOMPROPRE", "SUPPRESPACE", "TROUVE", "CHERCHE", "SUBSTITUE", "REMPLACER", "REPT", "TEXTE", "CNUM", "CODE", "EXACT"}, nom)
    retourner sisinon(EST_ERR(x), x, y)
  finsi
  faire cas
  cas nom = "ARRONDI"
    retourner arrondi(x, entier(y))
  cas nom = "ARRONDI.SUP"
    locale m = 10 ^ entier(y)
    retourner sisinon(x >= 0, plafond(x * m - 1e-9) / m, -plafond(-x * m - 1e-9) / m)
  cas nom = "ARRONDI.INF" ou nom = "TRONQUE"
    locale m = 10 ^ entier(y)
    retourner entier(x * m + sisinon(x >= 0, 1e-9, -1e-9)) / m
  cas nom = "ARRONDI.AU.MULTIPLE"
    retourner sisinon(y = 0, 0, arrondi(x / y) * y)
  cas nom = "ENT"
    retourner plancher(x)
  cas nom = "ABS"
    retourner abs(x)
  cas nom = "SIGNE"
    retourner sisinon(x > 0, 1, sisinon(x < 0, -1, 0))
  cas nom = "RACINE"
    retourner sisinon(x < 0, ERR("#NOMBRE!"), racine(x))
  cas nom = "PUISSANCE"
    retourner TB_OPERATION("^", x, y)
  cas nom = "MOD"
    retourner sisinon(y = 0, ERR("#DIV/0!"), x - y * plancher(x / y))
  cas nom = "QUOTIENT"
    retourner sisinon(y = 0, ERR("#DIV/0!"), entier(x / y))
  cas nom = "FACT"
    locale p = 1
    pour i = 2 a entier(x)
      p = p * i
    suivant
    retourner p
  cas nom = "PAIR"
    locale a = plafond(abs(x))
    a = sisinon(a % 2 = 1, a + 1, a)
    retourner sisinon(x < 0, -a, a)
  cas nom = "IMPAIR"
    locale a = plafond(abs(x))
    a = sisinon(a % 2 = 0, a + 1, a)
    retourner sisinon(x < 0, -a, a)
  cas nom = "PLAFOND"
    locale m = TB_N(v, 2, 1)
    retourner sisinon(m = 0, 0, plafond(x / m) * m)
  cas nom = "PLANCHER"
    locale m = TB_N(v, 2, 1)
    retourner sisinon(m = 0, 0, plancher(x / m) * m)
  cas nom = "ALEA.ENTRE.BORNES"
    retourner plancher(x + aleatoire() * (y - x + 1))
  cas nom = "LN"
    retourner sisinon(x <= 0, ERR("#NOMBRE!"), log(x))
  cas nom = "LOG"
    retourner sisinon(x <= 0, ERR("#NOMBRE!"), log(x) / log(TB_N(v, 2, 10)))
  cas nom = "LOG10"
    retourner sisinon(x <= 0, ERR("#NOMBRE!"), log(x) / log(10))
  cas nom = "EXP"
    retourner exp(x)
  cas nom = "SIN"
    retourner sin(x)
  cas nom = "COS"
    retourner cos(x)
  cas nom = "TAN"
    retourner tan(x)
  cas nom = "ASIN"
    retourner asin(x)
  cas nom = "ACOS"
    retourner acos(x)
  cas nom = "ATAN"
    retourner atan(x)
  cas nom = "ATAN2"
    retourner atan(y, x)
  cas nom = "DEGRES"
    retourner x * 180 / pi()
  cas nom = "RADIANS"
    retourner x * pi() / 180
  cas nom = "DATE"
    locale a = entier(x)
    si a < 100
      a = a + 1900
    finsi
    locale m = entier(y)
    locale j = entier(TB_N(v, 3, 1))
    a = a + plancher((m - 1) / 12)
    m = (m - 1) % 12 + 1
    retourner SERIE_DE_JOURS(JOURS(a, m, 1) + j - 1)
  cas nom = "ANNEE" ou nom = "MOIS" ou nom = "JOUR"
    locale c = CIVIL(JOURS_DE_SERIE(x))
    retourner sisinon(nom = "ANNEE", c.a, sisinon(nom = "MOIS", c.m, c.j))
  cas nom = "JOURSEM"
    locale ty = TB_N(v, 2, 1)
    locale js = JOUR_SEMAINE(JOURS_DE_SERIE(x))
    && js : 0 = lundi
    si ty = 2
      retourner js + 1
    finsi
    si ty = 3
      retourner js
    finsi
    retourner (js + 1) % 7 + 1
  cas nom = "HEURE" ou nom = "MINUTE" ou nom = "SECONDE"
    locale s = arrondi((x - plancher(x)) * 86400)
    retourner sisinon(nom = "HEURE", entier(s / 3600), sisinon(nom = "MINUTE", entier(s / 60) % 60, s % 60))
  cas nom = "TEMPS"
    retourner (x * 3600 + y * 60 + TB_N(v, 3, 0)) / 86400
  cas nom = "JOURS"
    retourner plancher(x) - plancher(y)
  cas nom = "FIN.MOIS" ou nom = "MOIS.DECALER"
    locale c = CIVIL(JOURS_DE_SERIE(x))
    locale m = c.m + entier(y)
    locale a = c.a + plancher((m - 1) / 12)
    m = (m - 1) % 12 + 1
    si nom = "FIN.MOIS"
      retourner SERIE_DE_JOURS(JOURS(a, m, JOURS_DANS_MOIS(a, m)))
    finsi
    retourner SERIE_DE_JOURS(JOURS(a, m, min(c.j, JOURS_DANS_MOIS(a, m))))
  cas nom = "NB.JOURS.OUVRES"
    locale n = 0
    pour j = JOURS_DE_SERIE(min(x, y)) a JOURS_DE_SERIE(max(x, y))
      si JOUR_SEMAINE(j) < 5
        n += 1
      finsi
    suivant
    retourner n
  cas nom = "GAUCHE"
    retourner gauche(TB_TXT(v[1]), entier(TB_N(v, 2, 1)))
  cas nom = "DROITE"
    retourner droite(TB_TXT(v[1]), entier(TB_N(v, 2, 1)))
  cas nom = "STXT"
    retourner souschaine(TB_TXT(v[1]), entier(TB_N(v, 2, 1)), entier(TB_N(v, 3, 1)))
  cas nom = "NBCAR"
    retourner #TB_TXT(v[1])
  cas nom = "MAJUSCULE"
    retourner majuscule(TB_TXT(v[1]))
  cas nom = "MINUSCULE"
    retourner minuscule(TB_TXT(v[1]))
  cas nom = "NOMPROPRE"
    locale cs = caracteres(minuscule(TB_TXT(v[1])))
    locale debut = vrai
    pour i = 1 a #cs
      si debut
        cs[i] = majuscule(cs[i])
      finsi
      debut = non EST_LETTRE(cs[i])
    suivant
    retourner joindre(cs, "")
  cas nom = "SUPPRESPACE"
    locale t = rogner(TB_TXT(v[1]))
    tantque contient(t, "  ")
      t = remplacertexte(t, "  ", " ")
    fintantque
    retourner t
  cas nom = "TROUVE" ou nom = "CHERCHE"
    locale a = TB_TXT(v[1]), t = TB_TXT(v[2])
    locale d = entier(TB_N(v, 3, 1))
    si nom = "CHERCHE"
      a = minuscule(a)
      t = minuscule(t)
    finsi
    locale p = position(a, souschaine(t, d))
    retourner sisinon(p = 0, ERR("#VALEUR!"), p + d - 1)
  cas nom = "SUBSTITUE"
    retourner remplacertexte(TB_TXT(v[1]), TB_TXT(v[2]), TB_TXT(v[3]))
  cas nom = "REMPLACER"
    locale t = TB_TXT(v[1])
    locale d = entier(TB_N(v, 2, 1))
    retourner gauche(t, d - 1) + TB_TXT(v[4]) + souschaine(t, d + entier(TB_N(v, 3, 0)))
  cas nom = "REPT"
    retourner REPETER(TB_TXT(v[1]), entier(TB_N(v, 2, 0)))
  cas nom = "TEXTE"
    retourner TB_FORMAT_TEXTE(TB_NUM(v[1]), TB_TXT(v[2]))
  cas nom = "CNUM"
    retourner TB_NUM(v[1])
  cas nom = "CAR"
    retourner car(entier(x))
  cas nom = "CODE"
    retourner code(TB_TXT(v[1])) ou 0
  cas nom = "EXACT"
    retourner TB_TXT(v[1]) = TB_TXT(v[2])
  cas nom = "DEVISE"
    retourner FMT_NOMBRE(x, entier(TB_N(v, 2, 2)), vrai) + " €"
  cas nom = "CTXT"
    retourner FMT_NOMBRE(x, entier(TB_N(v, 2, 2)), vrai)
  cas nom = "ESTNUM"
    retourner type(v[1]) = "nombre"
  cas nom = "ESTTEXTE"
    retourner type(v[1]) = "chaine"
  cas nom = "ESTVIDE"
    retourner v[1] = nul
  cas nom = "ESTERREUR"
    retourner EST_ERR(v[1])
  cas nom = "ESTNA"
    retourner EST_ERR(v[1]) et v[1].err = "#N/A"
  cas nom = "ESTLOGIQUE"
    retourner type(v[1]) = "logique"
  cas nom = "VPM"
    retourner TB_VPM(x, y, TB_N(v, 3, 0), TB_N(v, 4, 0), TB_N(v, 5, 0))
  cas nom = "VC"
    retourner TB_VC(x, y, TB_N(v, 3, 0), TB_N(v, 4, 0), TB_N(v, 5, 0))
  cas nom = "VA"
    locale t = x, n = y, vpm = TB_N(v, 3, 0), vc = TB_N(v, 4, 0), ty = TB_N(v, 5, 0)
    si t = 0
      retourner -(vc + vpm * n)
    finsi
    locale p = (1 + t) ^ n
    retourner -(vc + vpm * (1 + t * ty) * (p - 1) / t) / p
  cas nom = "NPM"
    locale t = x, vpm = y, va = TB_N(v, 3, 0), vc = TB_N(v, 4, 0), ty = TB_N(v, 5, 0)
    si t = 0
      retourner sisinon(vpm = 0, ERR("#NOMBRE!"), -(va + vc) / vpm)
    finsi
    locale a = vpm * (1 + t * ty) - vc * t
    locale b = va * t + vpm * (1 + t * ty)
    si a / b <= 0
      retourner ERR("#NOMBRE!")
    finsi
    retourner log(a / b) / log(1 + t)
  cas nom = "TAUX"
    locale n = x, vpm = y, va = TB_N(v, 3, 0), vc = TB_N(v, 4, 0), ty = TB_N(v, 5, 0)
    locale t = TB_N(v, 6, 0.1)
    pour k = 1 a 100
      locale f = TB_VC(t, n, vpm, va, ty) - vc
      locale h = 1e-7
      locale d = (TB_VC(t + h, n, vpm, va, ty) - vc - f) / h
      si d = 0
        sortir
      finsi
      locale t2 = t + f / d
      t2 = t - f / d
      si abs(t2 - t) < 1e-10
        retourner t2
      finsi
      t = t2
    suivant
    retourner ERR("#NOMBRE!")
  cas nom = "INTPER" ou nom = "PRINCPER"
    locale t = x, per = y, n = TB_N(v, 3, 1), va = TB_N(v, 4, 0)
    locale vpm = TB_VPM(t, n, va, 0, 0)
    locale capital = -TB_VC(t, per - 1, vpm, va, 0)
    locale interet = -capital * t
    retourner sisinon(nom = "INTPER", interet, vpm - interet)
  cas nom = "AMORLIN"
    locale d = TB_N(v, 3, 1)
    retourner sisinon(d = 0, ERR("#DIV/0!"), (x - y) / d)
  cas nom = "SYD"
    locale d = TB_N(v, 3, 1), p = TB_N(v, 4, 1)
    retourner (x - y) * (d - p + 1) * 2 / (d * (d + 1))
  cas nom = "DDB"
    locale d = TB_N(v, 3, 1), p = TB_N(v, 4, 1), fac = TB_N(v, 5, 2)
    locale valeur_ = x, a = 0
    pour i = 1 a entier(p)
      a = min(valeur_ * fac / d, max(0, valeur_ - y))
      valeur_ = valeur_ - a
    suivant
    retourner a
  fincas
retourner ERR("#NOM?")

fonction TB_FORMAT_TEXTE(n, f)
  && TEXTE(nombre; "0,00") ; "# ##0" ; "0 %" ; "JJ/MM/AAAA"
  si EST_ERR(n)
    retourner n
  finsi
  locale fm = majuscule(f)
  si contient(fm, "JJ") ou contient(fm, "AAAA") ou contient(fm, "MM")
    locale c = CIVIL(JOURS_DE_SERIE(n))
    locale r = remplacertexte(fm, "AAAA", "" + c.a)
    r = remplacertexte(r, "AA", droite("" + c.a, 2))
    r = remplacertexte(r, "MM", Z2(c.m))
    r = remplacertexte(r, "JJ", Z2(c.j))
    retourner r
  finsi
  locale dec = 0
  locale p = position(",", f)
  si p > 0
    dec = #f - p - sisinon(contient(f, "%"), 1, 0)
    dec = #remplacertexte(remplacertexte(souschaine(f, p + 1), "%", ""), " ", "")
  finsi
  si contient(f, "%")
    retourner FMT_NOMBRE(n * 100, dec, contient(f, "#")) + " %"
  finsi
retourner FMT_NOMBRE(n, dec, contient(f, "#"))

&& ------------------------------------------------------------------ réécriture des formules

fonction TB_REECRIRE(formule, decal_r, decal_c, regle)
  && déplace les références relatives d'une formule (copie, recopie) ;
  && regle (facultative) : {genre = "lignes"|"colonnes", a = position, n = nombre (négatif : suppression)}
  locale toks = nul
  essayer
    toks = TB_LEXER(souschaine(formule, 2))
  capturer e
    retourner formule
  finessayer
  locale l = {}
  pour chaque t dans toks
    si t.t = "ref"
      locale r = t.r, c = t.c
      si regle = nul
        si non t.ar
          r = r + decal_r
        finsi
        si non t.ac
          c = c + decal_c
        finsi
      sinonsi regle.genre = "lignes" et r >= regle.a
        r = r + regle.n
        si regle.n < 0 et r < regle.a
          retourner "=#RÉF!"
        finsi
      sinonsi regle.genre = "colonnes" et c >= regle.a
        c = c + regle.n
        si regle.n < 0 et c < regle.a
          retourner "=#RÉF!"
        finsi
      finsi
      si r < 1 ou c < 1
        retourner "=#RÉF!"
      finsi
      inserer(l, sisinon(t.ac, "$", "") + COL_NOM(c) + sisinon(t.ar, "$", "") + r)
    sinon
      inserer(l, TB_JETON_TEXTE(t))
    finsi
  suivant
retourner "=" + joindre(l, "")

fonction TB_JETON_TEXTE(t)
  faire cas
  cas t.t = "num"
    retourner remplacertexte(chaine(t.v), ".", ",")
  cas t.t = "str"
    retourner "\"" + remplacertexte(t.v, "\"", "\"\"") + "\""
  cas t.t = "ident"
    retourner t.v
  cas t.t = "feuille"
    retourner sisinon(contient(t.v, " "), "'" + t.v + "'", t.v) + "!"
  cas t.t = "op"
    retourner t.v
  cas t.t = "lp"
    retourner "("
  cas t.t = "rp"
    retourner ")"
  cas t.t = "sep"
    retourner ";"
  cas t.t = "colon"
    retourner ":"
  fincas
retourner ""

&& ------------------------------------------------------------------ OpenFormula

fonction TB_VERS_OPENFORMULA(formule)
  && =SOMME(A1:B2;Feuille2!C3) → of:=SUM([.A1:.B2];[$Feuille2.C3])
  TB_FONCTIONS()
  locale toks = nul
  essayer
    toks = TB_LEXER(souschaine(formule, 2))
  capturer e
    retourner nul
  finessayer
  locale l = {}
  locale i = 1
  locale feuille = nul
  tantque i <= #toks
    locale t = toks[i]
    faire cas
    cas t.t = "feuille"
      feuille = t.v
    cas t.t = "ref"
      locale pref = sisinon(feuille = nul, ".", "$'" + remplacertexte(feuille, "'", "''") + "'.")
      locale s = "[" + pref + sisinon(t.ac, "$", "") + COL_NOM(t.c) + sisinon(t.ar, "$", "") + t.r
      si toks[i + 1] <> nul et toks[i + 1].t = "colon" et toks[i + 2] <> nul et toks[i + 2].t = "ref"
        locale u = toks[i + 2]
        s = s + ":" + pref + sisinon(u.ac, "$", "") + COL_NOM(u.c) + sisinon(u.ar, "$", "") + u.r
        i += 2
      finsi
      inserer(l, s + "]")
      feuille = nul
    cas t.t = "ident"
      locale suivant_ = toks[i + 1]
      si suivant_ <> nul et suivant_.t = "lp"
        inserer(l, TBS.fr_of[t.v] ou t.v)
      sinon
        inserer(l, sisinon(t.v = "VRAI", "TRUE()", sisinon(t.v = "FAUX", "FALSE()", t.v)))
      finsi
    cas t.t = "num"
      inserer(l, chaine(t.v))
    autrement
      inserer(l, TB_JETON_TEXTE(t))
    fincas
    i += 1
  fintantque
retourner "of:=" + joindre(l, "")

fonction TB_DEPUIS_OPENFORMULA(f)
  && of:=SUM([.A1:.B2]) → =SOMME(A1:B2) ; les virgules d'arguments (anciens fichiers) deviennent « ; »
  TB_FONCTIONS()
  locale s = f
  si commencepar(s, "of:")
    s = souschaine(s, 4)
  sinonsi commencepar(s, "oooc:")
    s = souschaine(s, 6)
  finsi
  si commencepar(s, "=")
    s = souschaine(s, 2)
  finsi
  locale r = {}
  locale cs = caracteres(s)
  locale i = 1
  locale n = #cs
  tantque i <= n
    locale c = cs[i]
    faire cas
    cas c = "\""
      locale j = i + 1
      tantque j <= n et non (cs[j] = "\"" et (j = n ou cs[j + 1] <> "\""))
        si cs[j] = "\""
          j += 1
        finsi
        j += 1
      fintantque
      pour k = i a min(j, n)
        inserer(r, cs[k])
      suivant
      i = j + 1
    cas c = "["
      locale j = i
      tantque j <= n et cs[j] <> "]"
        j += 1
      fintantque
      locale ref_ = joindre(TB_SOUSLISTE(cs, i + 1, j - 1), "")
      inserer(r, TB_REF_OF(ref_))
      i = j + 1
    cas EST_LETTRE(c) ou c = "_"
      locale j = i
      tantque j <= n et (EST_LETTRE(cs[j]) ou cs[j] = "." ou cs[j] = "_")
        j += 1
      fintantque
      locale mot = majuscule(joindre(TB_SOUSLISTE(cs, i, j - 1), ""))
      && préfixes d'espaces de noms (com.microsoft., org.openoffice., _xlfn.)
      pour chaque pfx dans {"COM.MICROSOFT.", "ORG.OPENOFFICE.", "_XLFN.", "ORG.LIBREOFFICE."}
        si commencepar(mot, pfx)
          mot = souschaine(mot, #pfx + 1)
        finsi
      suivant
      si j <= n et cs[j] = "("
        inserer(r, TBS.of_fr[mot] ou mot)
      sinonsi mot = "TRUE"
        inserer(r, "VRAI")
      sinonsi mot = "FALSE"
        inserer(r, "FAUX")
      sinon
        inserer(r, mot)
      finsi
      i = j
    cas contient("0123456789", c)
      locale j = i
      tantque j <= n et (contient("0123456789.", cs[j]) ou ((cs[j] = "E" ou cs[j] = "e") et j < n))
        si (cs[j] = "E" ou cs[j] = "e") et (cs[j + 1] = "-" ou cs[j + 1] = "+")
          j += 1
        finsi
        j += 1
      fintantque
      inserer(r, remplacertexte(joindre(TB_SOUSLISTE(cs, i, j - 1), ""), ".", ","))
      i = j
    cas c = ","
      inserer(r, ";")
      i += 1
    cas c = "~"
      inserer(r, ";")
      i += 1
    autrement
      inserer(r, c)
      i += 1
    fincas
  fintantque
retourner "=" + joindre(r, "")

fonction TB_SOUSLISTE(cs, a, b)
  locale l = {}
  pour k = a a b
    inserer(l, cs[k])
  suivant
retourner l

fonction TB_REF_OF(s)
  && « .A1 », « .A1:.B2 », « $Feuille2.A1 », « 'Ma feuille'.A1 » → syntaxe Popcorn
  locale parties = decouper(s, ":")
  locale r = {}
  locale feuille = nul
  pour i = 1 a #parties
    locale p = parties[i]
    locale point = 0
    && le dernier point hors apostrophes sépare la feuille de la cellule
    locale dans = faux
    pour k = 1 a #p
      locale ch = souschaine(p, k, 1)
      si ch = "'"
        dans = non dans
      sinonsi ch = "." et non dans
        point = k
      finsi
    suivant
    locale f = gauche(p, point - 1)
    locale cel = souschaine(p, point + 1)
    f = remplacertexte(f, "$", "")
    si commencepar(f, "'")
      f = remplacertexte(souschaine(f, 2, #f - 2), "''", "'")
    finsi
    si i = 1 et f <> ""
      feuille = f
    finsi
    inserer(r, cel)
  suivant
  locale t = joindre(r, ":")
  si feuille <> nul
    t = sisinon(contient(feuille, " "), "'" + feuille + "'", feuille) + "!" + t
  finsi
retourner t
