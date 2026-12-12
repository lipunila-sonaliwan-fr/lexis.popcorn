&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Calendrier : vues Jour, Semaine et Mois, rendez-vous (journée entière ou horaires),
&& lieux, catégories colorées, répétitions (quotidienne, hebdomadaire, mensuelle, annuelle, avec fin),
&& rappels, anniversaires du carnet d'adresses, jours fériés français, recherche, impression PDF.
&& Stockage natif au format iCalendar (RFC 5545) : ~/Popcorn/calendrier.ics ; import et export .ics.

fonction CL_CATEGORIES()
retourner {{nom = "Rendez-vous", coul = "#2E75B6"}, {nom = "Travail", coul = "#7030A0"}, {nom = "Famille", coul = "#C55A11"}, ;
           {nom = "Loisirs", coul = "#70AD47"}, {nom = "Santé", coul = "#C00000"}, {nom = "Anniversaire", coul = "#D4A017"}, ;
           {nom = "Jour férié", coul = "#6B7280"}, {nom = "Autre", coul = "#00A3A3"}}

fonction CL_COULEUR(cat)
  pour chaque c dans CL_CATEGORIES()
    si c.nom = cat
      retourner c.coul
    finsi
  suivant
retourner "#2E75B6"

fonction CL_FICHIER()
retourner fichier.joindre(DOSSIER_ETABLI(), "calendrier.ics")

&& ------------------------------------------------------------------ construction

procedure CL_CONSTRUIRE(page)
  locale ruban = page:ajouter(ui.rangee())
  ruban.ancrage = "haut"
  ruban.marge = 3
  ruban.espacement = 2
  ICONE(ruban, "plus", "Nouveau", "Nouveau rendez-vous (Cmd+N)", @CL_CMD_NOUVEAU)
  ICONE(ruban, "imprimer", "Imprimer", "Imprimer la vue (PDF)", @CL_CMD_IMPRIMER)
  SEPARE(ruban)
  OUTIL(ruban, "◀", @CL_PRECEDENT, "Période précédente (Page préc.)")
  OUTIL(ruban, "Aujourd'hui", @CL_AUJOURDHUI, "Revenir à aujourd'hui (T)")
  OUTIL(ruban, "▶", @CL_SUIVANT, "Période suivante (Page suiv.)")
  SEPARE(ruban)
  CLW.bvue = {}
  CLW.bvue.JOUR = OUTIL(ruban, "Jour", @CL_VUE_JOUR, "Vue Jour (1)")
  CLW.bvue.SEMAINE = OUTIL(ruban, "Semaine", @CL_VUE_SEMAINE, "Vue Semaine (2)")
  CLW.bvue.MOIS = OUTIL(ruban, "Mois", @CL_VUE_MOIS, "Vue Mois (3)")
  SEPARE(ruban)
  CLW.periode = ruban:ajouter(ui.etiquette(""))
  CLW.periode.couleur = "#A5B4FC"
  locale ressort = ruban:ajouter(ui.etiquette(""))
  ressort.poids = 1
  CLW.recherche = ruban:ajouter(ui.saisie{indication = "Rechercher un rendez-vous…"})
  CLW.recherche.largeurfixe = 240
  CLW.recherche.surtouchebas = @CL_RECHERCHE_TOUCHE
  && panneau latéral : prochains rendez-vous, catégories
  locale sep = page:ajouter(ui.separateur{vertical = vrai, position = 0.22})
  sep.ancrage = "centre"
  locale gauche_ = sep:ajouter(ui.colonne())
  gauche_.marge = 6
  gauche_.espacement = 4
  locale t1 = gauche_:ajouter(ui.etiquette("Prochains rendez-vous"))
  t1.couleur = "#A5B4FC"
  CLW.prochains = gauche_:ajouter(ui.liste())
  CLW.prochains.poids = 1
  CLW.prochains.surdoubleclic = @CL_PROCHAIN_OUVRIR
  locale t2 = gauche_:ajouter(ui.etiquette("Catégories"))
  t2.couleur = "#A5B4FC"
  CLW.legende = gauche_:ajouter(ui.markdown(""))
  CLW.legende.hauteurfixe = 190
  && clavier = vrai : la toile prend le focus au clic et reçoit les touches (navigation)
  CLW.toile = sep:ajouter(ui.toile{mode = "lecture", clavier = vrai})
  CLW.toile.surboutonbas = @CL_CLIC
  CLW.toile.surdoubleclic = @CL_DOUBLECLIC
  CLW.toile.surmolette = @CL_MOLETTE
  CLW.toile.surredimension = @CL_REDIM
  CLW.toile.surtouchebas = @CL_TOUCHE
  CLD.vue = REG.vue_calendrier ou "mois"
  CLD.jour = AUJOURDHUI()
  CLD.heure0 = 7
  CLD.evenements = {}
  CLD.notifies = {}
retourner

procedure CL_REDIM(ev)
  si APP.espace = "calendrier"
    CL_AFFICHER()
  finsi
retourner

&& ------------------------------------------------------------------ données

procedure CL_CHARGER()
  CLD.evenements = {}
  si fichier.existe(CL_FICHIER())
    essayer
      CLD.evenements = ICS_LIRE(fichier.lire(CL_FICHIER()))
    capturer e
      STATUT("Calendrier illisible : " + chaine(e))
    finessayer
  sinon
    CL_DEMO()
  finsi
retourner

procedure CL_ENREGISTRER()
  essayer
    fichier.ecrire(CL_FICHIER(), ICS_ECRIRE(CLD.evenements))
  capturer e
    STATUT("Calendrier non enregistré : " + chaine(e))
  finessayer
retourner

procedure CL_DEMO()
  && quelques rendez-vous fictifs autour d'aujourd'hui, pour la découverte
  locale a = AUJOURDHUI()
  locale lundi = a - JOUR_SEMAINE(a)
  CL_AJOUTER_EVENEMENT({titre = "Réunion d'équipe", date = ISO_DATE(lundi), debut = 9 * 60 + 30, fin = 10 * 60 + 30, lieu = "Salle Horizon", categorie = "Travail", repetition = {freq = "semaine", intervalle = 1}, rappel = 15}, vrai)
  CL_AJOUTER_EVENEMENT({titre = "Dentiste", date = ISO_DATE(a + 2), debut = 17 * 60, fin = 17 * 60 + 45, lieu = "Cabinet du Dr Exemple", categorie = "Santé", rappel = 60}, vrai)
  CL_AJOUTER_EVENEMENT({titre = "Cours de piano", date = ISO_DATE(lundi + 2), debut = 18 * 60 + 30, fin = 19 * 60 + 30, categorie = "Loisirs", repetition = {freq = "semaine", intervalle = 1}}, vrai)
  CL_AJOUTER_EVENEMENT({titre = "Déjeuner avec Camille", date = ISO_DATE(a + 4), debut = 12 * 60 + 15, fin = 13 * 60 + 30, lieu = "Bistrot fictif", categorie = "Rendez-vous"}, vrai)
  CL_AJOUTER_EVENEMENT({titre = "Week-end à la mer", date = ISO_DATE(lundi + 12), journee = vrai, duree = 2, categorie = "Famille"}, vrai)
  CL_AJOUTER_EVENEMENT({titre = "Payer le loyer", date = ISO_DATE(a - CIVIL(a).j + 5), journee = vrai, categorie = "Autre", repetition = {freq = "mois", intervalle = 1}}, vrai)
retourner

