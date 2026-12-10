# Fiche d'inspection : traits, Gardienne, Gueule-de-Vase, relève, bouclier et effets temporaires (v0.309)

**Statut.** Le porteur a accepté pour le prototype, le 4 décembre 2026, six maquettes de Codex (branche `art/codex`) :
- **Traits des champions** : commit `b3ad0fbd`, fiche `Visuels_Traits_Inspection.md` ;
- **Protection de la Gardienne** : commit `b5f5a18b`, fiche `Visuels_Protection_Fiche_Ennemi.md` ;
- **Régénération de Gueule-de-Vase** : commit `7055ce9e`, fiche `Visuels_Gueule_Regeneration_Inspection.md` ;
- **Relève** : commit `3a40a7e1`, fiche `Visuels_Releve_Inspection.md` ;
- **Bouclier restant** : commit `d100ac1f`, fiche `Visuels_Bouclier_Inspection.md` ;
- **Effets temporaires** : commit `7ae98509`, fiche `Visuels_Effets_Temporaires_Inspection.md`.

Branchement lancé le 7 décembre 2026, dans l'ordre prévu par la passation (« continue »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. La fiche lit l'ennemi inspecté sans le modifier.

## Statuts en cadres

- **Place.** Les cadres remplacent la ligne de statut de la fiche, en (14, 160), ou en (14, 182) sous la ligne de l'entrée sur les cartes à plusieurs entrées.
- **Un ennemi sans statut** (ordinaire, ou seulement maudit) garde la ligne écrite d'avant : son origine, puis « · Malédiction active ».
- **Une seule maquette par fiche.** Quand plusieurs s'appliquent, la priorité est : bouclier, relève, traits du champion, Gardienne, Gueule-de-Vase.
- **Malédiction.** « Maudit » (« Maudite » pour la Gardienne) ferme la rangée, avec le pictogramme `malediction_16`, dans le style de la maquette en cours.
- **Repli.** Une rangée se replie à 10 px du bord droit de la fiche ; la fiche grandit de la hauteur des rangées ajoutées.
- **Infobulles.** Les cadres d'un trait de champion donnent la règle du trait ; ceux de la Gardienne, la protection ; « Maudit », « Malédiction active. ». Seuls ces cadres arrêtent la souris.

## Traits des champions et relève

![Champions, Revenant de la Nécropole et champion qui se relève, dans les deux factions, avant et après](essais/fiche_inspection_v0309/Traits_et_releve.png)

- **Traits** (maquette `b3ad0fbd`).
  - Un cadre par trait, dans l'ordre du champion : le pictogramme du trait tiré de la planche du plateau (cellule de 11 px affichée en 22 × 22 au pixel le plus proche), puis son nom en 12 px.
  - Cadres de 24 px de haut, espacés de 4 px, repliés au pas de 28 px ; fond `1b3028`, bord `4c6455` mêlé à 28 % de la couleur du trait.
  - Les 45 paires de traits sans bouclier ni relève, maudites, tiennent sur une rangée.
- **Relève** (maquette `3a40a7e1`).
  - Revenant de la Nécropole : « Relève · 50 % PV », puis « Relève utilisée » après la première chute.
  - Champion qui se relève : « Relève · 40 % PV », puis « Relève utilisée », avec ses autres traits dans l'ordre du champion.
  - Cadres de 22 px de haut, espacés de 4 px, repliés au pas de 26 px ; fond `222637`, bord mêlé à 42 % de la couleur du trait.
  - Relève utilisée : fond `27302c`, bord `46584d`, texte `d4ded2`, pictogramme à 53 %.

## Gardienne et Gueule-de-Vase

