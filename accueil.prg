&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& Popcorn — Accueil : le lanceur de tâches (programmes, modèles, projets, historique, aujourd'hui)

procedure CONSTRUIRE_ACCUEIL(page)
  locale haut = page:ajouter(ui.colonne())
  haut.ancrage = "haut"
  haut.marge = 10
  haut.espacement = 6
  UIW.salut = haut:ajouter(ui.etiquette(""))
  UIW.salut.couleur = "#A5B4FC"
  locale sous = haut:ajouter(ui.etiquette("Choisissez un programme, partez d'un modèle, ou reprenez un document récent. Cmd+K ouvre la palette de commandes."))
  sous.couleur = "#94A3B8"
  && les quatre programmes
  locale r = haut:ajouter(ui.rangee())
  r.espacement = 8
  TUILE(r, "¶  Traitement de texte", "Lettres, rapports, CV, bulletins — .odt", @TX_CMD_NOUVEAU)
  TUILE(r, "▦  Tableur", "Budgets, factures, graphiques — .ods", @TB_CMD_NOUVEAU)
  TUILE(r, "☰  Base de données", "Carnets d'adresses, inventaires, collections", @BD_CMD_NOUVELLE)
  TUILE(r, "◷  Calendrier", "Rendez-vous, anniversaires, rappels — .ics", @ESP_CALENDRIER)
  && onglets du lanceur
  locale o = page:ajouter(ui.onglets())
  o.ancrage = "centre"
  locale pm = o:ajouterpage("Modèles", "bordure")
  locale ph = o:ajouterpage("Historique", "bordure")
  locale pp = o:ajouterpage("Projets", "bordure")
  locale pj = o:ajouterpage("Aujourd'hui", "bordure")
  && modèles
  locale rm = pm:ajouter(ui.rangee())
  rm.ancrage = "haut"
  rm.marge = 4
  locale lm = rm:ajouter(ui.etiquette("Double-cliquez un modèle pour créer un document prêt à remplir (données d'exemple fictives)."))
  lm.couleur = "#94A3B8"
  UIW.modeles = pm:ajouter(ui.liste())
  UIW.modeles.ancrage = "centre"
  UIW.modeles.surdoubleclic = @ACC_MODELE
  UIW.liste_modeles = MODELES()
  pour chaque m dans UIW.liste_modeles
    UIW.modeles:ajouter(ICONE_GENRE(m.genre) + "  " + m.categorie + " — " + m.nom + "      " + m.aide)
  suivant
  && historique
  locale rh = ph:ajouter(ui.rangee())
  rh.ancrage = "haut"
  rh.marge = 4
  rh.espacement = 6
  UIW.filtre_hist = rh:ajouter(ui.saisie{indication = "Filtrer l'historique…"})
  UIW.filtre_hist.largeurfixe = 260
  UIW.filtre_hist.surchangement = @ACCUEIL_RAFRAICHIR
  OUTIL(rh, "Ouvrir", @ACC_HIST_OUVRIR, "Ouvrir le document sélectionné")
  OUTIL(rh, "Retirer de l'historique", @ACC_HIST_RETIRER, "Retirer l'élément sélectionné")
  UIW.hist = ph:ajouter(ui.liste())
  UIW.hist.ancrage = "centre"
  UIW.hist.surdoubleclic = @ACC_HIST_OUVRIR
  && projets
  locale rp = pp:ajouter(ui.rangee())
  rp.ancrage = "haut"
  rp.marge = 4
  rp.espacement = 4
  UIW.projets = rp:ajouter(ui.combo())
  UIW.projets.largeurfixe = 240
  UIW.projets.surselection = @ACC_PROJET_CHANGE
  OUTIL(rp, "+ Projet", @ACC_PROJET_NOUVEAU, "Nouveau projet")
  OUTIL(rp, "+ Tâche", @ACC_TACHE_NOUVELLE, "Ajouter une tâche au projet")
  OUTIL(rp, "☑ Faite / à faire", @ACC_TACHE_COCHER, "Marquer la tâche sélectionnée")
  OUTIL(rp, "Lier le document actif", @ACC_TACHE_LIER, "Associer à la tâche le document de texte, le classeur ou la base actifs")
  OUTIL(rp, "Ouvrir le document lié", @ACC_TACHE_OUVRIR, "")
  OUTIL(rp, "Supprimer", @ACC_TACHE_SUPPRIMER, "Supprimer la tâche (ou le projet s'il est vide)")
  UIW.taches = pp:ajouter(ui.liste())
  UIW.taches.ancrage = "centre"
  UIW.taches.surdoubleclic = @ACC_TACHE_COCHER
  && aujourd'hui
  UIW.jour = pj:ajouter(ui.markdown(""))
  UIW.jour.ancrage = "centre"
retourner

procedure TUILE(r, titre, aide, proc)
  locale c = r:ajouter(ui.colonne())
  c.espacement = 2
  locale b = c:ajouter(ui.bouton(titre))
  b.surclic = proc
  b.hauteurfixe = 46
  b.infobulle = aide
  locale l = c:ajouter(ui.etiquette(aide))
  l.couleur = "#64748B"
  c.poids = 1
retourner

procedure ACCUEIL_RAFRAICHIR(ev)
  locale h = entier(nombre(gauche(heure(), 2)) ou 12)
  UIW.salut.valeur = sisinon(h < 18, "Bonjour", "Bonsoir") + sisinon((REG.auteur ou "") <> "", " " + REG.auteur, "") + " — " + DATE_LONGUE(AUJOURDHUI())
  && historique
  UIW.hist:vider()
  UIW.hist_vis = {}
  locale q = minuscule(UIW.filtre_hist.valeur ou "")
  pour chaque x dans REG.historique ou {}
    si q = "" ou contient(minuscule(x.titre + " " + x.chemin), q)
      UIW.hist:ajouter(ICONE_GENRE(x.genre) + "  " + x.titre + "      " + NOM_GENRE(x.genre) + " · " + (x.date ou "") + " · " + x.chemin + sisinon(fichier.existe(x.chemin), "", "  (introuvable)"))
      inserer(UIW.hist_vis, x)
    finsi
  suivant
  && projets
  ACC_PROJETS_LISTE()
  && aujourd'hui
  UIW.jour.valeur = ACC_AUJOURDHUI_MD()
retourner

procedure ACC_HIST_OUVRIR(ev)
  locale i = UIW.hist:selection()
  si i = nul ou i < 1 ou i > #UIW.hist_vis
    retourner
  finsi
  locale c = UIW.hist_vis[i].chemin
  si non fichier.existe(c)
    ui.alerte("Fichier introuvable : " + c, "attention", "Popcorn")
    retourner
  finsi
  OUVRIR_FICHIER(c)
retourner

procedure ACC_HIST_RETIRER(ev)
  locale i = UIW.hist:selection()
  si i = nul ou i < 1 ou i > #UIW.hist_vis
    retourner
  finsi
  locale x = UIW.hist_vis[i]
  locale j = INDEX_DE(REG.historique, x)
  si j > 0
    retirer(REG.historique, j)
  finsi
  ECRIRE_REGLAGES()
  ACCUEIL_RAFRAICHIR()
retourner

&& ------------------------------------------------------------------ modèles

fonction MODELES()
retourner {{genre = "texte", categorie = "Lettres", nom = "Lettre", aide = "lettre à en-tête, date automatique"}, ;
           {genre = "texte", categorie = "Lettres", nom = "Télécopie", aide = "page de garde de télécopie"}, ;
           {genre = "texte", categorie = "Travail", nom = "Curriculum vitæ", aide = "CV moderne sur une page"}, ;
           {genre = "texte", categorie = "Travail", nom = "Note de service", aide = "note interne"}, ;
           {genre = "texte", categorie = "Travail", nom = "Rapport", aide = "titres, en-tête, pied « Page n sur N »"}, ;
           {genre = "texte", categorie = "Loisirs", nom = "Bulletin", aide = "bulletin sur deux colonnes"}, ;
           {genre = "tableur", categorie = "Finances", nom = "Budget familial", aide = "revenus, dépenses, solde et graphique"}, ;
           {genre = "tableur", categorie = "Finances", nom = "Facture", aide = "facture avec TVA et totaux"}, ;
           {genre = "tableur", categorie = "Finances", nom = "Tableau d'amortissement", aide = "emprunt : mensualités, intérêts, capital"}, ;
           {genre = "tableur", categorie = "Maison", nom = "Suivi des dépenses", aide = "dépenses par catégorie, sous-totaux"}, ;
           {genre = "tableur", categorie = "École", nom = "Relevé de notes", aide = "moyennes pondérées, mentions"}, ;
           {genre = "base", categorie = "Maison", nom = "Carnet d'adresses", aide = "contacts, anniversaires, étiquettes"}, ;
           {genre = "base", categorie = "Maison", nom = "Inventaire du domicile", aide = "biens, valeur, date d'achat"}, ;
           {genre = "base", categorie = "Loisirs", nom = "Collection", aide = "livres, disques, films"}, ;
           {genre = "base", categorie = "Loisirs", nom = "Recettes", aide = "recettes de cuisine"}}

procedure ACC_MODELE(ev)
  locale i = UIW.modeles:selection()
  si i = nul ou i < 1 ou i > #UIW.liste_modeles
    retourner
  finsi
  locale m = UIW.liste_modeles[i]
  faire cas
  cas m.genre = "texte"
    OUVRIR_ESPACE("texte")
    TX_OUVRIR_DOC(TX_DOC_MODELE(m.nom))
  cas m.genre = "tableur"
    OUVRIR_ESPACE("tableur")
    TB_OUVRIR_CLASSEUR(TB_MODELE(m.nom))
  cas m.genre = "base"
    BD_OUVRIR_BASE(BD_MODELE(m.nom))
    OUVRIR_ESPACE("base")
  fincas
  STATUT("Nouveau document d'après le modèle « " + m.nom + " ».")
retourner

&& ------------------------------------------------------------------ projets (comme les « Projets » de Works)

procedure ACC_PROJETS_LISTE()
  UIW.projets_maj = vrai
  UIW.projets:vider()
  locale l = REG.projets ou {}
  pour chaque p dans l
    locale faites = 0
    pour chaque t dans p.taches
      si t.fait
        faites += 1
      finsi
    suivant
    UIW.projets:ajouter(p.nom + "  (" + faites + "/" + #p.taches + ")")
  suivant
  si #l > 0
    UIW.projet_i = BORNER(UIW.projet_i ou 1, 1, #l)
    UIW.projets:selectionner(UIW.projet_i)
  sinon
    UIW.projet_i = 0
  finsi
  UIW.projets_maj = faux
  ACC_TACHES_LISTE()
retourner

procedure ACC_PROJET_CHANGE(ev)
  si UIW.projets_maj
    retourner
  finsi
  UIW.projet_i = UIW.projets:selection() ou 1
  ACC_TACHES_LISTE()
retourner

fonction ACC_PROJET()
  locale l = REG.projets ou {}
  si UIW.projet_i = nul ou UIW.projet_i < 1 ou UIW.projet_i > #l
    retourner nul
  finsi
retourner l[UIW.projet_i]

procedure ACC_TACHES_LISTE()
  UIW.taches:vider()
  locale p = ACC_PROJET()
  si p = nul
    UIW.taches:ajouter("Aucun projet : « + Projet » en crée un (par exemple « Déménagement » ou « Fête de fin d'année »).")
    retourner
  finsi
  locale auj = AUJOURDHUI()
  pour chaque t dans p.taches
    locale ech = ""
    si t.echeance <> nul et t.echeance <> ""
      locale d = LIRE_DATE(t.echeance)
      ech = "   échéance " + t.echeance + sisinon(d <> nul et non t.fait et d < auj, "  ⚠ en retard", "")
    finsi
    UIW.taches:ajouter(sisinon(t.fait, "☑ ", "☐ ") + t.texte + ech + sisinon(t.doc <> nul, "   ↗ " + fichier.nom(t.doc), ""))
  suivant
retourner

procedure ACC_PROJET_NOUVEAU(ev)
  locale n = ui.demander("Nom du nouveau projet :", "Nouveau projet")
  fen:premierplan()
  si n = nul ou rogner(n) = ""
    retourner
  finsi
  si REG.projets = nul
    REG.projets = {}
  finsi
  inserer(REG.projets, {nom = n, taches = {}})
  UIW.projet_i = #REG.projets
  ECRIRE_REGLAGES()
  ACC_PROJETS_LISTE()
retourner

procedure ACC_TACHE_NOUVELLE(ev)
  si ACC_PROJET() = nul
    ACC_PROJET_NOUVEAU(nul)
    si ACC_PROJET() = nul
      retourner
    finsi
  finsi
  FORMULAIRE("Nouvelle tâche", { ;
    {cle = "texte", libelle = "Tâche", genre = "texte", valeur = ""}, ;
    {cle = "echeance", libelle = "Échéance (JJ/MM/AAAA)", genre = "texte", valeur = DATE_FR(AUJOURDHUI())}, ;
    {cle = "cal", libelle = "Calendrier", genre = "case", texte = "inscrire l'échéance au calendrier", valeur = vrai} ;
  }, @ACC_TACHE_NOUVELLE_OK, 520, 220)
retourner

procedure ACC_TACHE_NOUVELLE_OK(v)
  si rogner(v.texte ou "") = ""
    retourner
  finsi
  locale p = ACC_PROJET()
  inserer(p.taches, {texte = v.texte, echeance = v.echeance, fait = faux})
  si v.cal
    locale d = LIRE_DATE(v.echeance)
    si d <> nul
      CL_AJOUTER_EVENEMENT({titre = p.nom + " : " + v.texte, date = ISO_DATE(d), journee = vrai, categorie = "Travail"})
    finsi
  finsi
  ECRIRE_REGLAGES()
  ACC_PROJETS_LISTE()
retourner

fonction ACC_TACHE()
  locale p = ACC_PROJET()
  locale i = UIW.taches:selection()
  si p = nul ou i = nul ou i < 1 ou i > #p.taches
    retourner nul
  finsi
retourner p.taches[i]

procedure ACC_TACHE_COCHER(ev)
  locale t = ACC_TACHE()
  si t = nul
    retourner
  finsi
  t.fait = non t.fait
  ECRIRE_REGLAGES()
  ACC_PROJETS_LISTE()
retourner

procedure ACC_TACHE_LIER(ev)
  locale t = ACC_TACHE()
  si t = nul
    STATUT("Sélectionnez une tâche.")
    retourner
  finsi
  locale c = nul
  si TXS.doc <> nul et TXS.doc.chemin <> nul
    c = TXS.doc.chemin
  finsi
  si APP.espace_precedent = "tableur" et TBS.cl <> nul et TBS.cl.chemin <> nul
    c = TBS.cl.chemin
  finsi
  si c = nul
    ui.alerte("Enregistrez d'abord le document à lier.", "information", "Projets")
    retourner
  finsi
  t.doc = c
  ECRIRE_REGLAGES()
  ACC_PROJETS_LISTE()
retourner

procedure ACC_TACHE_OUVRIR(ev)
  locale t = ACC_TACHE()
  si t <> nul et t.doc <> nul
    OUVRIR_FICHIER(t.doc)
  finsi
retourner

procedure ACC_TACHE_SUPPRIMER(ev)
  locale p = ACC_PROJET()
  si p = nul
    retourner
  finsi
  locale i = UIW.taches:selection()
  si i <> nul et i >= 1 et i <= #p.taches
    retirer(p.taches, i)
  sinonsi #p.taches = 0
    si ui.confirmer("Supprimer le projet « " + p.nom + " » ?", "question")
      retirer(REG.projets, UIW.projet_i)
    finsi
  finsi
  ECRIRE_REGLAGES()
  ACC_PROJETS_LISTE()
retourner

&& ------------------------------------------------------------------ aujourd'hui

fonction ACC_AUJOURDHUI_MD()
  locale a = AUJOURDHUI()
  locale l = {"## " + DATE_LONGUE(a), ""}
  locale ev = CL_EVENEMENTS_ENTRE(a, a + 7)
  inserer(l, "### Les sept prochains jours")
  si #ev = 0
    inserer(l, "Rien de prévu. Le calendrier (Cmd+5) accueille rendez-vous, anniversaires et rappels.")
  finsi
  pour chaque e dans ev
    inserer(l, "- **" + DATE_LONGUE(e.jour) + "** · " + sisinon(e.journee, "journée", HHMM(e.debut)) + " — " + e.titre + sisinon((e.lieu ou "") <> "", " (" + e.lieu + ")", ""))
  suivant
  inserer(l, "")
  inserer(l, "### Tâches des projets")
  locale n = 0
  pour chaque p dans REG.projets ou {}
    pour chaque t dans p.taches
      si non t.fait
        inserer(l, "- [ ] " + t.texte + " — *" + p.nom + "*" + sisinon((t.echeance ou "") <> "", " · échéance " + t.echeance, ""))
        n += 1
      finsi
    suivant
  suivant
  si n = 0
    inserer(l, "Aucune tâche en cours.")
  finsi
  locale fer = FERIES(CIVIL(a).a)
  pour chaque f dans fer
    si f.jour >= a et f.jour <= a + 30
      inserer(l, "")
      inserer(l, "> [!NOTE]")
      inserer(l, "> Prochain jour férié : **" + f.nom + "**, " + DATE_LONGUE(f.jour) + ".")
      sortir
    finsi
  suivant
retourner joindre(l, car(10))
