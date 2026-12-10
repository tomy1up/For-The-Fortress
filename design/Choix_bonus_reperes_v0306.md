# Choix des bonus : carte active, relance, deux choix et maximum de PV (v0.306)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, cinq maquettes de Codex (branche `art/codex`) :
- **Focus au passage au choix héroïque** : commit `76ee96d3`, fiche `Visuels_Focus_Transition_Heroique.md` ;
- **Carte active au clavier** : commit `699b8b91`, fiche `Visuels_Focus_Choix_Bonus.md` ;
- **Relance disponible** : commit `c482e5ce`, fiche `Visuels_Relance_Choix_Bonus.md` ;
- **Deux choix avant la reprise** : commit `f2877db1`, fiche `Visuels_Double_Choix_Bonus.md` ;
- **PV de la forteresse après le choix** : commit `a6f23fc6`, fiche `Visuels_Bonus_PV_Forteresse.md`.

Branchement demandé le 6 décembre 2026 (« Oui, v0.306 »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. Les repères lisent la partie sans la modifier.

## Deux choix et relance

![Premier choix, choix héroïque et relance, avant et après](essais/choix_bonus_v0306/Choix.png)

- **Deux choix.**
  - Quand une vague ouvre aussi un choix héroïque, deux disques de 24 px, reliés par un trait de 18 px, montrent la progression.
  - Ils sont placés 24 px après le titre le plus large (« Choisissez un bonus héroïque »), pour ne pas bouger d'un panneau à l'autre.
  - **Premier panneau** : le disque 1 est actif, et le sous-titre devient « Vague N terminée · 30 s de préparation après les deux choix. ».
  - **Choix héroïque** : le disque 1 est coché, le disque 2 est ambré, et le sous-titre habituel revient.
  - **Un seul choix** : l'écran reste celui d'avant.
- **La réalité, pas seulement la règle.** Les disques ne s'affichent que si un second choix aura vraiment lieu.
  - Il faut une vague prévue par le chapitre, les règles de la v0.261 et au moins une carte héroïque encore à tirer.
  - La lecture se fait sans tirage.
- **Relance.**
  - Le bouton affiche « Relancer · Gratuit », avec une flèche circulaire à gauche et la réserve « 1/1 » à droite.
  - Une fois la relance utilisée, il affiche « Relance utilisée » et « 0/1 ».
  - L'infobulle « Remplace les offres affichées. Une relance gratuite par partie. » vaut pour les trois offres ordinaires comme pour les deux offres héroïques.
  - Le bouton, sa place, sa zone de clic et ses conditions d'affichage ne changent pas.

## Clavier

![Arrivée au choix héroïque depuis « Choisir ce bonus », avant et après](essais/choix_bonus_v0306/Clavier.png)

- **Carte active.**
  - Quand « Choisir ce bonus » ou « Voir les détails » a le focus, deux coins clairs marquent le haut de sa carte.
  - Ils sont à 10 px des bords, avec des segments de 12 px, une ombre de 4 px et un trait de 1,5 px.
  - Cela vaut dans les offres comme dans les bonus acquis.
  - Il n'y a rien pour la relance, le retour, la fermeture, ni dans une fiche.
  - Les coins suivent chaque déplacement du focus, à la souris comme au clavier, y compris le retour d'une fiche vers sa carte.
- **Passage au choix héroïque.**
  - Après un choix ordinaire fait depuis « Choisir ce bonus », le focus va sur « Voir les détails » de la première carte héroïque.
  - Entrée ouvre alors sa fiche, sans rien choisir.
  - Un clic de souris sur « Choisir ce bonus » donne aussi le focus à ce bouton, le déplacement est donc le même.
  - Un choix unique ne déplace rien.

## Maximum de PV de la forteresse

![Maçonnerie renforcée, Forteresse imprenable et Pari risqué, avant et après](essais/choix_bonus_v0306/Forteresse.png)

- **Bonus concernés** : Maçonnerie renforcée, Forteresse blindée, Forteresse imprenable et Pari risqué.
- **Au retour sur le plateau**, une pastille de 57 × 20 prend la place du libellé « Forteresse » : « +4 max » en vert, « −4 max » en cuivre.
  - Un trait de 2 px souligne les chiffres du maximum.
  - Le signal dure 1,05 s, dont 0,28 s de fondu, puis le libellé revient.
  - Le compteur affiche les PV réellement obtenus, comme avant.
- **Deux choix dans la même vague.**
  - La pastille attend la fermeture du dernier panneau.
  - Elle montre la variation totale du maximum : Maçonnerie renforcée puis Forteresse imprenable donnent « +16 max ».

## Code

- **`choice_marks.gd`** (nouveau, déclaré dans les trois listes d'export) :
  - les constantes des maquettes ;
  - les classes `CardFocus`, `RerollMark`, `ChoiceSteps` et `MaxHealthBadge`, qui reprennent tel quel le dessin des ateliers de Codex.
- **`main.gd`** :
  - les repères dans le panneau des bonus et sur la ligne de la forteresse ;
  - le suivi du focus (`gui_focus_changed`) ;
  - le déplacement du focus au passage au choix héroïque ;
  - la variation du maximum gardée jusqu'au dernier panneau (`pending_max_change`).
- **`valley_model.gd`** : `paired_bonus_choice()`, en lecture seule.

## Écarts avec les maquettes

- **Fiche d'une offre.** Les disques sont masqués dans la fiche détaillée : la maquette ne montre que la liste, et le titre de la fiche est le nom du bonus. Le sous-titre y reste vide, comme avant.
- **Relance utilisée.** La maquette ne donne que l'infobulle de la relance disponible. Une fois la relance utilisée, l'infobulle reste « La relance gratuite de cette partie a déjà servi. ».
- **Deux variations dans la même vague.** La maquette montre un seul choix ; la pastille additionne les deux variations, conformément à la consigne « garder le retour en attente jusqu'à la fermeture du dernier panneau ».
- **Signal du Pacte de sang** : pas branché dans ce lot. Seule sa pastille est reprise ici.

## Contrôles

- Régression complète : 190 suites sur 190, 1 521 335 contrôles Godot, 17 tests Python. Nouveau test `test_choice_marks_v306.gd` (977 contrôles), qui écrit tels quels les couleurs, tailles et textes des maquettes pour qu'une valeur modifiée par erreur soit vue.
  - **Carte active** : dans les deux factions, offres ordinaires et héroïques puis huit bonus acquis. Pour chaque bouton de chaque carte, les coins se posent sur la bonne carte, à 10 px des bords, et sont dessinés au-dessus d'elle. Rien pour la relance, le retour ou la fermeture, ni dans une fiche. Le focus revient sur la carte d'origine après une fiche. Un vrai parcours au clavier (Tab et flèches) déplace le focus d'une carte à l'autre, et les coins le suivent à chaque pas.
  - **Passage au choix héroïque** : Entrée sur « Choisir ce bonus » (cartes 1, 2 et 3, vagues 2 et 4, chapitres 3 et 12) choisit le bonus et place le focus sur « Voir les détails » de la première carte héroïque ; Entrée ouvre alors sa fiche sans rien choisir. Un vrai clic de souris donne le même résultat. Sans bouton de choix actif, le focus reste en place. Il vérifie aussi une relance au second écran, le choix final qui ferme le panneau, et le choix unique, qui ne déplace rien.
  - **Relance** : libellés, infobulles et réserve 1/1 ou 0/1 dans les choix ordinaires et héroïques, relance utilisée au premier ou au second écran, libellé entre la flèche et la réserve, rien dans une fiche ni sous les règles d'avant la v0.233.
  - **Deux choix** : mode normal et vague sans choix héroïque sans disques ; chapitre 3 vague 4 et chapitre 12 vague 2 avec disques, place à 24 px du titre le plus large, avant la relance, étape 1 puis 2, consigne des 30 s au premier panneau seulement, rien dans la fiche, disques gardés après une relance ; décompte désarmé pendant les deux panneaux puis 30 s après le dernier. Sans carte héroïque à tirer ou sous les règles d'avant la v0.261 : un seul choix, annoncé comme tel.
  - **Maximum de PV** : Maçonnerie renforcée (12/20 → 16/24), Forteresse blindée (20/28), Forteresse imprenable (32/32) et Pari risqué (2/20 → 1/16), dans les deux factions, par un vrai choix. Il contrôle la pastille, son libellé, sa place, le trait sous les chiffres du maximum, le libellé masqué puis rendu, et la fin à 1,05 s. Avec deux choix, la pastille attend le dernier panneau et montre « +16 max ». Rien pour la Herse.
- **Défauts introduits exprès** : 49, tous détectés. Exemples : coins à 12 px ou sous les cartes, coins qui ne suivent pas le focus, focus laissé sur le bouton de choix ou déplacé sans lui, anciens libellés de relance, réserve figée ou décalée, disques collés au titre, figés à l'étape 1, affichés sans carte héroïque à tirer ou sous les anciennes règles, consigne au second panneau, pastille dès le premier des deux choix, seul le dernier choix compté, signal qui ne s'arrête pas, libellé jamais rendu, perte en vert. Un premier passage a montré que la condition « pas dans une fiche » du suivi du focus ne servait à rien : les cartes sont déjà masquées dans une fiche. Elle a été retirée. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses cinq ateliers sont rejoués avec le jeu branché, dans les deux factions. Les 256 zones comparées (36 coins de carte, 8 coins au passage au choix héroïque, 16 boutons de relance, 20 en-têtes des deux choix, 176 images de la pastille) sont identiques au pixel près à ses images « après ».
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.305 et en v0.306.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 207 contrôles de sources (un de plus pour `choice_marks.gd`), sur un bureau caché, sans fenêtre sur l'écran du porteur. Sur 1 049 captures, 504 changent :
  - 491 seulement par le numéro de version affiché ;
  - 8 écrans de choix d'un bonus, uniquement dans l'en-tête (bouton de relance) et les coins de la première carte, qui a le focus à l'ouverture ;
  - 5 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis, roi touché ; 6 à 29 px), comme dans les versions précédentes.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures regardées** : premier et second des deux choix, relance utilisée, arrivée au choix héroïque, pastilles de gain et de perte. Planches avant/après dans `design/essais/choix_bonus_v0306/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Le parcours au clavier est contrôlé avec les actions de Godot (Tab, flèches, Entrée), pas avec un lecteur d'écran.
