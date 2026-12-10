# Bonus acquis : protections, Dernier souffle et or versé (v0.305)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, cinq maquettes de Codex (branche `art/codex`) :
- **Dernier souffle** : commit `e999b439`, fiche `Visuels_Etat_Dernier_Souffle.md` ;
- **Protections de la forteresse** : commit `408e6724`, fiche `Visuels_Protections_Bonus_Acquis.md` ;
- **Versements d'or** : commit `6ad58132`, fiche `Visuels_Versements_Bonus_Acquis.md` ;
- **États avec les pictogrammes intégrés** : commit `a9f28ece`, fiche `Visuels_Etats_Bonus_Acquis_v0298.md` ;
- **États dans les fiches détaillées** : commit `001bbdc7`, fiche `Visuels_Etats_Fiches_Bonus_v0298.md`.

Branchement demandé le 6 décembre 2026 (« Oui, v0.305 »). Les deux dernières maquettes précisent les trois premières : c'est leur version qui est branchée.

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. L'état affiché se lit dans la mission, sans la modifier.

## Liste des bonus acquis

![Herse, Muraille vivante et Dernier souffle, avant et après](essais/bonus_acquis_v0305/Liste.png)

- **Herse (R-47) et Muraille vivante (H-11)** : un cadre de 22 px, à 5 px au-dessus du bouton « Voir les détails ».
  - Un losange de 10 px par protection, au pas de 13 px : plein si la protection est encore disponible pour la vague, vide si elle est consommée.
  - Le cadre reste vert tant qu'il reste une protection. Il devient sombre quand toutes sont consommées.
  - Pendant la préparation et entre deux vagues, les losanges montrent la réserve de la vague suivante.
  - La capacité de la Muraille se lit dans la mission : cinq protections, trois sous les règles d'avant la v0.261.
- **Dernier souffle (R-53)** : « Disponible » dans un cadre vert, puis « Utilisé » dans un cadre gris dès qu'il a sauvé la forteresse. L'état se lit dans `last_stand_used` : il ne redevient disponible qu'avec une nouvelle mission.
- **Pas de pictogramme dans ces cadres.** La colonne de la carte montre déjà celui de l'effet.
- **Survol.** Il donne l'état en toutes lettres : « Protections restantes : 3 / 5 · Réserve par vague. », « Dernier souffle disponible dans cette mission. » ou « Dernier souffle utilisé dans cette mission. ».
- **Portée.** Son texte s'arrête 3 px au-dessus du cadre, avec une police réduite si besoin. Les textes actuels tiennent sans changement.
- **Or versé.**
  - Trésor de guerre (R-42) affiche « 100 or versés ».
  - Fortune royale (R-59) affiche « 150 or versés », avec « Prix −20 % » sur sa propre ligne.
  - Le montant vient de `bonus_gold_change` et ne change pas après une dépense.
- **Offres inchangées.** Aucun repère, et elles annoncent toujours « +100 or » et « +150 or ».

## Fiches détaillées

![États dans les fiches de la Herse, de la Muraille vivante et du Dernier souffle, avant et après](essais/bonus_acquis_v0305/Fiches.png)

- **Place.** Le même état s'affiche à côté du titre, 16 px après la fin du texte. Il porte le pictogramme de l'effet à 16 px, atténué une fois l'effet épuisé.
- **Largeurs** : 42 px pour la Herse, 94 px pour la Muraille à cinq protections, 102 px pour le Dernier souffle.
- **Survol** identique à celui de la liste.
- **Focus.** Il revient toujours au bouton qui a ouvert la fiche.
- **Fiches des offres** : pas de repère.

## Code

- **`bonus_icons.gd`** :
  - `acquired_state`, en lecture seule. Elle utilise la même source que le compteur de combat proposé par Codex : `gate_wave`, `wall_wave`, `wall_blocked`, `hv("wall")` et `last_stand_used`.
  - `state_tooltip` et `state_width`.
  - La classe `StateChip`, qui reprend tel quel le dessin des ateliers de Codex.
- **`main.gd`** :
  - un repère par carte et un pour la fiche ;
  - la portée arrêtée au-dessus du cadre ;
  - la ligne « N or versés ».

## Écarts avec les maquettes

