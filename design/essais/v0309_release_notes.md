# Prototype v0.309 — Fiche d'inspection : traits, Gardienne, Gueule-de-Vase, relève, bouclier et effets temporaires

- **Statuts en cadres** : la ligne de statut de la fiche d'un ennemi survolé devient une rangée de cadres, chacun avec son pictogramme, quand l'ennemi a un statut à montrer.
- **Traits des champions** : un cadre par trait, avec le pictogramme du plateau ; le survol donne la règle du trait.
- **Gardienne** : part absorbée et voisins protégés, ou « Aucun voisin protégé » ; sur un voisin, la part des dégâts redirigée vers elle.
- **Gueule-de-Vase** : au sec, régénère dans l'eau, ou dans l'eau à pleine vie.
- **Relève** : PV retrouvés à la relève (Revenant de la Nécropole, champion), puis « Relève utilisée ».
- **Bouclier restant** : réserve et jauge du bouclier d'un champion ou du Cor d'alarme, « Bouclier brisé » pour le champion.
- **Effets temporaires** : ralenti, marqué, pillage et volatil, avec les secondes restantes, sur une rangée à part.
- **Malédiction** : « Maudit » (« Maudite » pour la Gardienne) ferme la rangée.

**Aucune règle ni valeur de jeu ne change** : la fiche lit l'ennemi sans le modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026 (`b3ad0fbd`, `b5f5a18b`, `7055ce9e`, `3a40a7e1`, `d100ac1f`, `7ae98509`), branchées le 7 décembre dans l'ordre prévu par la passation. Fiche : `design/Statuts_fiche_inspection_v0309.md`.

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
