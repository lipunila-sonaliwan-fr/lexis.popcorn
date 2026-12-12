&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Base de données (fichier plat, comme celle de Works) : vue Liste, vue Formulaire,
&& structure des champs, tri, recherche, filtres enregistrés, marquage, états avec regroupements et
&& totaux, étiquettes et publipostage (traitement de texte). Format : classeur OpenDocument (.ods)
&& avec une feuille « Données » et une feuille « Champs » ; import et export CSV.

fonction BD_TYPES()
retourner {"Texte", "Nombre", "Monétaire", "Date", "Heure", "Oui/Non", "Choix", "Numéro auto", "Note"}

fonction BD_NOUVELLE_BASE(titre, champs)
  locale b = {genre = "base", titre = titre, chemin = nul, modifie = faux, champs = {}, lignes = {}, prochain = 1, filtres = {}, etats = {}, filtre = nul, recherche = "", vue = "liste", courant = 1}
  pour chaque c dans champs
    inserer(b.champs, {nom = c[1], type = c[2] ou "Texte", largeur = c[3] ou 140, choix = c[4]})
  suivant
retourner b

fonction BD_BASE_COURANTE()
retourner BDS.base

fonction BD_INDEX_CHAMP(b, nom)
  pour i = 1 a #b.champs
    si minuscule(b.champs[i].nom) = minuscule(nom)
      retourner i
    finsi
  suivant
retourner 0

fonction BD_VALEUR_TEXTE(b, i, v)
  && valeur → texte affiché
  si v = nul
    retourner ""
  finsi
  locale t = b.champs[i].type
  faire cas
  cas t = "Date" et type(v) = "nombre"
    retourner DATE_FR(v)
  cas t = "Heure" et type(v) = "nombre"
    retourner HHMM(v)
  cas t = "Monétaire" et type(v) = "nombre"
    retourner FMT_NOMBRE(v, 2, vrai) + " €"
  cas t = "Nombre" et type(v) = "nombre"
    retourner FMT_NOMBRE(v)
  cas t = "Oui/Non"
    retourner sisinon(v = vrai, "Oui", "Non")
  fincas
retourner chaine(v)

fonction BD_VALEUR_DEPUIS(b, i, s)
  && texte saisi → valeur typée
  si s = nul
    retourner nul
  finsi
  s = chaine(s)
  locale t = b.champs[i].type
  si rogner(s) = ""
    retourner sisinon(t = "Oui/Non", faux, nul)
  finsi
  faire cas
  cas t = "Nombre" ou t = "Monétaire" ou t = "Numéro auto"
    locale n = NOMBRE_FR(remplacertexte(s, "€", ""))
    retourner sisinon(n = nul, s, n)
  cas t = "Date"
    locale d = LIRE_DATE(s)
    retourner sisinon(d = nul, s, d)
  cas t = "Heure"
    locale h = LIRE_HEURE(s)
    retourner sisinon(h = nul, s, h)
  cas t = "Oui/Non"
    locale m = minuscule(rogner(s))
    retourner m = "oui" ou m = "vrai" ou m = "1" ou m = "x" ou m = "true"
  fincas
retourner s

fonction BD_ENREG_TABLE(b, i)
  && enregistrement i (indice dans b.lignes) → {Champ = texte} pour la fusion et les étiquettes
  locale r = {}
  locale l = b.lignes[i]
  si l = nul
    retourner r
  finsi
  pour k = 1 a #b.champs
    r[b.champs[k].nom] = BD_VALEUR_TEXTE(b, k, l.v[k])
  suivant
retourner r

&& ------------------------------------------------------------------ filtres et recherche

fonction BD_CRITERE_OK(b, l, cr)
  locale k = BD_INDEX_CHAMP(b, cr.champ)
  si k = 0
    retourner vrai
  finsi
  locale v = l.v[k]
  locale op = cr.op
  locale x = BD_VALEUR_DEPUIS(b, k, cr.valeur)
  locale tv = minuscule(BD_VALEUR_TEXTE(b, k, v))
  locale tx = minuscule(chaine(cr.valeur ou ""))
  faire cas
  cas op = "contient"
    retourner contient(tv, tx)
  cas op = "ne contient pas"
    retourner non contient(tv, tx)
  cas op = "commence par"
    retourner commencepar(tv, tx)
  cas op = "finit par"
    retourner finitpar(tv, tx)
  cas op = "est vide"
    retourner v = nul ou tv = ""
  cas op = "n'est pas vide"
    retourner non (v = nul ou tv = "")
  cas op = "est égal à"
    retourner sisinon(type(v) = "nombre" et type(x) = "nombre", v = x, tv = tx)
  cas op = "est différent de"
    retourner non sisinon(type(v) = "nombre" et type(x) = "nombre", v = x, tv = tx)
  fincas
  && comparaisons d'ordre
  si v = nul
    retourner faux
  finsi
  locale c = TB_COMPARER(v, x)
  faire cas
  cas op = "est inférieur à"
    retourner c < 0
  cas op = "est supérieur à"
    retourner c > 0
  cas op = "est inférieur ou égal à"
    retourner c <= 0
  cas op = "est supérieur ou égal à"
    retourner c >= 0
  fincas
retourner vrai

fonction BD_OPERATEURS()
retourner {"contient", "ne contient pas", "est égal à", "est différent de", "commence par", "finit par", "est inférieur à", "est supérieur à", "est inférieur ou égal à", "est supérieur ou égal à", "est vide", "n'est pas vide"}

fonction BD_VISIBLE(b, l)
  si b.marques_seules et non l.marque
    retourner faux
  finsi
  si b.filtre <> nul
    locale res = nul
    pour chaque cr dans b.filtre.criteres
      locale ok = BD_CRITERE_OK(b, l, cr)
      si res = nul
        res = ok
      sinonsi cr.lien = "OU"
        res = res ou ok
      sinon
        res = res et ok
      finsi
    suivant
    si res = faux
      retourner faux
    finsi
  finsi
  locale q = minuscule(b.recherche ou "")
  si q <> ""
    pour k = 1 a #b.champs
      si contient(minuscule(BD_VALEUR_TEXTE(b, k, l.v[k])), q)
        retourner vrai
      finsi
    suivant
    retourner faux
  finsi
retourner vrai

fonction BD_INDICES_VISIBLES(b)
  locale r = {}
  pour i = 1 a #b.lignes
    si BD_VISIBLE(b, b.lignes[i])
      inserer(r, i)
    finsi
  suivant
retourner r

&& ------------------------------------------------------------------ construction

procedure BD_CONSTRUIRE(page)
  locale ruban = page:ajouter(ui.rangee())
  ruban.ancrage = "haut"
  ruban.marge = 3
  ruban.espacement = 2
  ICONE(ruban, "nouveau", "Nouvelle", "Nouvelle base de données", @BD_CMD_NOUVELLE)
  ICONE(ruban, "ouvrir", "Ouvrir", "Ouvrir (Cmd+O)", @CMD_OUVRIR)
  ICONE(ruban, "enregistrer", "Enregistrer", "Enregistrer (.ods)", @BD_CMD_ENREGISTRER)
  ICONE(ruban, "imprimer", "Imprimer", "Imprimer la liste ou l'état (PDF)", @BD_CMD_IMPRIMER)
  SEPARE(ruban)
  BDW.bvue = {}
  BDW.bvue.LISTE = OUTIL(ruban, "☰ Liste", @BD_VUE_LISTE, "Vue Liste (Maj+F9)")
  BDW.bvue.FORMULAIRE = OUTIL(ruban, "▭ Formulaire", @BD_VUE_FORMULAIRE, "Vue Formulaire (F9)")
  BDW.bvue.ETAT = OUTIL(ruban, "▤ État", @BD_VUE_ETAT, "Vue État : regroupements et totaux")
  BDW.bvue.STRUCTURE = OUTIL(ruban, "⚙ Champs", @BD_VUE_STRUCTURE, "Structure : champs et types")
  SEPARE(ruban)
  ICONE(ruban, "plus", "Ajouter", "Nouvel enregistrement", @BD_CMD_AJOUTER)
  ICONE(ruban, "supprimer", "Supprimer", "Supprimer l'enregistrement sélectionné", @BD_CMD_SUPPRIMER)
  OUTIL(ruban, "★ Marquer", @BD_CMD_MARQUER, "Marquer / démarquer l'enregistrement")
  OUTIL(ruban, "A→Z Trier…", @BD_CMD_TRIER, "Trier les enregistrements")
  OUTIL(ruban, "⏷ Filtres…", @BD_CMD_FILTRE, "Créer ou appliquer un filtre")
  OUTIL(ruban, "Tout afficher", @BD_CMD_TOUT_AFFICHER, "Enlever filtre, recherche et marquage")
  locale ressort = ruban:ajouter(ui.etiquette(""))
  ressort.poids = 1
  BDW.recherche = ruban:ajouter(ui.saisie{indication = "Rechercher dans tous les champs…"})
  BDW.recherche.largeurfixe = 260
  BDW.recherche.surchangement = @BD_RECHERCHE
  && bandeau d'information
  locale info = page:ajouter(ui.rangee())
  info.ancrage = "haut"
  info.marge = 3
  info.espacement = 8
  BDW.titre = info:ajouter(ui.etiquette(""))
  BDW.titre.couleur = "#A5B4FC"
  BDW.info = info:ajouter(ui.etiquette(""))
  BDW.info.couleur = "#94A3B8"
  BDW.info.poids = 1
  && zone centrale : une vue à la fois
  BDW.zone = page:ajouter(ui.colonne())
  BDW.zone.ancrage = "centre"
  BDW.zone.marge = 0
  BDS.base = nul