- **Survol dans la liste.** Le repère de la liste de l'atelier ne réagissait pas à la souris. La maquette des protections le permettait (« le contrôle de survol peut indiquer le nombre de protections restantes »). Le repère de la liste reprend donc le survol de la fiche et laisse passer le clic.
- **Versions successives.** Le Dernier souffle de la liste mesure 90 px, sans pictogramme, comme dans la maquette `a9f28ece`, et non 104 px avec pictogramme (`e999b439`). Dans les fiches, la place suit `001bbdc7` (à côté du titre), qui remplace la place sous la description prévue par `e999b439` et `408e6724`.
- **Libellé du Dernier souffle.** Comme dans l'atelier, sa zone prend sa taille minimale, calculée avant la police de 13 px. Le texte tient dans le cadre, et le rendu est identique à celui de la maquette.
- **Compteur des protections en combat** (`Visuels_Protections_Forteresse.md`) : pas branché dans ce lot. La même fonction d'état lui servira.

## Contrôles

- Régression complète : 189 suites sur 189, 1 520 357 contrôles Godot, 17 tests Python. Nouveau test `test_bonus_states_v305.gd` (2 552 contrôles), qui écrit tels quels les couleurs, tailles et textes des maquettes pour qu'une valeur modifiée par erreur soit vue.
  - **Lecture de l'état** : préparation, vague en cours, entre deux vagues et nouvelle mission ; recharge de la Herse et de la Muraille à chaque vague ; Muraille à trois protections sous les règles d'avant la v0.261 (49 px dans la liste, 68 px dans la fiche) ; Dernier souffle « Utilisé » jusqu'à la mission suivante. L'état est lu sans rien changer à la mission.
  - **Liste** : deux factions, trois cartes et huit cartes, avant et après le Dernier souffle. Pour chaque repère : place 27 px au-dessus du bouton, taille, couleurs du cadre, losanges pleins et vides, libellé, pas de pictogramme, infobulle et nom accessible, dans la carte sans chevaucher le texte, la portée arrêtée 3 px au-dessus. Un vrai clic sur le bouton de détail ouvre toujours la fiche. Toutes les dispositions de 3 à 8 cartes, à chaque défilement.
  - **Fiches** : réserve pleine, partielle et épuisée ; repère 16 px après le titre, largeurs de 42, 94 et 102 px, pictogramme de 16 px atténué une fois l'effet épuisé, survol, focus rendu au bouton d'origine ; aucun repère dans la fiche du Trésor de guerre.
  - **Or versé** : un vrai choix de bonus crédite 100 et 150 or ; rouvrir la liste ne crédite rien ; le montant ne change pas après un achat ; la fiche de Fortune royale est inchangée.
  - **Offres** : aucun repère, « +100 or » et « +150 or », ni dans la liste ni dans les fiches.
- `test_bonus_icons_v297.gd` attend désormais « 100 or versés » et « 150 or versés » sur les cartes acquises (18 905 contrôles).
- **Défauts introduits exprès** : 40, dont 39 détectés. Exemples : Herse jamais consommée, Muraille jamais rechargée ou à capacité fixe, Dernier souffle toujours disponible, repère pour Trésor de guerre, infobulle incomplète ou inversée, cadre à 4 px du bouton, losanges au pas de 12 px, Dernier souffle à 104 px, pictogramme dans la liste ou jamais atténué, mauvaises couleurs, repère qui capte le clic ou ignore la souris, repère refait à chaque image, repère dans les offres, portée non raccourcie, remise de Fortune royale effacée, or lu dans le trésor courant, consultation qui crédite l'or. Le seul non détecté, l'arrondi de la largeur du titre, ne change rien aujourd'hui : les largeurs mesurées sont déjà entières. Il reste, comme dans l'atelier de Codex. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses deux ateliers sont rejoués avec le jeu branché, dans les deux factions. Les 68 zones comparées (24 repères de liste, 8 lignes d'or, 18 repères de fiche et 18 titres) sont identiques au pixel près à ses images « après ».
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.304 et en v0.305.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 206 contrôles de sources, sur un bureau caché, sans fenêtre sur l'écran du porteur. Aucun nouveau fichier n'est à déclarer. Sur 1 049 captures, 496 changent :
  - 492 seulement par le numéro de version affiché ;
  - 4 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis ; 7 à 52 px), comme dans les versions précédentes.
  - Aucune capture du paquet ne montre ces cinq bonus parmi les bonus acquis : le rendu de ce lot est vérifié dans les sources, pas dans le jeu exporté.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures regardées** : liste dense de la Horde après le Dernier souffle, liste de l'Alliance avant la première vague, en-têtes des fiches. Planches avant/après dans `design/essais/bonus_acquis_v0305/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Aucune capture du paquet Windows ne montre ces cinq bonus parmi les bonus acquis. Le rendu est vérifié dans les sources (test et ateliers de Codex rejoués), pas dans le jeu exporté.
- Le nom accessible des repères est contrôlé par sa propriété (`accessibility_name`), pas avec un lecteur d'écran.