procedure CL_AJOUTER_EVENEMENT(e, sans_enregistrer)
  e.id = e.id ou (uuid() + "@etabli")
  e.categorie = e.categorie ou "Rendez-vous"
  si e.journee = nul
    e.journee = e.debut = nul
  finsi
  inserer(CLD.evenements, e)
  si non sans_enregistrer
    CL_ENREGISTRER()
    si APP.espace = "calendrier"
      CL_AFFICHER()
    finsi
  finsi
retourner

fonction CL_OCCURRENCES(e, j1, j2)
  && jours (nombres) où l'événement e a lieu entre j1 et j2 compris
  locale d0 = LIRE_DATE(e.date)
  locale r = {}
  si d0 = nul
    retourner r
  finsi
  locale duree = max(1, e.duree ou 1)
  locale rep = e.repetition
  si rep = nul ou rep.freq = nul
    si d0 + duree - 1 >= j1 et d0 <= j2
      inserer(r, d0)
    finsi
    retourner r
  finsi
  locale fin_ = j2
  si rep.jusqua <> nul
    locale u = LIRE_DATE(rep.jusqua)
    si u <> nul
      fin_ = min(fin_, u)
    finsi
  finsi
  locale n = max(1, rep.intervalle ou 1)
  locale compte = 0
  locale c0 = CIVIL(d0)
  locale k = 0
  tantque k < 5000
    locale d = nul
    faire cas
    cas rep.freq = "jour"
      d = d0 + k * n
    cas rep.freq = "semaine"
      d = d0 + 7 * k * n
    cas rep.freq = "mois"
      locale m = c0.m - 1 + k * n
      locale a = c0.a + plancher(m / 12)
      m = m % 12 + 1
      si c0.j <= JOURS_DANS_MOIS(a, m)
        d = JOURS(a, m, c0.j)
      finsi
    cas rep.freq = "annee"
      si non (c0.m = 2 et c0.j = 29) ou JOURS_DANS_MOIS(c0.a + k * n, 2) = 29
        d = JOURS(c0.a + k * n, c0.m, c0.j)
      finsi
    fincas
    si d <> nul
      si d > fin_
        sortir
      finsi
      compte += 1
      si rep.nombre <> nul et compte > rep.nombre
        sortir
      finsi
      si d + duree - 1 >= j1 et non contient(e.exceptions ou {}, ISO_DATE(d))
        inserer(r, d)
      finsi
    finsi
    k += 1
  fintantque
retourner r

fonction CL_EVENEMENTS_ENTRE(j1, j2)
  && occurrences triées : {jour, debut, fin, journee, titre, lieu, categorie, ev}
  locale r = {}
  pour chaque e dans CLD.evenements ou {}
    pour chaque d dans CL_OCCURRENCES(e, j1, j2)
      pour k = 0 a max(1, e.duree ou 1) - 1
        si d + k >= j1 et d + k <= j2
          inserer(r, {jour = d + k, debut = e.debut ou 0, fin = e.fin ou e.debut ou 0, journee = e.journee, titre = e.titre, lieu = e.lieu, categorie = e.categorie, ev = e, origine = d})
        finsi
      suivant
    suivant
  suivant
  && jours fériés
  si REG.feries <> faux
    pour a = CIVIL(j1).a a CIVIL(j2).a
      pour chaque f dans FERIES(a)
        si f.jour >= j1 et f.jour <= j2
          inserer(r, {jour = f.jour, journee = vrai, debut = 0, fin = 0, titre = f.nom, categorie = "Jour férié"})
        finsi
      suivant
    suivant
  finsi
  && anniversaires du carnet d'adresses ouvert (champ « Anniversaire »)
  locale b = nul
  si BDS <> nul
    b = BDS.base
  finsi
  si b <> nul
    locale ka = BD_INDEX_CHAMP(b, "Anniversaire")
    locale kp = BD_INDEX_CHAMP(b, "Prénom")
    locale kn = BD_INDEX_CHAMP(b, "Nom")
    si ka > 0
      pour chaque l dans b.lignes
        locale d = l.v[ka]
        si type(d) = "nombre"
          locale c = CIVIL(d)
          pour a = CIVIL(j1).a a CIVIL(j2).a
            si c.j <= JOURS_DANS_MOIS(a, c.m)
              locale jj = JOURS(a, c.m, c.j)
              si jj >= j1 et jj <= j2
                locale nom = joindre({sisinon(kp > 0, chaine(l.v[kp] ou ""), ""), sisinon(kn > 0, chaine(l.v[kn] ou ""), "")}, " ")
                inserer(r, {jour = jj, journee = vrai, debut = 0, fin = 0, titre = rogner(nom) + " (" + (a - c.a) + " ans)", categorie = "Anniversaire"})
              finsi
            finsi
          suivant
        finsi
      suivant
    finsi
  finsi
  trier(r, @CL_TRI_OCC)
retourner r

fonction CL_TRI_OCC(a, b)
  si a.jour <> b.jour
    retourner a.jour < b.jour
  finsi
  si a.journee <> b.journee
    retourner a.journee = vrai
  finsi
  si a.debut <> b.debut
    retourner a.debut < b.debut
  finsi
retourner a.titre < b.titre

&& ------------------------------------------------------------------ affichage

procedure CL_AFFICHER()
  si CLW.toile = nul
    retourner
  finsi
  locale w = CLW.toile.largeur, h = CLW.toile.hauteur
  si w = nul ou w < 50
    w = 1000
    h = 640
  finsi
  si CLD.dim_w <> w ou CLD.dim_h <> h
    CLW.toile:dimensions(w, h)
    CLD.dim_w = w
    CLD.dim_h = h
  finsi
  pour chaque k, b dans CLW.bvue
    b.couleur = sisinon(minuscule(k) = CLD.vue, "#A5B4FC", "#94A3B8")
  suivant
  CLD.zones = {}
  locale svg = ""
  faire cas
  cas CLD.vue = "jour"
    svg = CL_SVG_JOURS(w, h, CLD.jour, 1)
  cas CLD.vue = "semaine"
    svg = CL_SVG_JOURS(w, h, CLD.jour - JOUR_SEMAINE(CLD.jour), 7)
  autrement
    svg = CL_SVG_MOIS(w, h)
  fincas
  CLW.toile:chargersvg(svg)
  CL_LATERAL()
  REG.vue_calendrier = CLD.vue
retourner

fonction CL_THEME()
  si REG.sombre
    retourner {fond = "#1E222A", case_ = "#262B35", autre = "#20242C", ligne = "#3A404C", texte = "#E5E7EB", faible = "#8B93A1", auj = "#3B4A6B", sel = "#A5B4FC", we = "#232831"}
  finsi
retourner {fond = "#FFFFFF", case_ = "#FFFFFF", autre = "#F5F6F8", ligne = "#DADDE3", texte = "#1F2937", faible = "#9CA3AF", auj = "#DBEAFE", sel = "#2563EB", we = "#F8F9FB"}