retourner

procedure BD_INITIALISER()
  && base de départ : le carnet d'adresses d'exemple (données fictives), jusqu'à ce qu'on en ouvre une autre
  si BDS.base = nul
    BD_OUVRIR_BASE(BD_MODELE("Carnet d'adresses"))
    BDS.base.modifie = faux
  finsi
retourner

procedure BD_OUVRIR_BASE(b)
  si BDS.base <> nul et BDS.base <> b
    BD_SYNCHRONISER()
    si BDS.base.modifie et BDS.base.chemin <> nul et ui.confirmer("La base « " + BDS.base.titre + " » a été modifiée. L'enregistrer ?", "question")
      BD_CMD_ENREGISTRER(nul)
    finsi
  finsi
  BDS.base = b
  b.vue = b.vue ou "liste"
  BDW.recherche.valeur = b.recherche ou ""
  BD_RAFRAICHIR()
retourner

procedure BD_VIDER_ZONE()
  pour chaque k dans {"grille", "formulaire", "etat", "structure"}
    si BDW[majuscule(k)] <> nul
      essayer
        BDW[majuscule(k)]:detruire()
      capturer e
      finessayer
      BDW[majuscule(k)] = nul
    finsi
  suivant
retourner

procedure BD_RAFRAICHIR()
  locale b = BDS.base
  si b = nul
    retourner
  finsi
  BD_VIDER_ZONE()
  pour chaque k, bt dans BDW.bvue
    bt.couleur = sisinon(minuscule(k) = b.vue, "#A5B4FC", "#94A3B8")
  suivant
  faire cas
  cas b.vue = "formulaire"
    BD_CONSTRUIRE_FORMULAIRE()
  cas b.vue = "etat"
    BD_CONSTRUIRE_ETAT()
  cas b.vue = "structure"
    BD_CONSTRUIRE_STRUCTURE()
  autrement
    BD_CONSTRUIRE_LISTE()
  fincas
  BD_UI_ETAT()
  TITRE_FENETRE()
retourner