![Voisin protégé, Gardienne et deux voisins, Gueule-de-Vase dans l'eau et au sec, avant et après](essais/fiche_inspection_v0309/Gardienne_et_Gueule-de-Vase.png)

- **Gardienne** (maquette `b5f5a18b`).
  - Avec des voisins : « 25 % absorbés » (bouclier du repère du plateau) et « 2 protégés » (pictogramme `ennemis_16`), « 1 protégé » au singulier.
  - Seule : « Aucun voisin protégé », bouclier et bord atténués.
  - Voisin protégé : « 25 % des dégâts redirigés » tant que le lien tient ; lien rompu, retour à la ligne écrite.
  - La part vient de la règle de la Gardienne (`Banks.SHARE`), les voisins des liens que la vue dessine.
  - Cadres de 22 px de haut, espacés de 5 px ; « Maudite » sur fond `28273a`.
- **Gueule-de-Vase** (maquette `7055ce9e`).
  - Au sec : « Au sec · Soin inactif », marais à 62 %.
  - Blessée dans l'eau : « Régénère · 5 % des PV max./s », pictogramme du soin.
  - Dans l'eau à pleine vie : « Dans l’eau · PV au max. ».
  - L'état vient de `enemy_in_water` et des PV ; chaque état a ses teintes. Un autre ennemi dans l'eau garde sa ligne écrite.

## Bouclier et effets temporaires

![Champion au bouclier entamé, bouclier du Cor d'alarme, quatre effets puis deux, avant et après](essais/fiche_inspection_v0309/Bouclier_et_effets.png)

- **Bouclier restant** (maquette `d100ac1f`).
  - Champion au bouclier : « Bouclier · 6,3 » et une jauge de 38 × 6 (réserve dorée rapportée au bouclier de départ), puis ses autres traits ; « Bouclier brisé », grisé et sans jauge, une fois la réserve épuisée.
  - Bouclier du Cor d'alarme : « Bouclier · 4 » et sa jauge, puis l'origine de l'ennemi ; le cadre disparaît quand le bouclier est rompu.
  - Réserve sous 0,01 : « Bouclier · < 0,01 ».
  - Cadres de 24 px de haut, espacés de 5 px, repliés au pas de 28 px.
- **Effets temporaires** (maquette `7ae98509`).
  - « Ralenti », « Marqué », « Pillage » et « Volatile », avec le pictogramme et la teinte du repère du plateau et les secondes restantes, arrondies à l'entier supérieur.
  - Ils apparaissent quand leur repère apparaît sur le plateau, à l'arrivée du projectile, et disparaissent à leur échéance.
  - Rangée à part, 20 px sous la ligne écrite, ou un pas de rangée sous les cadres de statut ; cadres de 22 px, espacés de 5 px, repliés au pas de 26 px ; bas de la fiche 7 px sous la dernière rangée.

## Code

- **`inspection_marks.gd`** (nouveau, déclaré dans les trois listes d'export) :
  - `status` choisit la maquette et ses cadres ; `effects` lit les effets temporaires ;
  - `Sheet`, ajouté à la fiche, pose les cadres, les replie et rend la hauteur de la fiche ; les cadres ne sont refaits que si leur contenu change.
- **`main.gd`** : la fiche crée `Sheet` ; `_update_enemy_inspector` remplace les anciennes lignes de statut (Gardienne, Gueule-de-Vase, voisin protégé, champion) par `status` et `Sheet`. La ligne écrite masquée garde le texte des cadres, lu par les captures de contrôle.
- **Tests** : nouveau `test_inspection_marks_v309.gd` ; `test_guardian_inspection.gd` et les attentes de `verify_windows_export.py` suivent les nouveaux textes de la Gardienne.

## Écarts avec les maquettes

- **Priorité entre maquettes.** Les six maquettes sont dessinées chacune à part. Le jeu en montre une seule par fiche, dans l'ordre bouclier, relève, traits, Gardienne, Gueule-de-Vase (réglage de prototype à confirmer).
- **Champions au bouclier.**
  - La maquette du bouclier, postérieure, remplace pour eux celles des traits (cas « bouclier ») et de la relève (champion au bouclier qui se relève, témoin au bouclier).
  - 8 des 60 zones des ateliers de Codex diffèrent pour cette seule raison ; leur rendu est identique à celui de l'atelier du bouclier.
- **Cor d'alarme sur une Gardienne, un voisin protégé, une Gueule-de-Vase ou un Revenant.** Aucune maquette ne les montre. Leur statut suit le bouclier, en cadre de texte seul ; le Revenant garde sa relève, sans origine (habillage de prototype à confirmer).
- **Effets avec un statut.** La maquette les montre sur un ennemi ordinaire. Avec un statut, ils passent sur la rangée suivante, un pas de la famille plus bas.
- **Infobulles.** Les maquettes sont des images ; les infobulles (règle du trait, protection, malédiction) sont ajoutées.
- **Repli des traits.** La maquette ne le montre pas ; il ne se produit qu'avec un bouclier ou une relève, qui ont leur propre maquette.

## Contrôles

- Régression complète : 193 suites sur 193, 1 529 387 contrôles Godot, 17 tests Python. Nouveau test `test_inspection_marks_v309.gd` (3 424 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des maquettes pour qu'une valeur modifiée par erreur soit vue, dans les deux factions.
  - **Choix de la maquette** : ennemi ordinaire, maudit ou non, sans cadre ; traits dans l'ordre du champion, règle au survol ; bouclier avant la relève, relève avant les traits ; Revenant de la Nécropole à 50 % des PV, champion à 40 % ; Gardienne seule, avec un ou deux voisins, maudite ; voisin protégé ; bouclier du Cor d'alarme sur un ennemi ordinaire, un voisin protégé, la Gardienne et le Revenant, puis épuisé ; réserve sous 0,01.
  - **Traits** : cinq champions, maudits ou non ; les 45 paires de traits sans bouclier ni relève, maudites, sur une rangée.
  - **Gardienne** : deux voisins, maudite, voisin protégé et maudit, lien rompu (retour à la ligne écrite), Gardienne seule.
  - **Gueule-de-Vase** (Eaux Mortes) : au sec, blessée dans l'eau et maudite, à pleine vie dans l'eau, sortie de l'eau ; un loup dans l'eau garde sa ligne écrite.
  - **Relève** (mission 191) : Revenant prêt, relevé après sa chute réelle, fiche fermée à la seconde chute ; champion régénérant qui se relève, maudit, replié sur deux rangées (fiche de 216 px) ; chaque trait avec la relève prête ou utilisée.
  - **Bouclier** (mission 91, Cor d'alarme) : impulsion réelle du Cor, jauge pleine, bouclier rompu par de vrais dégâts ; champion au bouclier qui se relève, plein, entamé (jauge à 35 %), brisé ; réserve longue repliée sur deux rangées (fiche de 218 px).
  - **Effets temporaires** : tirs de givre, de marque, de pillage et de fiole en vol ; rien avant leur arrivée, puis la marque seule, les quatre effets (2, 3, 4 et 5 s, deux par rangée, fiche de 235 px), le pillage et la volatilité après la fin du ralentissement, plus rien à l'échéance.
  - **Ensemble** : traits maudits puis deux et quatre effets une rangée de traits plus bas ; Gardienne seule et marquée.
  - **Carte à plusieurs entrées** : cadres sous la ligne de l'entrée, en (14, 182).
  - **Reconstruction** : cadres gardés tant que rien ne change, refaits quand le statut change ; ennemi ordinaire ensuite, ligne écrite et fiche à sa taille ; fiche fermée hors des ennemis ; partie inchangée par la fiche.
  - `test_guardian_inspection.gd` (36 contrôles) suit les nouveaux textes de la Gardienne.
- **Défauts introduits exprès** : 120, tous détectés. Exemples : marge droite de 6 px, pas des traits de 26 px, malédiction ignorée ou en tête, Revenant sans relève, bouclier du Cor ignoré, jauge sur le bouclier brisé, traits avant la relève, voisin protégé ignoré, régénère hors de l'eau, ralentissement avant l'arrivée du projectile, secondes arrondies vers le bas, cadres refaits sans changement ou figés quand les secondes changent, fiche sans agrandissement, effets collés aux statuts, pictogrammes lissés, cellule de trait voisine, bouclier de la Gardienne seule non atténué, réserve dorée toujours pleine, cadres sous les lignes de la fiche. Un premier passage en a laissé passer trois : la malédiction ajoutée à un ennemi sans statut (le test a été complété) et deux défauts sans effet réel (un libellé ignore déjà la souris par défaut ; les largeurs de texte sont toujours entières), remplacés par des défauts visibles, détectés. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses six ateliers sont rejoués avec le jeu branché, dans les deux factions. 52 des 60 zones comparées (de la ligne de statut au bas de la fiche) sont identiques au pixel près à ses images « après » : 12 du bouclier, 10 des effets temporaires, 8 de la Gardienne, 10 de Gueule-de-Vase, 6 de la relève, 6 des traits. Les 8 autres sont les champions au bouclier des ateliers des traits et de la relève, qui reçoivent la maquette du bouclier, postérieure.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.308 et en v0.309.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 210 contrôles de sources (un de plus pour `inspection_marks.gd`), sur un bureau caché, sans fenêtre sur l'écran du porteur. Sur 1 049 captures, 496 changent :
  - 486 seulement par le numéro de version affiché ;
  - 7 par les nouveaux cadres de la fiche : Gardienne et ses deux voisins, maudite ou non, et voisin protégé, dans les deux factions ; boss ralenti, avec « Ralenti » et « 3 s » ;
  - 3 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis ; 24 à 56 px), comme dans les versions précédentes.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures regardées** : traits, relève, Gardienne, Gueule-de-Vase, bouclier et effets temporaires dans les deux factions, et les 7 captures du paquet qui montrent la fiche. Planches avant/après dans `design/essais/fiche_inspection_v0309/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Une Gardienne ou une Gueule-de-Vase championne montre ses traits seulement, comme la ligne écrite d'avant : sa protection ou sa régénération n'y figurent pas.
- Les textes des cadres sont ceux des maquettes (habillage de prototype à confirmer).