fonction CL_SVG_MOIS(w, h)
  locale TH = CL_THEME()
  locale c = CIVIL(CLD.jour)
  locale premier = JOURS(c.a, c.m, 1)
  locale debut = premier - JOUR_SEMAINE(premier)
  locale auj = AUJOURDHUI()
  CLW.periode.valeur = NOMS_MOIS()[c.m] + " " + c.a
  locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + w + "' height='" + h + "' viewBox='0 0 " + w + " " + h + "'><rect width='" + w + "' height='" + h + "' fill='" + TH.fond + "'/>"}
  locale hh = 26
  locale cw = w / 7
  locale ch = (h - hh) / 6
  pour i = 0 a 6
    inserer(l, "<text x='" + F2(i * cw + cw / 2) + "' y='18' font-family='Poppins' font-size='12' text-anchor='middle' fill='" + TH.faible + "'>" + NOMS_JOURS()[i + 1] + "</text>")
  suivant
  locale occs = CL_EVENEMENTS_ENTRE(debut, debut + 41)
  locale par_jour = {}
  pour chaque o dans occs
    si par_jour[o.jour] = nul
      par_jour[o.jour] = {}
    finsi
    inserer(par_jour[o.jour], o)
  suivant
  pour k = 0 a 41
    locale j = debut + k
    locale x = (k % 7) * cw, y = hh + entier(k / 7) * ch
    locale cj = CIVIL(j)
    locale fond = sisinon(cj.m <> c.m, TH.autre, sisinon(k % 7 >= 5, TH.we, TH.case_))
    si j = auj
      fond = TH.auj
    finsi
    inserer(l, "<rect x='" + F2(x) + "' y='" + F2(y) + "' width='" + F2(cw) + "' height='" + F2(ch) + "' fill='" + fond + "' stroke='" + TH.ligne + "' stroke-width='0.8'/>")
    si j = CLD.jour
      inserer(l, "<rect x='" + F2(x + 1.5) + "' y='" + F2(y + 1.5) + "' width='" + F2(cw - 3) + "' height='" + F2(ch - 3) + "' fill='none' stroke='" + TH.sel + "' stroke-width='2'/>")
    finsi
    inserer(l, "<text x='" + F2(x + cw - 8) + "' y='" + F2(y + 18) + "' font-family='Poppins' font-size='13' font-weight='" + sisinon(j = auj, "bold", "normal") + "' text-anchor='end' fill='" + sisinon(cj.m <> c.m, TH.faible, TH.texte) + "'>" + cj.j + sisinon(cj.j = 1, " " + gauche(NOMS_MOIS()[cj.m], 3) + ".", "") + "</text>")
    inserer(CLD.zones, {x = x, y = y, w = cw, h = ch, genre = "jour", jour = j})
    locale lst = par_jour[j] ou {}
    locale max_ = max(1, entier((ch - 26) / 17))
    pour n = 1 a min(#lst, max_)
      locale o = lst[n]
      locale yy = y + 24 + (n - 1) * 17
      si n = max_ et #lst > max_
        inserer(l, "<text x='" + F2(x + 6) + "' y='" + F2(yy + 12) + "' font-family='Poppins' font-size='11' fill='" + TH.faible + "'>+ " + (#lst - max_ + 1) + " autres</text>")
      sinon
        locale coul = CL_COULEUR(o.categorie)
        locale t = sisinon(o.journee, "", HHMM(o.debut) + " ") + o.titre
        locale maxc = max(3, entier((cw - 14) / 6.2))
        si #t > maxc
          t = gauche(t, maxc - 1) + "…"
        finsi
        si o.journee
          inserer(l, "<rect x='" + F2(x + 3) + "' y='" + F2(yy) + "' width='" + F2(cw - 6) + "' height='15' rx='3' fill='" + coul + "'/>")
          inserer(l, "<text x='" + F2(x + 7) + "' y='" + F2(yy + 11.5) + "' font-family='Poppins' font-size='11' fill='#FFFFFF'>" + XESC(t) + "</text>")
        sinon
          inserer(l, "<circle cx='" + F2(x + 9) + "' cy='" + F2(yy + 7.5) + "' r='3.5' fill='" + coul + "'/>")
          inserer(l, "<text x='" + F2(x + 16) + "' y='" + F2(yy + 11.5) + "' font-family='Poppins' font-size='11' fill='" + TH.texte + "'>" + XESC(t) + "</text>")
        finsi
        si o.ev <> nul
          inserer(CLD.zones, {x = x + 3, y = yy, w = cw - 6, h = 15, genre = "ev", jour = j, occ = o})
        finsi
      finsi
    suivant
  suivant
  inserer(l, "</svg>")
retourner joindre(l, "")

fonction CL_SVG_JOURS(w, h, debut, n)
  && vue Jour (n = 1) ou Semaine (n = 7) : bandeau des journées entières puis grille horaire
  locale TH = CL_THEME()
  locale auj = AUJOURDHUI()
  locale c1 = CIVIL(debut)
  locale c2 = CIVIL(debut + n - 1)
  si n = 1
    CLW.periode.valeur = DATE_LONGUE(debut)
  sinon
    CLW.periode.valeur = "Semaine du " + c1.j + " " + NOMS_MOIS()[c1.m] + " au " + c2.j + " " + NOMS_MOIS()[c2.m] + " " + c2.a
  finsi
  locale l = {"<svg xmlns='http://www.w3.org/2000/svg' width='" + w + "' height='" + h + "' viewBox='0 0 " + w + " " + h + "'><rect width='" + w + "' height='" + h + "' fill='" + TH.fond + "'/>"}
  locale gx = 56
  locale cw = (w - gx) / n
  locale occs = CL_EVENEMENTS_ENTRE(debut, debut + n - 1)
  && bandeau : journées entières
  locale nb_journees = 0
  pour d = 0 a n - 1
    locale k = 0
    pour chaque o dans occs
      si o.jour = debut + d et o.journee
        k += 1
      finsi
    suivant
    nb_journees = max(nb_journees, k)
  suivant
  locale hb = 34 + max(1, nb_journees) * 18 + 4
  pour d = 0 a n - 1
    locale j = debut + d
    locale x = gx + d * cw
    locale cj = CIVIL(j)
    inserer(l, "<rect x='" + F2(x) + "' y='0' width='" + F2(cw) + "' height='" + F2(hb) + "' fill='" + sisinon(j = auj, TH.auj, TH.autre) + "' stroke='" + TH.ligne + "' stroke-width='0.8'/>")
    inserer(l, "<text x='" + F2(x + cw / 2) + "' y='20' font-family='Poppins' font-size='13' font-weight='" + sisinon(j = auj, "bold", "normal") + "' text-anchor='middle' fill='" + TH.texte + "'>" + gauche(NOMS_JOURS()[JOUR_SEMAINE(j) + 1], sisinon(n = 1, 20, 3)) + ". " + cj.j + sisinon(n = 1, " " + NOMS_MOIS()[cj.m], "") + "</text>")
    inserer(CLD.zones, {x = x, y = 0, w = cw, h = hb, genre = "jour", jour = j})
    locale k = 0
    pour chaque o dans occs
      si o.jour = j et o.journee
        locale yy = 30 + k * 18
        inserer(l, "<rect x='" + F2(x + 3) + "' y='" + F2(yy) + "' width='" + F2(cw - 6) + "' height='16' rx='3' fill='" + CL_COULEUR(o.categorie) + "'/>")
        locale t = o.titre
        locale maxc = max(3, entier((cw - 14) / 6.2))
        si #t > maxc
          t = gauche(t, maxc - 1) + "…"
        finsi
        inserer(l, "<text x='" + F2(x + 7) + "' y='" + F2(yy + 12) + "' font-family='Poppins' font-size='11' fill='#FFFFFF'>" + XESC(t) + "</text>")
        si o.ev <> nul
          inserer(CLD.zones, {x = x + 3, y = yy, w = cw - 6, h = 16, genre = "ev", jour = j, occ = o})
        finsi
        k += 1
      finsi
    suivant
  suivant
  && grille horaire
  locale ph = 42
  locale h0 = CLD.heure0
  locale nh = entier((h - hb) / ph) + 1
  pour i = 0 a nh
    locale hr = h0 + i
    si hr <= 24
      locale y = hb + i * ph
      inserer(l, "<line x1='" + gx + "' y1='" + F2(y) + "' x2='" + w + "' y2='" + F2(y) + "' stroke='" + TH.ligne + "' stroke-width='0.8'/>")
      inserer(l, "<line x1='" + gx + "' y1='" + F2(y + ph / 2) + "' x2='" + w + "' y2='" + F2(y + ph / 2) + "' stroke='" + TH.ligne + "' stroke-width='0.4' stroke-dasharray='3 3'/>")
      si hr < 24
        inserer(l, "<text x='" + (gx - 6) + "' y='" + F2(y + 13) + "' font-family='Poppins' font-size='11' text-anchor='end' fill='" + TH.faible + "'>" + Z2(hr) + ":00</text>")
      finsi
    finsi
  suivant
  pour d = 0 a n - 1
    locale x = gx + d * cw
    inserer(l, "<line x1='" + F2(x) + "' y1='" + F2(hb) + "' x2='" + F2(x) + "' y2='" + h + "' stroke='" + TH.ligne + "' stroke-width='0.8'/>")
    pour i = 0 a nh
      locale hr = h0 + i
      si hr < 24
        inserer(CLD.zones, {x = x, y = hb + i * ph, w = cw, h = ph, genre = "creneau", jour = debut + d, heure = hr})
      finsi
    suivant
  suivant
  && rendez-vous horaires (chevauchements côte à côte)
  pour d = 0 a n - 1
    locale j = debut + d
    locale x = gx + d * cw
    locale lst = {}
    pour chaque o dans occs
      si o.jour = j et non o.journee
        inserer(lst, o)
      finsi
    suivant
    locale colonnes = {}
    pour chaque o dans lst
      locale placee = faux
      pour ci = 1 a #colonnes
        si non placee et colonnes[ci] <= o.debut
          o.col = ci
          colonnes[ci] = max(o.fin, o.debut + 15)
          placee = vrai
        finsi
      suivant
      si non placee
        inserer(colonnes, max(o.fin, o.debut + 15))
        o.col = #colonnes
      finsi
    suivant
    locale ncols = max(1, #colonnes)
    pour chaque o dans lst
      locale y1 = hb + (o.debut / 60 - h0) * ph
      locale y2 = hb + (max(o.fin, o.debut + 20) / 60 - h0) * ph
      si y2 > hb et y1 < h
        y1 = max(y1, hb)
        locale lw = (cw - 6) / ncols
        locale xx = x + 3 + (o.col - 1) * lw
        locale coul = CL_COULEUR(o.categorie)
        inserer(l, "<rect x='" + F2(xx) + "' y='" + F2(y1 + 1) + "' width='" + F2(lw - 2) + "' height='" + F2(max(14, y2 - y1 - 2)) + "' rx='4' fill='" + coul + "' fill-opacity='0.9'/>")
        locale t = HHMM(o.debut) + " " + o.titre
        locale maxc = max(3, entier((lw - 10) / 6.2))
        si #t > maxc
          t = gauche(t, maxc - 1) + "…"
        finsi
        inserer(l, "<text x='" + F2(xx + 5) + "' y='" + F2(y1 + 14) + "' font-family='Poppins' font-size='11' font-weight='bold' fill='#FFFFFF'>" + XESC(t) + "</text>")
        si (o.lieu ou "") <> "" et y2 - y1 > 32
          inserer(l, "<text x='" + F2(xx + 5) + "' y='" + F2(y1 + 28) + "' font-family='Poppins' font-size='10' fill='#FFFFFF'>" + XESC(gauche(o.lieu, maxc)) + "</text>")
        finsi
        inserer(CLD.zones, {x = xx, y = y1, w = lw - 2, h = max(14, y2 - y1), genre = "ev", jour = j, occ = o})
      finsi
    suivant
  suivant
  && heure actuelle
  si auj >= debut et auj < debut + n
    locale m = MINUTES_MAINTENANT()
    locale y = hb + (m / 60 - h0) * ph
    si y > hb
      locale x = gx + (auj - debut) * cw
      inserer(l, "<line x1='" + F2(x) + "' y1='" + F2(y) + "' x2='" + F2(x + cw) + "' y2='" + F2(y) + "' stroke='#EF4444' stroke-width='2'/><circle cx='" + F2(x) + "' cy='" + F2(y) + "' r='4' fill='#EF4444'/>")
    finsi
  finsi
  inserer(l, "</svg>")
retourner joindre(l, "")

procedure CL_LATERAL()
  locale a = AUJOURDHUI()
  locale occs = CL_EVENEMENTS_ENTRE(a, a + 30)
  CLW.prochains:vider()
  CLD.prochains = {}
  pour chaque o dans occs
    si #CLD.prochains < 40
      locale c = CIVIL(o.jour)
      CLW.prochains:ajouter(gauche(NOMS_JOURS()[JOUR_SEMAINE(o.jour) + 1], 3) + ". " + c.j + "/" + Z2(c.m) + "  " + sisinon(o.journee, "", HHMM(o.debut) + "  ") + o.titre)
      inserer(CLD.prochains, o)
    finsi
  suivant
  locale md = {}
  pour chaque c dans CL_CATEGORIES()
    inserer(md, "- " + c.nom)
  suivant
  CLW.legende.valeur = joindre(md, car(10)) + car(10) + car(10) + "*Double-clic : nouveau rendez-vous ; clic sur un rendez-vous : le modifier.*"
retourner

&& ------------------------------------------------------------------ navigation

procedure CL_PRECEDENT(ev)
  faire cas
  cas CLD.vue = "jour"
    CLD.jour -= 1
  cas CLD.vue = "semaine"
    CLD.jour -= 7
  autrement
    locale c = CIVIL(CLD.jour)
    locale m = c.m - 1
    locale an = c.a
    si m < 1
      m = 12
      an -= 1
    finsi
    CLD.jour = JOURS(an, m, min(c.j, JOURS_DANS_MOIS(an, m)))
  fincas
  CL_AFFICHER()
retourner

procedure CL_SUIVANT(ev)
  faire cas
  cas CLD.vue = "jour"
    CLD.jour += 1
  cas CLD.vue = "semaine"
    CLD.jour += 7
  autrement
    locale c = CIVIL(CLD.jour)
    locale m = c.m + 1
    locale an = c.a
    si m > 12
      m = 1
      an += 1
    finsi
    CLD.jour = JOURS(an, m, min(c.j, JOURS_DANS_MOIS(an, m)))
  fincas
  CL_AFFICHER()
retourner

procedure CL_AUJOURDHUI(ev)
  CLD.jour = AUJOURDHUI()
  CLD.heure0 = max(0, min(15, entier(MINUTES_MAINTENANT() / 60) - 2))
  CL_AFFICHER()
retourner

procedure CL_VUE_JOUR(ev)
  CLD.vue = "jour"
  CL_AFFICHER()
retourner
procedure CL_VUE_SEMAINE(ev)
  CLD.vue = "semaine"
  CL_AFFICHER()
retourner
procedure CL_VUE_MOIS(ev)
  CLD.vue = "mois"
  CL_AFFICHER()
retourner

procedure CL_MOLETTE(ev)
  si CLD.vue = "mois"
    si (ev.dy ou 0) > 0
      CL_PRECEDENT(nul)
    sinon
      CL_SUIVANT(nul)
    finsi
    retourner
  finsi
  CLD.heure0 = BORNER(CLD.heure0 - entier(ev.dy ou 0), 0, 18)
  CL_AFFICHER()
retourner

procedure CL_TOUCHE(ev)
  && touches de la toile, lues dans l'ordre de frappe (les événements peuvent arriver dans le désordre) ;
  && le texte tapé est ignoré, les raccourcis Cmd remontent à la fenêtre (TOUCHE_FENETRE)
  locale fs = nul
  essayer
    fs = CLW.toile:frappes()
  capturer e
    fs = {{genre = "touche", touche = ev.touche, modificateurs = ev.modificateurs}}
  finessayer
  pour chaque f dans fs
    si f.genre = "touche" et non MODS(f).cmd
      CL_TOUCHE_UNE(f.touche)
    finsi
  suivant
retourner

procedure CL_TOUCHE_UNE(t)
  locale K = TOUCHES()
  faire cas
  cas t = K.pageh
    CL_PRECEDENT(nul)
  cas t = K.pageb
    CL_SUIVANT(nul)
  cas t = 116
    CL_AUJOURDHUI(nul)
  cas t = 49
    CL_VUE_JOUR(nul)
  cas t = 50
    CL_VUE_SEMAINE(nul)
  cas t = 51
    CL_VUE_MOIS(nul)
  cas t = K.gauche
    CLD.jour -= 1
    CL_AFFICHER()
  cas t = K.droite
    CLD.jour += 1
    CL_AFFICHER()
  cas t = K.haut
    CLD.jour -= 7
    CL_AFFICHER()
  cas t = K.bas
    CLD.jour += 7
    CL_AFFICHER()
  cas t = K.entree ou t = K.pave_entree
    CL_NOUVEAU_A(CLD.jour, nul)
  fincas
retourner

fonction CL_ZONE(ev)
  locale p = CLW.toile:versscene(ev.x, ev.y)
  locale trouve = nul
  pour chaque z dans CLD.zones ou {}
    si p.x >= z.x et p.x <= z.x + z.w et p.y >= z.y et p.y <= z.y + z.h
      && la dernière zone (au-dessus) l'emporte
      trouve = z
    finsi
  suivant
retourner trouve

procedure CL_CLIC(ev)
  CLW.toile:focus()
  locale z = CL_ZONE(ev)
  si z = nul
    retourner
  finsi
  si z.genre = "ev"
    CL_EDITER(z.occ)
    retourner
  finsi
  CLD.jour = z.jour
  CL_AFFICHER()
retourner

procedure CL_DOUBLECLIC(ev)
  locale z = CL_ZONE(ev)
  si z = nul ou z.genre = "ev"
    retourner
  finsi
  CL_NOUVEAU_A(z.jour, z.heure)
retourner

procedure CL_PROCHAIN_OUVRIR(ev)
  locale i = CLW.prochains:selection()
  si i <> nul et CLD.prochains[i] <> nul
    locale o = CLD.prochains[i]
    CLD.jour = o.jour
    CL_AFFICHER()
    si o.ev <> nul
      CL_EDITER(o)
    finsi
  finsi
retourner

&& ------------------------------------------------------------------ édition

procedure CL_CMD_NOUVEAU(ev)
  OUVRIR_ESPACE("calendrier")
  CL_NOUVEAU_A(CLD.jour, nul)
retourner

procedure CL_NOUVEAU_A(jour, heure)
  locale e = {titre = "", date = ISO_DATE(jour), debut = sisinon(heure = nul, 9 * 60, heure * 60), fin = sisinon(heure = nul, 10 * 60, heure * 60 + 60), journee = faux, categorie = "Rendez-vous"}
  CL_FORMULAIRE(e, vrai, nul)
retourner

procedure CL_EDITER(o)
  CL_FORMULAIRE(o.ev, faux, o)
retourner

fonction CL_REPETITIONS()
retourner {"Aucune", "Chaque jour", "Chaque semaine", "Toutes les deux semaines", "Chaque mois", "Chaque année"}

procedure CL_FORMULAIRE(e, nouveau, occ)
  locale noms = {}
  pour chaque c dans CL_CATEGORIES()
    si c.nom <> "Jour férié" et c.nom <> "Anniversaire"
      inserer(noms, c.nom)
    finsi
  suivant
  inserer(noms, "Anniversaire")
  locale rep = "Aucune"
  si e.repetition <> nul
    locale f = e.repetition.freq
    rep = sisinon(f = "jour", "Chaque jour", sisinon(f = "semaine", sisinon((e.repetition.intervalle ou 1) = 2, "Toutes les deux semaines", "Chaque semaine"), sisinon(f = "mois", "Chaque mois", "Chaque année")))
  finsi
  locale d = LIRE_DATE(e.date)
  locale champs = { ;
    {cle = "titre", libelle = "Titre", genre = "texte", valeur = e.titre ou ""}, ;
    {cle = "date", libelle = "Date (JJ/MM/AAAA)", genre = "texte", valeur = sisinon(d = nul, "", DATE_FR(d))}, ;
    {cle = "journee", libelle = "Journée entière", genre = "case", texte = "pas d'horaire", valeur = e.journee = vrai}, ;
    {cle = "debut", libelle = "Début (HH:MM)", genre = "texte", valeur = HHMM(e.debut ou 540)}, ;
    {cle = "fin", libelle = "Fin (HH:MM)", genre = "texte", valeur = HHMM(e.fin ou 600)}, ;
    {cle = "duree", libelle = "Nombre de jours", genre = "nombre", valeur = e.duree ou 1}, ;
    {cle = "lieu", libelle = "Lieu", genre = "texte", valeur = e.lieu ou ""}, ;
    {cle = "categorie", libelle = "Catégorie", genre = "combo", choix = noms, valeur = e.categorie ou "Rendez-vous"}, ;
    {cle = "rep", libelle = "Répétition", genre = "combo", choix = CL_REPETITIONS(), valeur = rep}, ;
    {cle = "jusqua", libelle = "Jusqu'au (facultatif)", genre = "texte", valeur = sisinon(e.repetition <> nul et e.repetition.jusqua <> nul, DATE_FR(LIRE_DATE(e.repetition.jusqua ou "") ou 0), "")}, ;
    {cle = "rappel", libelle = "Rappel", genre = "combo", choix = {"Aucun", "5 minutes avant", "15 minutes avant", "30 minutes avant", "1 heure avant", "1 jour avant"}, valeur = CL_RAPPEL_TEXTE(e.rappel)}, ;
    {cle = "notes", libelle = "Notes", genre = "multiligne", valeur = e.notes ou ""}}
  si non nouveau
    inserer(champs, {cle = "supprimer", libelle = "Supprimer", genre = "radio", choix = {"Garder", "Supprimer ce rendez-vous", "Seulement cette occurrence"}, valeur = 1})
  finsi
  FORMULAIRE(sisinon(nouveau, "Nouveau rendez-vous", "Rendez-vous — " + (e.titre ou "")), champs, @CL_FORMULAIRE_OK, 600, 640, {e = e, nouveau = nouveau, occ = occ})
retourner

fonction CL_RAPPEL_TEXTE(r)
  faire cas
  cas r = 5
    retourner "5 minutes avant"
  cas r = 15
    retourner "15 minutes avant"
  cas r = 30
    retourner "30 minutes avant"
  cas r = 60
    retourner "1 heure avant"
  cas r = 1440
    retourner "1 jour avant"
  fincas
retourner "Aucun"

procedure CL_FORMULAIRE_OK(v)
  locale ctx = v.contexte_
  locale e = ctx.e
  si v.supprimer = 2
    retirer(CLD.evenements, INDEX_DE(CLD.evenements, e))
    CL_ENREGISTRER()
    CL_AFFICHER()
    retourner
  finsi
  si v.supprimer = 3 et ctx.occ <> nul
    si e.exceptions = nul
      e.exceptions = {}
    finsi
    inserer(e.exceptions, ISO_DATE(ctx.occ.origine ou ctx.occ.jour))
    CL_ENREGISTRER()
    CL_AFFICHER()
    retourner
  finsi
  locale d = LIRE_DATE(v.date)
  si d = nul
    ui.alerte("Date invalide : " + (v.date ou ""), "attention", "Calendrier")
    retourner
  finsi
  e.titre = sisinon(rogner(v.titre ou "") = "", "(sans titre)", rogner(v.titre))
  && une occurrence modifiée garde la date d'origine de la série
  si ctx.nouveau ou e.repetition = nul
    e.date = ISO_DATE(d)
  finsi
  e.journee = v.journee
  e.debut = sisinon(v.journee, nul, LIRE_HEURE(v.debut) ou 540)
  e.fin = sisinon(v.journee, nul, LIRE_HEURE(v.fin) ou ((e.debut ou 540) + 60))
  si e.fin <> nul et e.debut <> nul et e.fin < e.debut
    e.fin = e.debut + 60
  finsi
  e.duree = BORNER(entier(v.duree ou 1), 1, 60)
  e.lieu = v.lieu
  e.categorie = v.categorie
  e.notes = v.notes
  e.rappel = {nul, 5, 15, 30, 60, 1440}[max(1, INDEX_DE({"Aucun", "5 minutes avant", "15 minutes avant", "30 minutes avant", "1 heure avant", "1 jour avant"}, v.rappel))]
  locale ir = INDEX_DE(CL_REPETITIONS(), v.rep)
  si ir <= 1
    e.repetition = nul
  sinon
    e.repetition = {freq = {nul, "jour", "semaine", "semaine", "mois", "annee"}[ir], intervalle = sisinon(ir = 4, 2, 1)}
    locale u = LIRE_DATE(v.jusqua ou "")
    si u <> nul
      e.repetition.jusqua = ISO_DATE(u)
    finsi
  finsi
  si e.categorie = "Anniversaire" et e.repetition = nul
    e.repetition = {freq = "annee", intervalle = 1}
    e.journee = vrai
  finsi
  si ctx.nouveau
    CL_AJOUTER_EVENEMENT(e)
  sinon
    CL_ENREGISTRER()
    CL_AFFICHER()
  finsi
retourner

&& ------------------------------------------------------------------ recherche, rappels

procedure CL_RECHERCHE_TOUCHE(ev)
  si ev.touche <> TOUCHES().entree
    retourner
  finsi
  locale q = minuscule(rogner(CLW.recherche.valeur ou ""))
  si q = ""
    retourner
  finsi
  locale items = {}
  pour chaque e dans CLD.evenements
    si contient(minuscule((e.titre ou "") + " " + (e.lieu ou "") + " " + (e.notes ou "")), q)
      locale d = LIRE_DATE(e.date)
      inserer(items, {libelle = e.titre, detail = sisinon(d = nul, "", DATE_LONGUE(d)) + sisinon(e.repetition <> nul, " · répété", "") + sisinon((e.lieu ou "") <> "", " · " + e.lieu, ""), valeur = e})
    finsi
  suivant
  si #items = 0
    STATUT("Aucun rendez-vous ne contient « " + q + " ».")
    retourner
  finsi
  QUICKPICK(PLURIEL(#items, "rendez-vous") + " trouvé" + sisinon(#items > 1, "s", ""), items, @CL_RECHERCHE_CHOIX)
retourner

procedure CL_RECHERCHE_CHOIX(e)
  CLD.jour = LIRE_DATE(e.date) ou CLD.jour
  CL_AFFICHER()
  CL_FORMULAIRE(e, faux, nul)
retourner

procedure CL_VERIFIER_RAPPELS()
  si REG.rappels = faux ou CLD.evenements = nul
    retourner
  finsi
  locale a = AUJOURDHUI()
  locale m = MINUTES_MAINTENANT()
  pour chaque o dans CL_EVENEMENTS_ENTRE(a, a + 1)
    si o.ev <> nul et o.ev.rappel <> nul et non o.journee
      locale t = (o.jour - a) * 1440 + o.debut
      locale cle = (o.ev.id ou "") + "|" + o.jour
      si t - o.ev.rappel <= m et t >= m et CLD.notifies[cle] = nul
        CLD.notifies[cle] = vrai
        STATUT("⏰ " + o.titre + " à " + HHMM(o.debut))
        && fenêtre de rappel non bloquante (la minuterie ne peut pas ouvrir de boîte modale)
        locale f = ui.fenetre{titre = "Rappel — Popcorn", largeur = 420, hauteur = 200, disposition = "bordure", parent = fen, sombre = REG.sombre, densite = "compacte"}
        locale m = f:ajouter(ui.markdown("## ⏰ " + o.titre + car(10) + car(10) + DATE_LONGUE(o.jour) + " à **" + HHMM(o.debut) + "**" + sisinon((o.lieu ou "") <> "", car(10) + car(10) + o.lieu, "")))
        m.ancrage = "centre"
        f:premierplan()
      finsi
    finsi
  suivant
retourner

&& ------------------------------------------------------------------ impression

procedure CL_CMD_IMPRIMER(ev)
  && la vue courante en A4 paysage, plus la liste des rendez-vous de la période
  locale W = 841.89, H = 595.28
  locale garde_sombre = REG.sombre
  REG.sombre = faux
  locale zones = CLD.zones
  locale svg = ""
  locale j1 = CLD.jour, j2 = CLD.jour
  faire cas
  cas CLD.vue = "jour"
    svg = CL_SVG_JOURS(W, H - 40, CLD.jour, 1)
  cas CLD.vue = "semaine"
    j1 = CLD.jour - JOUR_SEMAINE(CLD.jour)
    j2 = j1 + 6
    svg = CL_SVG_JOURS(W, H - 40, j1, 7)
  autrement
    locale c = CIVIL(CLD.jour)
    j1 = JOURS(c.a, c.m, 1)
    j2 = JOURS(c.a, c.m, JOURS_DANS_MOIS(c.a, c.m))
    svg = CL_SVG_MOIS(W, H - 40)
  fincas
  REG.sombre = garde_sombre
  CLD.zones = zones
  locale page = "<svg xmlns='http://www.w3.org/2000/svg' width='" + F2(W) + "' height='" + F2(H) + "' viewBox='0 0 " + F2(W) + " " + F2(H) + "'><rect width='" + F2(W) + "' height='" + F2(H) + "' fill='#FFFFFF'/>" + ;
    "<text x='20' y='26' font-family='Poppins' font-size='16' font-weight='bold' fill='#1F2937'>" + XESC(CLW.periode.valeur) + "</text><g transform='translate(0,40)'>" + ;
    svg + "</g></svg>"
  locale c = fichier.joindre(fichier.dossiertemp(), "popcorn-calendrier.pdf")
  pub.pdfsvg(c, {page}, {titre = "Calendrier — " + CLW.periode.valeur})
  OUVRIR_EXTERNE(c)
  STATUT("PDF du calendrier prêt : " + c)
  CL_AFFICHER()
retourner

procedure CL_CMD_AGENDA(ev)
  && liste imprimable des rendez-vous des 30 prochains jours
  locale a = CLD.jour
  locale md = {"# Agenda", "", "*Du " + DATE_LONGUE(a) + " au " + DATE_LONGUE(a + 30) + "*", ""}
  locale jour = nul
  pour chaque o dans CL_EVENEMENTS_ENTRE(a, a + 30)
    si o.jour <> jour
      inserer(md, "")
      inserer(md, "## " + DATE_LONGUE(o.jour))
      inserer(md, "")
      jour = o.jour
    finsi
    inserer(md, "- **" + sisinon(o.journee, "Journée", HHMM(o.debut) + "–" + HHMM(o.fin)) + "** · " + o.titre + sisinon((o.lieu ou "") <> "", " — " + o.lieu, "") + " *(" + o.categorie + ")*")
  suivant
  locale c = fichier.joindre(fichier.dossiertemp(), "popcorn-agenda.pdf")
  pub.pdf(c, joindre(md, car(10)))
  OUVRIR_EXTERNE(c)
retourner

&& ------------------------------------------------------------------ iCalendar (RFC 5545)

fonction ICS_ECHAPPER(t)
retourner remplacertexte(remplacertexte(remplacertexte(remplacertexte(t ou "", "\\", "\\\\"), ";", "\\;"), ",", "\\,"), car(10), "\\n")

fonction ICS_DESECHAPPER(t)
  locale r = {}
  locale cs = caracteres(t)
  locale i = 1
  tantque i <= #cs
    si cs[i] = "\\" et i < #cs
      locale n = cs[i + 1]
      inserer(r, sisinon(n = "n" ou n = "N", car(10), n))
      i += 2
    sinon
      inserer(r, cs[i])
      i += 1
    finsi
  fintantque
retourner joindre(r, "")

fonction ICS_PLIER(ligne)
  && lignes de 75 caractères au plus (suite précédée d'une espace)
  si #ligne <= 74
    retourner ligne
  finsi
  locale r = {gauche(ligne, 74)}
  locale reste = souschaine(ligne, 75)
  tantque #reste > 0
    inserer(r, " " + gauche(reste, 73))
    reste = souschaine(reste, 74)
  fintantque
retourner joindre(r, car(13) + car(10))

fonction ICS_DATE(iso, minutes)
  locale d = remplacertexte(iso, "-", "")
  si minutes = nul
    retourner ";VALUE=DATE:" + d
  finsi
retourner ":" + d + "T" + Z2(entier(minutes / 60)) + Z2(minutes % 60) + "00"

fonction ICS_ECRIRE(evs)
  locale l = {"BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Lexis+//Popcorn 1.0//FR", "CALSCALE:GREGORIAN", "X-WR-CALNAME:Popcorn"}
  locale stamp = remplacertexte(remplacertexte(remplacertexte(maintenant(), "-", ""), ":", ""), " ", "T")
  pour chaque e dans evs
    inserer(l, "BEGIN:VEVENT")
    inserer(l, "UID:" + (e.id ou uuid()))
    inserer(l, "DTSTAMP:" + gauche(stamp, 15))
    si e.journee
      inserer(l, "DTSTART" + ICS_DATE(e.date, nul))
      inserer(l, "DTEND" + ICS_DATE(ISO_DATE(LIRE_DATE(e.date) + max(1, e.duree ou 1)), nul))
    sinon
      inserer(l, "DTSTART" + ICS_DATE(e.date, e.debut ou 540))
      inserer(l, "DTEND" + ICS_DATE(e.date, e.fin ou ((e.debut ou 540) + 60)))
    finsi
    inserer(l, ICS_PLIER("SUMMARY:" + ICS_ECHAPPER(e.titre)))
    si (e.lieu ou "") <> ""
      inserer(l, ICS_PLIER("LOCATION:" + ICS_ECHAPPER(e.lieu)))
    finsi
    si (e.notes ou "") <> ""
      inserer(l, ICS_PLIER("DESCRIPTION:" + ICS_ECHAPPER(e.notes)))
    finsi
    inserer(l, "CATEGORIES:" + ICS_ECHAPPER(e.categorie ou "Rendez-vous"))
    si e.repetition <> nul
      locale r = e.repetition
      locale s = "RRULE:FREQ=" + sisinon(r.freq = "jour", "DAILY", sisinon(r.freq = "semaine", "WEEKLY", sisinon(r.freq = "mois", "MONTHLY", "YEARLY")))
      si (r.intervalle ou 1) > 1
        s = s + ";INTERVAL=" + r.intervalle
      finsi
      si r.jusqua <> nul
        s = s + ";UNTIL=" + remplacertexte(r.jusqua, "-", "")
      finsi
      si r.nombre <> nul
        s = s + ";COUNT=" + r.nombre
      finsi
      inserer(l, s)
      pour chaque x dans e.exceptions ou {}
        inserer(l, "EXDATE" + ICS_DATE(x, sisinon(e.journee, nul, e.debut)))
      suivant
    finsi
    si e.rappel <> nul
      inserer(l, "BEGIN:VALARM")
      inserer(l, "ACTION:DISPLAY")
      inserer(l, ICS_PLIER("DESCRIPTION:" + ICS_ECHAPPER(e.titre)))
      inserer(l, "TRIGGER:-PT" + e.rappel + "M")
      inserer(l, "END:VALARM")
    finsi
    inserer(l, "END:VEVENT")
  suivant
  inserer(l, "END:VCALENDAR")
retourner joindre(l, car(13) + car(10)) + car(13) + car(10)

fonction ICS_LIRE_DATE(valeur)
  && « 20261225 » ou « 20261225T143000(Z) » → {jour, minutes}
  locale v = rogner(valeur)
  si #v < 8
    retourner nul
  finsi
  locale j = JOURS(nombre(gauche(v, 4)) ou 2000, nombre(souschaine(v, 5, 2)) ou 1, nombre(souschaine(v, 7, 2)) ou 1)
  locale m = nul
  si #v >= 13 et souschaine(v, 9, 1) = "T"
    m = (nombre(souschaine(v, 10, 2)) ou 0) * 60 + (nombre(souschaine(v, 12, 2)) ou 0)
    && heure UTC (« Z ») : décalage de l'heure de Paris approximé (+1 h ; +2 h d'avril à octobre)
    si finitpar(v, "Z")
      locale mo = CIVIL(j).m
      m = m + sisinon(mo >= 4 et mo <= 10, 120, 60)
      si m >= 1440
        m -= 1440
        j += 1
      finsi
    finsi
  finsi
retourner {jour = j, minutes = m}

fonction ICS_LIRE(texte)
  && dépliage, puis événements
  locale brut = remplacertexte(texte, car(13), "")
  locale lignes = {}
  pour chaque x dans decouper(brut, car(10))
    si (commencepar(x, " ") ou commencepar(x, car(9))) et #lignes > 0
      lignes[#lignes] = lignes[#lignes] + souschaine(x, 2)
    sinonsi x <> ""
      inserer(lignes, x)
    finsi
  suivant
  locale evs = {}
  locale e = nul
  locale dans_alarme = faux
  pour chaque x dans lignes
    locale p = position(":", x)
    si p > 0
      locale nomp = majuscule(gauche(x, p - 1))
      locale val = souschaine(x, p + 1)
      locale nom = decouper(nomp, ";")[1]
      faire cas
      cas nomp = "BEGIN" et majuscule(val) = "VEVENT"
        e = {categorie = "Rendez-vous", exceptions = {}}
      cas nomp = "BEGIN" et majuscule(val) = "VALARM"
        dans_alarme = vrai
      cas nomp = "END" et majuscule(val) = "VALARM"
        dans_alarme = faux
      cas nomp = "END" et majuscule(val) = "VEVENT" et e <> nul
        si e.date <> nul
          si #e.exceptions = 0
            e.exceptions = nul
          finsi
          inserer(evs, e)
        finsi
        e = nul
      cas e = nul
        && hors événement
      cas dans_alarme
        si nom = "TRIGGER"
          locale t = majuscule(val)
          locale n = 0
          locale buf = ""
          pour chaque c dans caracteres(t)
            si contient("0123456789", c)
              buf = buf + c
            sinonsi c = "M"
              n += nombre(buf) ou 0
              buf = ""
            sinonsi c = "H"
              n += (nombre(buf) ou 0) * 60
              buf = ""
            sinonsi c = "D"
              n += (nombre(buf) ou 0) * 1440
              buf = ""
            sinonsi c = "W"
              n += (nombre(buf) ou 0) * 10080
              buf = ""
            sinon
              buf = ""
            finsi
          suivant
          e.rappel = n
        finsi
      cas nom = "UID"
        e.id = val
      cas nom = "SUMMARY"
        e.titre = ICS_DESECHAPPER(val)
      cas nom = "LOCATION"
        e.lieu = ICS_DESECHAPPER(val)
      cas nom = "DESCRIPTION"
        e.notes = ICS_DESECHAPPER(val)
      cas nom = "CATEGORIES"
        locale c = decouper(ICS_DESECHAPPER(val), ",")[1] ou "Rendez-vous"
        e.categorie = sisinon(contient(CL_NOMS_CATEGORIES(), c), c, "Autre")
      cas nom = "DTSTART"
        locale d = ICS_LIRE_DATE(val)
        si d <> nul
          e.date = ISO_DATE(d.jour)
          e.debut = d.minutes
          e.journee = d.minutes = nul
          e.j0 = d.jour
        finsi
      cas nom = "DTEND"
        locale d = ICS_LIRE_DATE(val)
        si d <> nul
          si d.minutes = nul
            e.duree = max(1, d.jour - (e.j0 ou d.jour))
          sinon
            e.fin = d.minutes + (d.jour - (e.j0 ou d.jour)) * 1440
            si e.fin > 1440
              e.fin = 1439
            finsi
          finsi
        finsi
      cas nom = "RRULE"
        locale r = {intervalle = 1}
        pour chaque part dans decouper(val, ";")
          locale kv = decouper(part, "=")
          locale k = majuscule(kv[1] ou "")
          locale vv = kv[2] ou ""
          faire cas
          cas k = "FREQ"
            r.freq = sisinon(vv = "DAILY", "jour", sisinon(vv = "WEEKLY", "semaine", sisinon(vv = "MONTHLY", "mois", sisinon(vv = "YEARLY", "annee", nul))))
          cas k = "INTERVAL"
            r.intervalle = nombre(vv) ou 1
          cas k = "UNTIL"
            locale d = ICS_LIRE_DATE(vv)
            si d <> nul
              r.jusqua = ISO_DATE(d.jour)
            finsi
          cas k = "COUNT"
            r.nombre = nombre(vv)
          fincas
        suivant
        si r.freq <> nul
          e.repetition = r
        finsi
      cas nom = "EXDATE"
        pour chaque x2 dans decouper(val, ",")
          locale d = ICS_LIRE_DATE(x2)
          si d <> nul
            inserer(e.exceptions, ISO_DATE(d.jour))
          finsi
        suivant
      fincas
    finsi
  suivant
  pour chaque x dans evs
    x.j0 = nul
    si x.titre = nul
      x.titre = "(sans titre)"
    finsi
  suivant
retourner evs

fonction CL_NOMS_CATEGORIES()
  locale r = {}
  pour chaque c dans CL_CATEGORIES()
    inserer(r, c.nom)
  suivant
retourner r

procedure CL_IMPORTER_ICS(chemin)
  locale evs = ICS_LIRE(fichier.lire(chemin))
  locale ids = {}
  pour chaque e dans CLD.evenements
    ids[e.id ou ""] = vrai
  suivant
  locale n = 0
  pour chaque e dans evs
    si e.id = nul ou ids[e.id] = nul
      inserer(CLD.evenements, e)
      n += 1
    finsi
  suivant
  CL_ENREGISTRER()
  OUVRIR_ESPACE("calendrier")
  HISTORIQUE_AJOUTER(chemin, "calendrier", fichier.nom(chemin))
  STATUT(PLURIEL(n, "rendez-vous") + " importé" + sisinon(n > 1, "s", "") + " depuis " + fichier.nom(chemin) + sisinon(#evs > n, " (" + (#evs - n) + " déjà présents)", "") + ".")
retourner

procedure CL_CMD_IMPORTER(ev)
  locale f = ui.ouvrirfichier{titre = "Importer un calendrier", filtre = "iCalendar|*.ics"}
  fen:premierplan()
  si f <> nul
    CL_IMPORTER_ICS(f)
  finsi
retourner

procedure CL_CMD_EXPORTER(ev)
  locale c = ui.enregistrerfichier{titre = "Exporter le calendrier", dossier = DOSSIER_DOCUMENTS(), nom = "calendrier.ics", filtre = "iCalendar|*.ics"}
  fen:premierplan()
  si c <> nul
    fichier.ecrire(AVEC_EXTENSION(c, "ics"), ICS_ECRIRE(CLD.evenements))
    STATUT(PLURIEL(#CLD.evenements, "rendez-vous") + " exporté" + sisinon(#CLD.evenements > 1, "s", "") + " : " + c)
  finsi
retourner

procedure CL_CMD_FERIES(ev)
  REG.feries = non (REG.feries <> faux)
  CL_AFFICHER()
  STATUT(sisinon(REG.feries, "Jours fériés affichés.", "Jours fériés masqués."))
retourner

&& ------------------------------------------------------------------ commandes

procedure CL_COMMANDES()
  locale T = "calendrier"
  COMMANDE("cl.nouveau", "Fichier", "Nouveau rendez-vous…", T, "Cmd+N", @CL_CMD_NOUVEAU)
  COMMANDE("cl.importer", "Fichier", "Importer un calendrier (.ics)…", T, "", @CL_CMD_IMPORTER)
  COMMANDE("cl.exporter", "Fichier", "Exporter le calendrier (.ics)…", T, "", @CL_CMD_EXPORTER)
  COMMANDE("cl.imprimer", "Fichier", "Imprimer la vue…", T, "Cmd+P", @CL_CMD_IMPRIMER)
  COMMANDE("cl.agenda", "Fichier", "Imprimer l'agenda des 30 jours…", T, "", @CL_CMD_AGENDA)
  COMMANDE("cl.jour", "Affichage", "Jour", T, "1", @CL_VUE_JOUR)
  COMMANDE("cl.semaine", "Affichage", "Semaine", T, "2", @CL_VUE_SEMAINE)
  COMMANDE("cl.mois", "Affichage", "Mois", T, "3", @CL_VUE_MOIS)
  COMMANDE("-", "Affichage", "-", T, "", nul)
  COMMANDE("cl.auj", "Affichage", "Aujourd'hui", T, "T", @CL_AUJOURDHUI)
  COMMANDE("cl.prec", "Affichage", "Période précédente", T, "Page préc.", @CL_PRECEDENT)
  COMMANDE("cl.suiv", "Affichage", "Période suivante", T, "Page suiv.", @CL_SUIVANT)
  COMMANDE("cl.feries", "Calendrier", "Afficher / masquer les jours fériés", T, "", @CL_CMD_FERIES)
retourner