procedure BD_UI_ETAT()
  locale b = BDS.base
  locale vis = BD_INDICES_VISIBLES(b)
  locale marques = 0
  pour chaque l dans b.lignes
    si l.marque
      marques += 1
    finsi
  suivant
  BDW.titre.valeur = "☰ " + b.titre + sisinon(b.modifie, " •", "")
  BDW.info.valeur = PLURIEL(#vis, "enregistrement") + " affiché" + sisinon(#vis > 1, "s", "") + " sur " + #b.lignes + ;
    sisinon(marques > 0, " · " + PLURIEL(marques, "marqué"), "") + ;
    sisinon(b.filtre <> nul, " · filtre « " + b.filtre.nom + " »", "") + ;
    sisinon((b.recherche ou "") <> "", " · recherche « " + b.recherche + " »", "") + sisinon(b.marques_seules, " · marqués seulement", "") + ;
    " · " + PLURIEL(#b.champs, "champ")
  STATUT_DROITE(sisinon(b.chemin <> nul, b.chemin, "non enregistrée") + sisinon(b.modifie, " · modifiée", ""))
retourner

procedure BD_MODIFIE()
  BDS.base.modifie = vrai
  BD_UI_ETAT()
  TITRE_FENETRE()
retourner

&& ------------------------------------------------------------------ vue Liste

procedure BD_CONSTRUIRE_LISTE()
  locale b = BDS.base
  locale g = BDW.zone:ajouter(ui.grille{multi = vrai})
  g.poids = 1
  locale cid = g:ajoutercolonne{nom = "c0", titre = "id", largeur = 10}
  cid.visible = faux
  locale cm = g:ajoutercolonne{nom = "m", titre = "★", genre = "case", largeur = 30}
  pour i = 1 a #b.champs
    locale c = b.champs[i]
    locale genre = "texte"
    si c.type = "Oui/Non"
      genre = "case"
    sinonsi c.type = "Choix" et c.choix <> nul
      genre = "combo"
    finsi
    si genre = "combo"
      g:ajoutercolonne{nom = "c" + i, titre = c.nom, genre = "combo", largeur = c.largeur ou 140, choix = c.choix}
    sinon
      g:ajoutercolonne{nom = "c" + i, titre = c.nom, genre = genre, largeur = c.largeur ou 140}
    finsi
  suivant
  locale rows = {}
  BDS.lignes_affichees = {}
  pour chaque i dans BD_INDICES_VISIBLES(b)
    locale l = b.lignes[i]
    locale r = {"" + l.id, l.marque = vrai}
    pour k = 1 a #b.champs
      si b.champs[k].type = "Oui/Non"
        inserer(r, l.v[k] = vrai)
      sinon
        inserer(r, BD_VALEUR_TEXTE(b, k, l.v[k]))
      finsi
    suivant
    inserer(rows, r)
    inserer(BDS.lignes_affichees, l)
  suivant
  g:remplacerlignes(rows)
  g:fixermodifiable(vrai)
  g:fixermodecolonne("c0", "lecture")
  pour i = 1 a #b.champs
    si b.champs[i].type = "Numéro auto"
      g:fixermodecolonne("c" + i, "lecture")
    finsi
  suivant
  g.surdoubleclic = @BD_LISTE_DOUBLE
  BDW.GRILLE = g
  si b.courant_id <> nul
    pour j = 1 a #BDS.lignes_affichees
      si BDS.lignes_affichees[j].id = b.courant_id
        g:selectionner(j)
      finsi
    suivant
  finsi
retourner

procedure BD_SYNCHRONISER()
  && relit la grille de la vue Liste (saisies dans les cellules) vers la base
  locale b = BDS.base
  locale g = BDW.GRILLE
  si b = nul ou g = nul
    retourner
  finsi
  locale par_id = {}
  pour chaque l dans b.lignes
    par_id["" + l.id] = l
  suivant
  locale change = faux
  pour j = 1 a g:nombre()
    locale id = chaine(g:cellule(j, "c0") ou "")
    locale l = par_id[id]
    si l = nul
      && ligne ajoutée dans la grille
      l = {id = b.prochain, v = {}, marque = faux}
      b.prochain += 1
      inserer(b.lignes, l)
      g:fixercellule(j, "c0", "" + l.id)
      change = vrai
    finsi
    locale m = g:cellule(j, "m")
    locale mb = m = vrai ou m = "true" ou m = "1" ou m = "vrai"
    si mb <> (l.marque = vrai)
      l.marque = mb
      change = vrai
    finsi
    pour k = 1 a #b.champs
      si b.champs[k].type <> "Numéro auto"
        locale brut = g:cellule(j, "c" + k)
        locale v = nul
        si b.champs[k].type = "Oui/Non"
          v = brut = vrai ou brut = "true" ou brut = "1" ou brut = "vrai"
        sinon
          v = BD_VALEUR_DEPUIS(b, k, sisinon(brut = nul, "", chaine(brut)))
        finsi
        si BD_VALEUR_TEXTE(b, k, v) <> BD_VALEUR_TEXTE(b, k, l.v[k])
          l.v[k] = v
          change = vrai
        finsi
      finsi
    suivant
  suivant
  locale sel = g:selection()
  si sel <> nul et sel >= 1 et sel <= g:nombre()
    b.courant_id = nombre(chaine(g:cellule(sel, "c0")))
  finsi
  si change
    BD_MODIFIE()
  finsi
retourner

procedure BD_LISTE_DOUBLE(ev)
  BD_SYNCHRONISER()
  BD_VUE_FORMULAIRE(nul)
retourner

&& ------------------------------------------------------------------ vue Formulaire

fonction BD_LIGNE_COURANTE()
  locale b = BDS.base
  pour i = 1 a #b.lignes
    si b.lignes[i].id = b.courant_id
      retourner i
    finsi
  suivant
  locale vis = BD_INDICES_VISIBLES(b)
  si #vis > 0
    b.courant_id = b.lignes[vis[1]].id
    retourner vis[1]
  finsi
retourner 0

procedure BD_CONSTRUIRE_FORMULAIRE()
  locale b = BDS.base
  locale p = BDW.zone:ajouter(ui.panneau{disposition = "vertical", defilement = "vertical"})
  p.poids = 1
  BDW.FORMULAIRE = p
  locale nav = p:ajouter(ui.rangee())
  nav.espacement = 4
  nav.marge = 6
  OUTIL(nav, "⏮", @BD_NAV_PREMIER, "Premier enregistrement (Cmd+Début)")
  OUTIL(nav, "◀", @BD_NAV_PRECEDENT, "Précédent (Cmd+Page préc.)")
  BDW.position = nav:ajouter(ui.etiquette(""))
  BDW.position.largeurfixe = 140
  OUTIL(nav, "▶", @BD_NAV_SUIVANT, "Suivant (Cmd+Page suiv.)")
  OUTIL(nav, "⏭", @BD_NAV_DERNIER, "Dernier enregistrement (Cmd+Fin)")
  OUTIL(nav, "+ Nouveau", @BD_CMD_AJOUTER, "")
  locale i = BD_LIGNE_COURANTE()
  locale l = b.lignes[i]
  locale vis = BD_INDICES_VISIBLES(b)
  BDW.position.valeur = sisinon(l = nul, "aucun enregistrement", "Fiche " + max(1, INDEX_DE(vis, i)) + " / " + #vis + sisinon(l.marque, "  ★", ""))
  locale carte = p:ajouter(ui.cadre(b.titre))
  carte.marge = 10
  carte.espacement = 6
  BDW.champs_form = {}
  pour k = 1 a #b.champs
    locale c = b.champs[k]
    locale r = carte:ajouter(ui.rangee())
    r.espacement = 8
    locale lb = r:ajouter(ui.etiquette(c.nom))
    lb.largeurfixe = 170
    lb.couleur = "#A5B4FC"
    locale v = sisinon(l = nul, nul, l.v[k])
    locale ct = nul
    faire cas
    cas c.type = "Oui/Non"
      ct = r:ajouter(ui.cases(""))
      ct:cocher(1, v = vrai)
    cas c.type = "Choix" et c.choix <> nul
      ct = r:ajouter(ui.combo())
      ct:ajouter("")
      pour chaque x dans c.choix
        ct:ajouter(x)
      suivant
      COMBO_FIXER(ct, BD_CHOIX_COMBO(c), BD_VALEUR_TEXTE(b, k, v))
    cas c.type = "Note"
      ct = r:ajouter(ui.saisie{multiligne = vrai, texte = BD_VALEUR_TEXTE(b, k, v)})
      ct.hauteurfixe = 80
    autrement
      ct = r:ajouter(ui.saisie{texte = BD_VALEUR_TEXTE(b, k, v), indication = sisinon(c.type = "Date", "JJ/MM/AAAA", sisinon(c.type = "Heure", "HH:MM", ""))})
      si c.type = "Numéro auto"
        ct.actif = faux
      finsi
    fincas
    ct.poids = 1
    && listes déroulantes : surselection (le choix de l'utilisateur) ; autres champs : surchangement
    si c.type = "Choix" et c.choix <> nul
      ct.surselection = @BD_FORM_CHANGE
    sinon
      ct.surchangement = @BD_FORM_CHANGE
    finsi
    inserer(BDW.champs_form, ct)
  suivant
  BDS.form_ligne = i
retourner

procedure BD_FORM_CHANGE(ev)
  && enregistre la fiche au fil de la saisie
  locale b = BDS.base
  locale l = b.lignes[BDS.form_ligne]
  si l = nul
    retourner
  finsi
  pour k = 1 a #b.champs
    locale ct = BDW.champs_form[k]
    locale t = b.champs[k].type
    si t = "Oui/Non"
      l.v[k] = ct:coche(1)
    sinonsi t = "Choix" et b.champs[k].choix <> nul
      l.v[k] = BD_VALEUR_DEPUIS(b, k, COMBO_LIRE(ct, BD_CHOIX_COMBO(b.champs[k])))
    sinonsi t <> "Numéro auto"
      l.v[k] = BD_VALEUR_DEPUIS(b, k, ct.valeur)
    finsi
  suivant
  b.modifie = vrai
  BDW.titre.valeur = "☰ " + b.titre + " •"
retourner

procedure BD_NAVIGUER(sens)
  locale b = BDS.base
  locale vis = BD_INDICES_VISIBLES(b)
  si #vis = 0
    retourner
  finsi
  locale p = INDEX_DE(vis, BD_LIGNE_COURANTE())
  faire cas
  cas sens = "premier"
    p = 1
  cas sens = "dernier"
    p = #vis
  cas sens = "suivant"
    p = min(#vis, p + 1)
  cas sens = "precedent"
    p = max(1, p - 1)
  fincas
  b.courant_id = b.lignes[vis[max(1, p)]].id
  BD_RAFRAICHIR()
retourner

procedure BD_NAV_PREMIER(ev)
  BD_NAVIGUER("premier")
retourner
procedure BD_NAV_PRECEDENT(ev)
  BD_NAVIGUER("precedent")
retourner
procedure BD_NAV_SUIVANT(ev)
  BD_NAVIGUER("suivant")
retourner
procedure BD_NAV_DERNIER(ev)
  BD_NAVIGUER("dernier")
retourner

&& ------------------------------------------------------------------ vue Structure

procedure BD_CONSTRUIRE_STRUCTURE()
  locale b = BDS.base
  locale p = BDW.zone:ajouter(ui.colonne())
  p.poids = 1
  BDW.STRUCTURE = p
  locale r = p:ajouter(ui.rangee())
  r.marge = 6
  r.espacement = 4
  OUTIL(r, "+ Champ", @BD_CHAMP_AJOUTER, "Ajouter un champ")
  OUTIL(r, "Modifier…", @BD_CHAMP_MODIFIER, "Renommer, changer le type, la largeur, les choix")
  OUTIL(r, "↑", @BD_CHAMP_MONTER, "Monter le champ")
  OUTIL(r, "↓", @BD_CHAMP_DESCENDRE, "Descendre le champ")
  OUTIL(r, "Supprimer", @BD_CHAMP_SUPPRIMER, "Supprimer le champ et ses données")
  locale t = p:ajouter(ui.liste())
  t.poids = 1
  t.surdoubleclic = @BD_CHAMP_MODIFIER
  pour chaque c dans b.champs
    t:ajouter(c.nom + "      " + c.type + " · largeur " + (c.largeur ou 140) + sisinon(c.choix <> nul, " · choix : " + joindre(c.choix ou {}, ", "), ""))
  suivant
  BDW.liste_champs = t
  si BDS.champ_sel <> nul
    t:selectionner(BDS.champ_sel)
  finsi
  locale aide = p:ajouter(ui.etiquette("Types : Texte, Nombre, Monétaire, Date, Heure, Oui/Non (case), Choix (liste de valeurs), Numéro auto, Note (texte long)."))
  aide.couleur = "#94A3B8"
retourner

procedure BD_CHAMP_AJOUTER(ev)
  FORMULAIRE("Nouveau champ", { ;
    {cle = "nom", libelle = "Nom du champ", genre = "texte", valeur = ""}, ;
    {cle = "type", libelle = "Type", genre = "combo", choix = BD_TYPES(), valeur = "Texte"}, ;
    {cle = "largeur", libelle = "Largeur dans la liste", genre = "nombre", valeur = 140}, ;
    {cle = "choix", libelle = "Choix (type Choix, séparés par ;)", genre = "texte", valeur = ""} ;
  }, @BD_CHAMP_AJOUTER_OK, 520, 240)
retourner

procedure BD_CHAMP_AJOUTER_OK(v)
  locale b = BDS.base
  si rogner(v.nom ou "") = "" ou BD_INDEX_CHAMP(b, v.nom) > 0
    ui.alerte("Nom vide ou déjà utilisé.", "attention", "Base de données")
    retourner
  finsi
  inserer(b.champs, {nom = rogner(v.nom), type = v.type, largeur = entier(v.largeur ou 140), choix = sisinon(v.type = "Choix", BD_LISTE_CHOIX(v.choix), nul)})
  locale k = #b.champs
  pour chaque l dans b.lignes
    si v.type = "Numéro auto"
      l.v[k] = l.id
    finsi
  suivant
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

fonction BD_LISTE_CHOIX(t)
  locale r = {}
  pour chaque x dans decouper(t ou "", ";")
    si rogner(x) <> ""
      inserer(r, rogner(x))
    finsi
  suivant
retourner r

procedure BD_CHAMP_MODIFIER(ev)
  locale b = BDS.base
  locale i = BDW.liste_champs:selection()
  si i = nul ou i < 1 ou i > #b.champs
    STATUT("Sélectionnez un champ.")
    retourner
  finsi
  BDS.champ_sel = i
  locale c = b.champs[i]
  FORMULAIRE("Champ « " + c.nom + " »", { ;
    {cle = "nom", libelle = "Nom du champ", genre = "texte", valeur = c.nom}, ;
    {cle = "type", libelle = "Type", genre = "combo", choix = BD_TYPES(), valeur = c.type}, ;
    {cle = "largeur", libelle = "Largeur dans la liste", genre = "nombre", valeur = c.largeur ou 140}, ;
    {cle = "choix", libelle = "Choix (type Choix, séparés par ;)", genre = "texte", valeur = joindre(c.choix ou {}, ";")} ;
  }, @BD_CHAMP_MODIFIER_OK, 520, 240, i)
retourner

procedure BD_CHAMP_MODIFIER_OK(v)
  locale b = BDS.base
  locale i = v.contexte_
  locale c = b.champs[i]
  && conversion des valeurs quand le type change
  si v.type <> c.type
    locale textes = {}
    pour chaque l dans b.lignes
      inserer(textes, BD_VALEUR_TEXTE(b, i, l.v[i]))
    suivant
    c.type = v.type
    pour j = 1 a #b.lignes
      b.lignes[j].v[i] = sisinon(v.type = "Numéro auto", b.lignes[j].id, BD_VALEUR_DEPUIS(b, i, textes[j]))
    suivant
  finsi
  si rogner(v.nom ou "") <> ""
    c.nom = rogner(v.nom)
  finsi
  c.largeur = entier(v.largeur ou 140)
  c.choix = sisinon(v.type = "Choix", BD_LISTE_CHOIX(v.choix), nul)
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

procedure BD_CHAMP_DEPLACER(d)
  locale b = BDS.base
  locale i = BDW.liste_champs:selection()
  si i = nul ou i + d < 1 ou i + d > #b.champs
    retourner
  finsi
  locale x = b.champs[i]
  b.champs[i] = b.champs[i + d]
  b.champs[i + d] = x
  pour chaque l dans b.lignes
    locale y = l.v[i]
    l.v[i] = l.v[i + d]
    l.v[i + d] = y
  suivant
  BDS.champ_sel = i + d
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

procedure BD_CHAMP_MONTER(ev)
  BD_CHAMP_DEPLACER(-1)
retourner
procedure BD_CHAMP_DESCENDRE(ev)
  BD_CHAMP_DEPLACER(1)
retourner

procedure BD_CHAMP_SUPPRIMER(ev)
  locale b = BDS.base
  locale i = BDW.liste_champs:selection()
  si i = nul ou i < 1 ou i > #b.champs ou #b.champs = 1
    retourner
  finsi
  si non ui.confirmer("Supprimer le champ « " + b.champs[i].nom + " » et toutes ses données ?", "question")
    retourner
  finsi
  retirer(b.champs, i)
  pour chaque l dans b.lignes
    locale nv = {}
    pour k = 1 a #b.champs + 1
      si k <> i
        nv[sisinon(k < i, k, k - 1)] = l.v[k]
      finsi
    suivant
    l.v = nv
  suivant
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

&& ------------------------------------------------------------------ enregistrements

procedure BD_CMD_AJOUTER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale l = {id = b.prochain, v = {}, marque = faux}
  b.prochain += 1
  pour k = 1 a #b.champs
    si b.champs[k].type = "Numéro auto"
      l.v[k] = l.id
    sinonsi b.champs[k].type = "Oui/Non"
      l.v[k] = faux
    finsi
  suivant
  inserer(b.lignes, l)
  b.courant_id = l.id
  && la nouvelle fiche doit rester visible
  b.recherche = ""
  BDW.recherche.valeur = ""
  b.filtre = nul
  b.marques_seules = faux
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

fonction BD_SELECTION_IDS()
  locale r = {}
  locale g = BDW.GRILLE
  si g <> nul
    pour k = 1 a g:nombreselection()
      locale j = g:selection(k)
      si j <> nul et j >= 1 et j <= g:nombre()
        inserer(r, nombre(chaine(g:cellule(j, "c0"))))
      finsi
    suivant
  sinonsi BDS.base.courant_id <> nul
    inserer(r, BDS.base.courant_id)
  finsi
retourner r

procedure BD_CMD_SUPPRIMER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale ids = BD_SELECTION_IDS()
  si #ids = 0
    STATUT("Sélectionnez les enregistrements à supprimer.")
    retourner
  finsi
  si non ui.confirmer("Supprimer " + PLURIEL(#ids, "enregistrement") + " ?", "question")
    retourner
  finsi
  pour i = #b.lignes a 1 pas -1
    si contient(ids, b.lignes[i].id)
      retirer(b.lignes, i)
    finsi
  suivant
  b.courant_id = nul
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

procedure BD_CMD_MARQUER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale ids = BD_SELECTION_IDS()
  pour chaque l dans b.lignes
    si contient(ids, l.id)
      l.marque = non l.marque
    finsi
  suivant
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

procedure BD_CMD_MARQUES_SEULES(ev)
  BD_SYNCHRONISER()
  BDS.base.marques_seules = non BDS.base.marques_seules
  BD_RAFRAICHIR()
retourner

procedure BD_CMD_TOUT_AFFICHER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  b.filtre = nul
  b.recherche = ""
  b.marques_seules = faux
  BDW.recherche.valeur = ""
  BD_RAFRAICHIR()
retourner

procedure BD_RECHERCHE(ev)
  si BDS.base = nul
    retourner
  finsi
  BD_SYNCHRONISER()
  BDS.base.recherche = BDW.recherche.valeur ou ""
  BD_RAFRAICHIR()
retourner

&& ------------------------------------------------------------------ tri

procedure BD_CMD_TRIER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale noms = {"(aucun)"}
  pour chaque c dans b.champs
    inserer(noms, c.nom)
  suivant
  FORMULAIRE("Trier les enregistrements", { ;
    {cle = "k1", libelle = "Trier par", genre = "combo", choix = noms, valeur = noms[2]}, ;
    {cle = "o1", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1}, ;
    {cle = "k2", libelle = "Puis par", genre = "combo", choix = noms, valeur = "(aucun)"}, ;
    {cle = "o2", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1}, ;
    {cle = "k3", libelle = "Puis par", genre = "combo", choix = noms, valeur = "(aucun)"}, ;
    {cle = "o3", libelle = "Ordre", genre = "radio", choix = {"Croissant", "Décroissant"}, valeur = 1} ;
  }, @BD_CMD_TRIER_OK, 520, 320)
retourner

procedure BD_CMD_TRIER_OK(v)
  locale b = BDS.base
  locale cles = {}
  pour chaque p dans {{v.k1, v.o1}, {v.k2, v.o2}, {v.k3, v.o3}}
    locale k = BD_INDEX_CHAMP(b, p[1] ou "")
    si k > 0
      inserer(cles, {k = k, croissant = p[2] <> 2})
    finsi
  suivant
  BD_TRIER(b, cles)
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

procedure BD_TRIER(b, cles)
  BDS.tri = cles
  trier(b.lignes, @BD_TRI_COMPARER)
retourner

fonction BD_TRI_COMPARER(a, b)
  pour chaque k dans BDS.tri
    locale va = a.v[k.k], vb = b.v[k.k]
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
retourner a.id < b.id

&& ------------------------------------------------------------------ filtres

procedure BD_CMD_FILTRE(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale items = {{libelle = "+ Nouveau filtre…", detail = "jusqu'à cinq critères reliés par ET / OU", valeur = "nouveau"}}
  pour chaque f dans b.filtres
    locale l = {}
    pour chaque cr dans f.criteres
      inserer(l, sisinon(#l > 0, (cr.lien ou "ET") + " ", "") + cr.champ + " " + cr.op + " " + (cr.valeur ou ""))
    suivant
    inserer(items, {libelle = "⏷ " + f.nom, detail = joindre(l, " "), valeur = f})
  suivant
  inserer(items, {libelle = "★ Afficher seulement les enregistrements marqués", detail = "ou tous à nouveau", valeur = "marques"})
  inserer(items, {libelle = "✕ Enlever le filtre", detail = "tout afficher", valeur = "aucun"})
  QUICKPICK("Filtres de « " + b.titre + " »", items, @BD_FILTRE_CHOIX)
retourner

procedure BD_FILTRE_CHOIX(v)
  locale b = BDS.base
  faire cas
  cas v = "nouveau"
    BD_FILTRE_EDITER()
  cas v = "aucun"
    b.filtre = nul
    BD_RAFRAICHIR()
  cas v = "marques"
    BD_CMD_MARQUES_SEULES(nul)
  autrement
    b.filtre = v
    BD_RAFRAICHIR()
  fincas
retourner

procedure BD_FILTRE_EDITER()
  locale b = BDS.base
  locale noms = {"(aucun)"}
  pour chaque c dans b.champs
    inserer(noms, c.nom)
  suivant
  locale champs = {{cle = "nom", libelle = "Nom du filtre", genre = "texte", valeur = "Filtre " + (#b.filtres + 1)}}
  pour i = 1 a 5
    si i > 1
      inserer(champs, {cle = "lien" + i, libelle = "Relié par", genre = "radio", choix = {"ET", "OU"}, valeur = 1})
    finsi
    inserer(champs, {cle = "champ" + i, libelle = "Champ " + i, genre = "combo", choix = noms, valeur = sisinon(i = 1, noms[2], "(aucun)")})
    inserer(champs, {cle = "op" + i, libelle = "Comparaison", genre = "combo", choix = BD_OPERATEURS(), valeur = "contient"})
    inserer(champs, {cle = "val" + i, libelle = "Valeur", genre = "texte", valeur = ""})
  suivant
  FORMULAIRE("Nouveau filtre", champs, @BD_FILTRE_OK, 560, 780)
retourner

procedure BD_FILTRE_OK(v)
  locale b = BDS.base
  locale f = {nom = v.nom ou "Filtre", criteres = {}}
  pour i = 1 a 5
    locale ch = v[majuscule("champ" + i)]
    si ch <> nul et ch <> "(aucun)"
      inserer(f.criteres, {champ = ch, op = v[majuscule("op" + i)], valeur = v[majuscule("val" + i)], lien = sisinon(v[majuscule("lien" + i)] = 2, "OU", "ET")})
    finsi
  suivant
  si #f.criteres = 0
    retourner
  finsi
  inserer(b.filtres, f)
  b.filtre = f
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

&& ------------------------------------------------------------------ états

procedure BD_VUE_ETAT(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  si #b.etats = 0
    BD_ETAT_NOUVEAU(nul)
    retourner
  finsi
  b.vue = "etat"
  BD_RAFRAICHIR()
retourner

procedure BD_ETAT_NOUVEAU(ev)
  locale b = BDS.base
  locale noms = {"(aucun)"}
  pour chaque c dans b.champs
    inserer(noms, c.nom)
  suivant
  locale num = {"(aucun)"}
  pour chaque c dans b.champs
    si c.type = "Nombre" ou c.type = "Monétaire"
      inserer(num, c.nom)
    finsi
  suivant
  locale liste = {}
  pour chaque c dans b.champs
    si #liste < 5 et c.type <> "Note"
      inserer(liste, c.nom)
    finsi
  suivant
  FORMULAIRE("Nouvel état", { ;
    {cle = "nom", libelle = "Titre de l'état", genre = "texte", valeur = b.titre + " — état " + (#b.etats + 1)}, ;
    {cle = "champs", libelle = "Champs affichés (séparés par ;)", genre = "texte", valeur = joindre(liste, ";")}, ;
    {cle = "tri", libelle = "Trier par", genre = "combo", choix = noms, valeur = noms[2]}, ;
    {cle = "groupe", libelle = "Regrouper par", genre = "combo", choix = noms, valeur = "(aucun)"}, ;
    {cle = "total", libelle = "Totaliser le champ", genre = "combo", choix = num, valeur = num[min(2, #num)]}, ;
    {cle = "calcul", libelle = "Calcul", genre = "combo", choix = {"Somme", "Moyenne", "Minimum", "Maximum", "Nombre"}, valeur = "Somme"}, ;
    {cle = "filtre", libelle = "Enregistrements", genre = "radio", choix = {"Ceux qui sont affichés (filtre actif)", "Tous"}, valeur = 1} ;
  }, @BD_ETAT_NOUVEAU_OK, 600, 400)
retourner

procedure BD_ETAT_NOUVEAU_OK(v)
  locale b = BDS.base
  inserer(b.etats, {nom = v.nom, champs = BD_LISTE_CHOIX(v.champs), tri = v.tri, groupe = v.groupe, total = v.total, calcul = v.calcul, tous = v.filtre = 2})
  b.etat_courant = #b.etats
  b.vue = "etat"
  BD_MODIFIE()
  BD_RAFRAICHIR()
retourner

fonction BD_CALCUL(l, calcul)
  si #l = 0
    retourner sisinon(calcul = "Nombre", 0, nul)
  finsi
  locale s = 0, mn = l[1], mx = l[1]
  pour chaque x dans l
    s += x
    mn = min(mn, x)
    mx = max(mx, x)
  suivant
  faire cas
  cas calcul = "Moyenne"
    retourner s / #l
  cas calcul = "Minimum"
    retourner mn
  cas calcul = "Maximum"
    retourner mx
  cas calcul = "Nombre"
    retourner #l
  fincas
retourner s

fonction BD_ETAT_MARKDOWN(b, e)
  && état → Markdown enrichi (affichage et PDF)
  locale idx = sisinon(e.tous, {}, BD_INDICES_VISIBLES(b))
  si e.tous
    pour i = 1 a #b.lignes
      inserer(idx, i)
    suivant
  finsi
  locale ks = {}
  pour chaque n dans e.champs
    locale k = BD_INDEX_CHAMP(b, n)
    si k > 0
      inserer(ks, k)
    finsi
  suivant
  si #ks = 0
    pour k = 1 a #b.champs
      inserer(ks, k)
    suivant
  finsi
  locale kg = BD_INDEX_CHAMP(b, e.groupe ou "")
  locale kt = BD_INDEX_CHAMP(b, e.tri ou "")
  locale ktot = BD_INDEX_CHAMP(b, e.total ou "")
  && tri : groupe d'abord
  locale lignes = {}
  pour chaque i dans idx
    inserer(lignes, b.lignes[i])
  suivant
  locale cles = {}
  si kg > 0
    inserer(cles, {k = kg, croissant = vrai})
  finsi
  si kt > 0
    inserer(cles, {k = kt, croissant = vrai})
  finsi
  si #cles > 0
    BDS.tri = cles
    trier(lignes, @BD_TRI_COMPARER)
  finsi
  locale md = {"# " + e.nom, "", "*" + PLURIEL(#lignes, "enregistrement") + " · " + DATE_LONGUE(AUJOURDHUI()) + "*", ""}
  locale entete = {}
  locale sep = {}
  pour chaque k dans ks
    inserer(entete, b.champs[k].nom)
    inserer(sep, sisinon(b.champs[k].type = "Nombre" ou b.champs[k].type = "Monétaire", "--:", "---"))
  suivant
  locale tous_nombres = {}
  locale groupe_courant = car(1)
  locale vals_groupe = {}
  locale ouvert = faux
  pour j = 1 a #lignes + 1
    locale l = lignes[j]
    locale g = nul
    si l <> nul et kg > 0
      g = BD_VALEUR_TEXTE(b, kg, l.v[kg])
    finsi
    si kg > 0 et (l = nul ou g <> groupe_courant)
      si ouvert et ktot > 0
        inserer(md, "")
        inserer(md, "**" + e.calcul + " de " + b.champs[ktot].nom + " : " + BD_VALEUR_TEXTE(b, ktot, BD_CALCUL(vals_groupe, e.calcul)) + "** (" + PLURIEL(#vals_groupe, "valeur") + ")")
      finsi
      si l <> nul
        inserer(md, "")
        inserer(md, "## " + sisinon(g = "", "(vide)", g))
        inserer(md, "")
        inserer(md, "| " + joindre(entete, " | ") + " |")
        inserer(md, "|" + joindre(sep, "|") + "|")
        groupe_courant = g
        vals_groupe = {}
        ouvert = vrai
      finsi
    finsi
    si kg = 0 et j = 1
      inserer(md, "| " + joindre(entete, " | ") + " |")
      inserer(md, "|" + joindre(sep, "|") + "|")
    finsi
    si l <> nul
      locale cels = {}
      pour chaque k dans ks
        inserer(cels, remplacertexte(remplacertexte(BD_VALEUR_TEXTE(b, k, l.v[k]), "|", "/"), car(10), " "))
      suivant
      inserer(md, "| " + joindre(cels, " | ") + " |")
      si ktot > 0 et type(l.v[ktot]) = "nombre"
        inserer(vals_groupe, l.v[ktot])
        inserer(tous_nombres, l.v[ktot])
      finsi
    finsi
  suivant
  si ktot > 0
    inserer(md, "")
    inserer(md, "> [!NOTE]")
    inserer(md, "> **Total général — " + e.calcul + " de " + b.champs[ktot].nom + " : " + BD_VALEUR_TEXTE(b, ktot, BD_CALCUL(tous_nombres, e.calcul)) + "**")
  finsi
retourner joindre(md, car(10))

procedure BD_CONSTRUIRE_ETAT()
  locale b = BDS.base
  locale p = BDW.zone:ajouter(ui.colonne())
  p.poids = 1
  BDW.ETAT = p
  locale r = p:ajouter(ui.rangee())
  r.marge = 6
  r.espacement = 4
  locale c = r:ajouter(ui.combo())
  pour chaque e dans b.etats
    c:ajouter(e.nom)
  suivant
  b.etat_courant = BORNER(b.etat_courant ou 1, 1, max(1, #b.etats))
  c:selectionner(b.etat_courant)
  c.largeurfixe = 320
  c.surselection = @BD_ETAT_CHOIX
  BDW.combo_etat = c
  OUTIL(r, "+ Nouvel état", @BD_ETAT_NOUVEAU, "")
  OUTIL(r, "PDF…", @BD_ETAT_PDF, "Exporter l'état en PDF")
  OUTIL(r, "Supprimer l'état", @BD_ETAT_SUPPRIMER, "")
  locale e = b.etats[b.etat_courant]
  locale m = p:ajouter(ui.markdown(sisinon(e = nul, "Aucun état.", BD_ETAT_MARKDOWN(b, e))))
  m.poids = 1
retourner

procedure BD_ETAT_CHOIX(ev)
  BDS.base.etat_courant = BDW.combo_etat:selection() ou 1
  BD_RAFRAICHIR()
retourner

procedure BD_ETAT_SUPPRIMER(ev)
  locale b = BDS.base
  si #b.etats > 0
    retirer(b.etats, b.etat_courant)
    b.etat_courant = 1
    si #b.etats = 0
      b.vue = "liste"
    finsi
    BD_MODIFIE()
    BD_RAFRAICHIR()
  finsi
retourner

procedure BD_ETAT_PDF(ev)
  locale b = BDS.base
  locale e = b.etats[b.etat_courant]
  si e = nul
    retourner
  finsi
  locale c = ui.enregistrerfichier{titre = "Exporter l'état", dossier = DOSSIER_DOCUMENTS(), nom = e.nom + ".pdf", filtre = "PDF|*.pdf"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  pub.pdf(AVEC_EXTENSION(c, "pdf"), BD_ETAT_MARKDOWN(b, e))
  STATUT("État exporté : " + c)
retourner

&& ------------------------------------------------------------------ changement de vue

procedure BD_CHANGER_VUE(v)
  BD_SYNCHRONISER()
  BDS.base.vue = v
  BD_RAFRAICHIR()
retourner

procedure BD_VUE_LISTE(ev)
  BD_CHANGER_VUE("liste")
retourner
procedure BD_VUE_FORMULAIRE(ev)
  BD_CHANGER_VUE("formulaire")
retourner
procedure BD_VUE_STRUCTURE(ev)
  BD_CHANGER_VUE("structure")
retourner

&& ------------------------------------------------------------------ fichiers : classeur ODS « Données » + « Champs »

procedure BD_CMD_NOUVELLE(ev)
  FORMULAIRE("Nouvelle base de données", { ;
    {cle = "titre", libelle = "Nom de la base", genre = "texte", valeur = "Ma base"}, ;
    {cle = "champs", libelle = "Champs (séparés par ;)", genre = "texte", valeur = "Nom;Prénom;Téléphone;Courriel;Notes"}, ;
    {cle = "info", libelle = "Les types se règlent ensuite dans la vue Champs ; vous pouvez aussi partir d'un modèle de l'Accueil.", genre = "info"} ;
  }, @BD_CMD_NOUVELLE_OK, 600, 220)
retourner

procedure BD_CMD_NOUVELLE_OK(v)
  locale l = {}
  pour chaque n dans BD_LISTE_CHOIX(v.champs)
    inserer(l, {n, sisinon(n = "Notes", "Note", "Texte")})
  suivant
  si #l = 0
    l = {{"Nom", "Texte"}}
  finsi
  BD_OUVRIR_BASE(BD_NOUVELLE_BASE(v.titre ou "Base", l))
  BDS.base.modifie = vrai
  OUVRIR_ESPACE("base")
retourner

fonction BD_EST_BASE(chemin)
  && un classeur dont une feuille s'appelle « Champs » avec l'en-tête Popcorn
  essayer
    locale a = archive.ouvrir(chemin)
    locale c = a:lire("content.xml") ou ""
    retourner contient(c, 'table:name="Champs"') et contient(c, "Popcorn base de données")
  capturer e
  finessayer
retourner faux

procedure BD_ECRIRE_ODS(b, chemin)
  && la base devient un classeur : « Données » (une ligne par enregistrement) et « Champs » (structure)
  locale cl = TB_NOUVEAU(b.titre)
  locale fd = cl.feuilles[1]
  fd.nom = "Données"
  locale fc = TB_NOUVELLE_FEUILLE("Champs")
  inserer(cl.feuilles, fc)
  pour k = 1 a #b.champs
    locale c = b.champs[k]
    fd.cel[CLE(1, k)] = {val = c.nom, fmt = {G = vrai, FOND = "#DDEBF7"}}
    fd.larg[k] = c.largeur ou 140
  suivant
  fd.cel[CLE(1, #b.champs + 1)] = {val = "★", fmt = {G = vrai, FOND = "#DDEBF7"}}
  pour j = 1 a #b.lignes
    locale l = b.lignes[j]
    pour k = 1 a #b.champs
      locale v = l.v[k]
      locale t = b.champs[k].type
      locale fm = nul
      si t = "Date" et type(v) = "nombre"
        v = SERIE_DE_JOURS(v)
        fm = {NUM = "date"}
      sinonsi t = "Heure" et type(v) = "nombre"
        v = v / 1440
        fm = {NUM = "heure"}
      sinonsi t = "Monétaire" et type(v) = "nombre"
        fm = {NUM = "monetaire", DEC = 2}
      finsi
      si v <> nul
        fd.cel[CLE(j + 1, k)] = {val = v, fmt = fm}
      finsi
    suivant
    si l.marque
      fd.cel[CLE(j + 1, #b.champs + 1)] = {val = vrai}
    finsi
  suivant
  TB_ECRIRE(fc, 1, 1, "Popcorn base de données")
  TB_LIGNE(fc, 2, {"Champ", "Type", "Largeur", "Choix"})
  pour k = 1 a #b.champs
    locale c = b.champs[k]
    fc.cel[CLE(k + 2, 1)] = {val = c.nom}
    fc.cel[CLE(k + 2, 2)] = {val = c.type}
    fc.cel[CLE(k + 2, 3)] = {val = c.largeur ou 140}
    si c.choix <> nul
      fc.cel[CLE(k + 2, 4)] = {val = joindre(c.choix, ";")}
    finsi
  suivant
  && filtres et états (JSON dans la feuille Champs, cellule F1)
  fc.cel[CLE(1, 6)] = {val = json({filtres = b.filtres, etats = b.etats})}
  ODS_ECRIRE(cl, chemin)
retourner

fonction BD_LIRE_ODS(chemin)
  locale cl = ODS_LIRE(chemin)
  locale fd = cl.feuilles[1]
  locale fc = TB_FEUILLE_NOMMEE_DANS(cl, "Champs")
  locale fdon = TB_FEUILLE_NOMMEE_DANS(cl, "Données") ou fd
  locale champs = {}
  locale e = TB_ETENDUE(fdon)
  pour k = 1 a e.c
    locale x = TB_CEL(fdon, 1, k)
    locale nom = sisinon(x = nul, "Champ " + k, TB_TXT(x.val))
    si nom <> "★"
      inserer(champs, {nom, "Texte", fdon.larg[k] ou 140})
    finsi
  suivant
  locale b = BD_NOUVELLE_BASE(SANS_EXTENSION(fichier.nom(chemin)), champs)
  && types depuis la feuille Champs, sinon déduits des valeurs
  si fc <> nul
    pour k = 1 a #b.champs
      locale ty = TB_CEL(fc, k + 2, 2)
      si ty <> nul et INDEX_DE(BD_TYPES(), ty.val) > 0
        b.champs[k].type = ty.val
      finsi
      locale ch = TB_CEL(fc, k + 2, 4)
      si ch <> nul
        b.champs[k].choix = BD_LISTE_CHOIX(TB_TXT(ch.val))
      finsi
    suivant
    locale js = TB_CEL(fc, 1, 6)
    si js <> nul et type(js.val) = "chaine"
      essayer
        locale x = dejson(js.val)
        b.filtres = x.FILTRES ou {}
        b.etats = x.ETATS ou {}
      capturer err
      finessayer
    finsi
  sinon
    pour k = 1 a #b.champs
      locale c2 = TB_CEL(fdon, 2, k)
      si c2 <> nul et type(c2.val) = "nombre"
        b.champs[k].type = sisinon(c2.fmt <> nul et c2.fmt.num = "date", "Date", sisinon(c2.fmt <> nul et c2.fmt.num = "monetaire", "Monétaire", "Nombre"))
      finsi
    suivant
  finsi
  pour r = 2 a e.r
    locale l = {id = b.prochain, v = {}, marque = faux}
    b.prochain += 1
    pour k = 1 a #b.champs
      locale x = TB_CEL(fdon, r, k)
      si x <> nul et x.val <> nul
        locale v = x.val
        locale t = b.champs[k].type
        si t = "Date" et type(v) = "nombre"
          v = JOURS_DE_SERIE(v)
        sinonsi t = "Heure" et type(v) = "nombre"
          v = arrondi(v * 1440)
        sinonsi type(v) <> "nombre" et type(v) <> "logique"
          v = BD_VALEUR_DEPUIS(b, k, TB_TXT(v))
        finsi
        l.v[k] = v
      finsi
    suivant
    locale m = TB_CEL(fdon, r, #b.champs + 1)
    l.marque = m <> nul et m.val = vrai
    inserer(b.lignes, l)
  suivant
retourner b

fonction BD_LIRE_CSV(chemin)
  locale lignes = CSV_ANALYSER(fichier.lire(chemin), nul)
  locale champs = {}
  pour chaque n dans lignes[1] ou {}
    inserer(champs, {sisinon(rogner(n) = "", "Champ", rogner(n)), "Texte"})
  suivant
  locale b = BD_NOUVELLE_BASE(SANS_EXTENSION(fichier.nom(chemin)), champs)
  pour r = 2 a #lignes
    locale l = {id = b.prochain, v = {}, marque = faux}
    b.prochain += 1
    pour k = 1 a #b.champs
      locale t = lignes[r][k]
      si t <> nul et t <> ""
        l.v[k] = t
      finsi
    suivant
    inserer(b.lignes, l)
  suivant
  && types déduits : colonnes entièrement numériques ou en dates
  pour k = 1 a #b.champs
    locale tout_nb = vrai, tout_date = vrai, n = 0
    pour chaque l dans b.lignes
      si l.v[k] <> nul
        n += 1
        si NOMBRE_FR(l.v[k]) = nul
          tout_nb = faux
        finsi
        si LIRE_DATE(l.v[k]) = nul ou non contient(l.v[k], "/")
          tout_date = faux
        finsi
      finsi
    suivant
    si n > 0 et (tout_nb ou tout_date)
      b.champs[k].type = sisinon(tout_date, "Date", "Nombre")
      pour chaque l dans b.lignes
        l.v[k] = BD_VALEUR_DEPUIS(b, k, l.v[k])
      suivant
    finsi
  suivant
retourner b

procedure BD_OUVRIR_CHEMIN(chemin)
  locale b = nul
  si EXTENSION(chemin) = "csv"
    b = BD_LIRE_CSV(chemin)
  sinon
    b = BD_LIRE_ODS(chemin)
    b.chemin = chemin
  finsi
  b.titre = SANS_EXTENSION(fichier.nom(chemin))
  b.modifie = faux
  BD_OUVRIR_BASE(b)
  OUVRIR_ESPACE("base")
  HISTORIQUE_AJOUTER(chemin, "base", b.titre)
  STATUT("Base ouverte : " + chemin + " (" + PLURIEL(#b.lignes, "enregistrement") + ")")
retourner

procedure BD_CMD_ENREGISTRER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  si b.chemin = nul
    BD_CMD_ENREGISTRER_SOUS(nul)
    retourner
  finsi
  BD_ECRIRE(b, b.chemin)
retourner

procedure BD_CMD_ENREGISTRER_SOUS(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale c = ui.enregistrerfichier{titre = "Enregistrer la base", dossier = DOSSIER_DOCUMENTS(), nom = b.titre + ".ods", filtre = "Base Popcorn (classeur OpenDocument)|*.ods|CSV|*.csv"}
  fen:premierplan()
  si c = nul
    retourner
  finsi
  si EXTENSION(c) = ""
    c = c + ".ods"
  finsi
  BD_ECRIRE(b, c)
retourner

procedure BD_ECRIRE(b, c)
  essayer
    si EXTENSION(c) = "csv"
      locale l = {}
      locale e = {}
      pour chaque ch dans b.champs
        inserer(e, ch.nom)
      suivant
      inserer(l, joindre(e, ";"))
      pour chaque x dans b.lignes
        locale r = {}
        pour k = 1 a #b.champs
          locale t = BD_VALEUR_TEXTE(b, k, x.v[k])
          si contient(t, ";") ou contient(t, "\"") ou contient(t, car(10))
            t = "\"" + remplacertexte(t, "\"", "\"\"") + "\""
          finsi
          inserer(r, t)
        suivant
        inserer(l, joindre(r, ";"))
      suivant
      fichier.ecrire(c, joindre(l, car(13) + car(10)))
      STATUT("Exporté en CSV : " + c)
      retourner
    finsi
    BD_ECRIRE_ODS(b, c)
  capturer err
    ui.alerte("Enregistrement impossible :" + car(10) + chaine(err), "stop", "Popcorn")
    retourner
  finessayer
  b.chemin = c
  b.titre = SANS_EXTENSION(fichier.nom(c))
  b.modifie = faux
  HISTORIQUE_AJOUTER(c, "base", b.titre)
  BD_UI_ETAT()
  TITRE_FENETRE()
  STATUT("Base enregistrée : " + c)
retourner

procedure BD_CMD_IMPRIMER(ev)
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale e = nul
  si b.vue = "etat"
    e = b.etats[b.etat_courant]
  finsi
  si e = nul
    locale noms = {}
    pour chaque c dans b.champs
      si c.type <> "Note" et #noms < 7
        inserer(noms, c.nom)
      finsi
    suivant
    e = {nom = b.titre, champs = noms, tous = faux}
  finsi
  locale c = fichier.joindre(fichier.dossiertemp(), "popcorn-base-" + b.titre + ".pdf")
  pub.pdf(c, BD_ETAT_MARKDOWN(b, e))
  OUVRIR_EXTERNE(c)
  STATUT("PDF d'impression prêt : " + c)
retourner

procedure BD_CMD_VERS_TABLEUR(ev)
  && copie des enregistrements affichés dans un nouveau classeur
  BD_SYNCHRONISER()
  locale b = BDS.base
  locale cl = TB_NOUVEAU(b.titre)
  locale f = cl.feuilles[1]
  pour k = 1 a #b.champs
    f.cel[CLE(1, k)] = {val = b.champs[k].nom, fmt = {G = vrai}}
    f.larg[k] = b.champs[k].largeur ou 120
  suivant
  locale r = 2
  pour chaque i dans BD_INDICES_VISIBLES(b)
    pour k = 1 a #b.champs
      locale t = BD_VALEUR_TEXTE(b, k, b.lignes[i].v[k])
      si t <> ""
        TB_ECRIRE(f, r, k, t)
      finsi
    suivant
    r += 1
  suivant
  OUVRIR_ESPACE("tableur")
  TB_OUVRIR_CLASSEUR(cl)
retourner

&& ------------------------------------------------------------------ modèles (données fictives)

fonction BD_MODELE(nom)
  locale b = nul
  faire cas
  cas nom = "Carnet d'adresses"
    b = BD_NOUVELLE_BASE("Carnet d'adresses", {{"Prénom", "Texte", 110}, {"Nom", "Texte", 120}, {"Adresse", "Texte", 190}, {"Code postal", "Texte", 90}, {"Ville", "Texte", 120}, ;
            {"Téléphone", "Texte", 120}, {"Courriel", "Texte", 210}, {"Catégorie", "Choix", 110, {"Famille", "Amis", "Travail", "Voisins"}}, {"Anniversaire", "Date", 110}, {"Notes", "Note", 200}})
    BD_AJ(b, {"Camille", "Martin", "12 rue des Lilas", "69003", "Lyon", "04 00 00 00 01", "camille.martin@exemple.fr", "Amis", "14/03/1988", ""})
    BD_AJ(b, {"Hugo", "Bernard", "3 place du Marché", "33000", "Bordeaux", "05 00 00 00 02", "hugo.bernard@exemple.fr", "Travail", "02/07/1979", "Collègue du service achats"})
    BD_AJ(b, {"Léa", "Petit", "8 allée des Tilleuls", "44000", "Nantes", "02 00 00 00 03", "lea.petit@exemple.fr", "Famille", "21/11/1995", ""})
    BD_AJ(b, {"Nathan", "Robert", "27 avenue Fictive", "13002", "Marseille", "04 00 00 00 04", "nathan.robert@exemple.fr", "Voisins", "30/01/1985", ""})
    BD_AJ(b, {"Inès", "Richard", "5 impasse des Rosiers", "59000", "Lille", "03 00 00 00 05", "ines.richard@exemple.fr", "Amis", "09/09/1992", "Végétarienne"})
    BD_AJ(b, {"Lucas", "Durand", "41 boulevard Imaginaire", "75011", "Paris", "01 00 00 00 06", "lucas.durand@exemple.fr", "Travail", "17/05/1983", ""})
    BD_AJ(b, {"Chloé", "Dubois", "2 chemin du Moulin", "67000", "Strasbourg", "03 00 00 00 07", "chloe.dubois@exemple.fr", "Famille", "25/12/2001", ""})
    BD_AJ(b, {"Louis", "Moreau", "16 quai des Brumes", "76600", "Le Havre", "02 00 00 00 08", "louis.moreau@exemple.fr", "Amis", "11/08/1990", ""})
    inserer(b.filtres, {nom = "Famille et amis", criteres = {{champ = "Catégorie", op = "est égal à", valeur = "Famille", lien = "ET"}, {champ = "Catégorie", op = "est égal à", valeur = "Amis", lien = "OU"}}})
    inserer(b.etats, {nom = "Contacts par catégorie", champs = {"Prénom", "Nom", "Ville", "Téléphone"}, tri = "Nom", groupe = "Catégorie", total = "(aucun)", calcul = "Nombre", tous = vrai})
  cas nom = "Inventaire du domicile"
    b = BD_NOUVELLE_BASE("Inventaire du domicile", {{"N°", "Numéro auto", 50}, {"Objet", "Texte", 200}, {"Pièce", "Choix", 110, {"Salon", "Cuisine", "Chambre", "Bureau", "Garage"}}, ;
            {"Marque", "Texte", 110}, {"Date d'achat", "Date", 110}, {"Valeur", "Monétaire", 100}, {"Garantie", "Oui/Non", 80}, {"Notes", "Note", 180}})
    BD_AJ(b, {nul, "Téléviseur", "Salon", "Marque A", "12/11/2023", "649", "Oui", ""})
    BD_AJ(b, {nul, "Canapé trois places", "Salon", "Marque B", "03/04/2021", "1190", "Non", ""})
    BD_AJ(b, {nul, "Réfrigérateur", "Cuisine", "Marque C", "28/06/2022", "799", "Oui", ""})
    BD_AJ(b, {nul, "Lave-vaisselle", "Cuisine", "Marque D", "15/01/2024", "520", "Oui", ""})
    BD_AJ(b, {nul, "Ordinateur portable", "Bureau", "Marque E", "02/09/2024", "1099", "Oui", "Facture dans le classeur bleu"})
    BD_AJ(b, {nul, "Vélo", "Garage", "Marque F", "20/05/2020", "450", "Non", ""})
    BD_AJ(b, {nul, "Lit et sommier", "Chambre", "Marque G", "11/10/2019", "830", "Non", ""})
    inserer(b.etats, {nom = "Valeur par pièce", champs = {"Objet", "Marque", "Date d'achat", "Valeur"}, tri = "Objet", groupe = "Pièce", total = "Valeur", calcul = "Somme", tous = vrai})
  cas nom = "Collection"
    b = BD_NOUVELLE_BASE("Collection", {{"Titre", "Texte", 220}, {"Auteur / artiste", "Texte", 160}, {"Support", "Choix", 90, {"Livre", "Disque", "Film", "BD"}}, ;
            {"Année", "Nombre", 70}, {"Genre", "Texte", 110}, {"Prêté à", "Texte", 110}, {"Note /5", "Nombre", 70}})
    BD_AJ(b, {"Le Jardin des brumes", "A. Imaginaire", "Livre", "2011", "Roman", "", "4"})
    BD_AJ(b, {"Nocturnes fictives", "Quatuor Exemple", "Disque", "2018", "Classique", "Hugo", "5"})
    BD_AJ(b, {"La Ville de verre", "R. Fictif", "Film", "2005", "Science-fiction", "", "3"})
    BD_AJ(b, {"Les Voyages de Pim", "C. Dessin", "BD", "2016", "Aventure", "", "4"})
    BD_AJ(b, {"Cartes du ciel", "M. Astre", "Livre", "2020", "Essai", "Léa", "5"})
    inserer(b.etats, {nom = "Collection par support", champs = {"Titre", "Auteur / artiste", "Année", "Note /5"}, tri = "Titre", groupe = "Support", total = "Note /5", calcul = "Moyenne", tous = vrai})
  cas nom = "Recettes"
    b = BD_NOUVELLE_BASE("Recettes", {{"Recette", "Texte", 200}, {"Catégorie", "Choix", 110, {"Entrée", "Plat", "Dessert", "Boisson"}}, {"Personnes", "Nombre", 80}, ;
            {"Préparation (min)", "Nombre", 120}, {"Végétarien", "Oui/Non", 90}, {"Ingrédients", "Note", 220}, {"Étapes", "Note", 240}})
    BD_AJ(b, {"Soupe de potiron", "Entrée", "4", "40", "Oui", "potiron, oignon, bouillon, crème", "Cuire, mixer, servir chaud."})
    BD_AJ(b, {"Gratin dauphinois", "Plat", "6", "75", "Oui", "pommes de terre, lait, crème, ail", "Trancher, napper, cuire 1 h."})
    BD_AJ(b, {"Tarte aux pommes", "Dessert", "8", "60", "Oui", "pâte, pommes, sucre, beurre", "Garnir, cuire 35 min."})
    BD_AJ(b, {"Citronnade", "Boisson", "4", "10", "Oui", "citrons, eau, sucre, menthe", "Presser, mélanger, rafraîchir."})
  autrement
    retourner nul
  fincas
  b.modifie = vrai
retourner b

procedure BD_AJ(b, valeurs)
  locale l = {id = b.prochain, v = {}, marque = faux}
  b.prochain += 1
  pour k = 1 a #b.champs
    si b.champs[k].type = "Numéro auto"
      l.v[k] = l.id
    sinonsi valeurs[k] <> nul
      l.v[k] = BD_VALEUR_DEPUIS(b, k, valeurs[k])
    finsi
  suivant
  inserer(b.lignes, l)
retourner

&& ------------------------------------------------------------------ commandes

procedure BD_COMMANDES()
  locale T = "base"
  COMMANDE("bd.nouvelle", "Fichier", "Nouvelle base de données…", T, "", @BD_CMD_NOUVELLE)
  COMMANDE("bd.ouvrir", "Fichier", "Ouvrir…", T, "Cmd+O", @CMD_OUVRIR)
  COMMANDE("bd.enr", "Fichier", "Enregistrer", T, "Cmd+S", @BD_CMD_ENREGISTRER)
  COMMANDE("bd.enrsous", "Fichier", "Enregistrer sous… (ODS, CSV)", T, "", @BD_CMD_ENREGISTRER_SOUS)
  COMMANDE("bd.imprimer", "Fichier", "Imprimer…", T, "Cmd+P", @BD_CMD_IMPRIMER)
  COMMANDE("bd.tableur", "Fichier", "Copier vers le tableur", T, "", @BD_CMD_VERS_TABLEUR)
  COMMANDE("bd.liste", "Affichage", "Liste", T, "Maj+F9", @BD_VUE_LISTE)
  COMMANDE("bd.form", "Affichage", "Formulaire", T, "F9", @BD_VUE_FORMULAIRE)
  COMMANDE("bd.etat", "Affichage", "État", T, "", @BD_VUE_ETAT)
  COMMANDE("bd.struct", "Affichage", "Champs (structure)", T, "", @BD_VUE_STRUCTURE)
  COMMANDE("bd.ajouter", "Enregistrement", "Nouvel enregistrement", T, "Cmd+Entrée", @BD_CMD_AJOUTER)
  COMMANDE("bd.supprimer", "Enregistrement", "Supprimer l'enregistrement", T, "", @BD_CMD_SUPPRIMER)
  COMMANDE("bd.marquer", "Enregistrement", "Marquer / démarquer", T, "", @BD_CMD_MARQUER)
  COMMANDE("bd.marques", "Enregistrement", "Afficher les enregistrements marqués", T, "", @BD_CMD_MARQUES_SEULES)
  COMMANDE("bd.tout", "Enregistrement", "Tout afficher", T, "", @BD_CMD_TOUT_AFFICHER)
  COMMANDE("-", "Enregistrement", "-", T, "", nul)
  COMMANDE("bd.premier", "Enregistrement", "Premier", T, "", @BD_NAV_PREMIER)
  COMMANDE("bd.prec", "Enregistrement", "Précédent", T, "", @BD_NAV_PRECEDENT)
  COMMANDE("bd.suiv", "Enregistrement", "Suivant", T, "", @BD_NAV_SUIVANT)
  COMMANDE("bd.dernier", "Enregistrement", "Dernier", T, "", @BD_NAV_DERNIER)
  COMMANDE("bd.champ", "Enregistrement", "Ajouter un champ…", T, "", @BD_CHAMP_AJOUTER)
  COMMANDE("bd.trier", "Outils", "Trier les enregistrements…", T, "", @BD_CMD_TRIER)
  COMMANDE("bd.filtres", "Outils", "Filtres…", T, "", @BD_CMD_FILTRE)
  COMMANDE("bd.nvfiltre", "Outils", "Nouveau filtre…", T, "", @BD_FILTRE_EDITER)
  COMMANDE("bd.nvetat", "Outils", "Nouvel état…", T, "", @BD_ETAT_NOUVEAU)
  COMMANDE("bd.etiquettes", "Outils", "Étiquettes à partir de la base…", T, "", @TX_CMD_ETIQUETTES)
  COMMANDE("bd.fusion", "Outils", "Publipostage : fusionner un document de texte…", T, "", @TX_CMD_FUSION_PDF)
retourner

fonction BD_CHOIX_COMBO(c)
  locale l = {""}
  pour chaque x dans c.choix ou {}
    inserer(l, x)
  suivant
retourner l
