# Prototype v0.305 — Bonus acquis : protections, Dernier souffle et or versé

- **Protections dans la liste des bonus acquis** : la Herse et la Muraille vivante montrent un losange par protection, dans un cadre de 22 px posé 5 px au-dessus de « Voir les détails ». Un losange est plein tant que la protection reste disponible pour la vague, vide une fois consommée ; le cadre devient sombre quand toutes le sont. Entre deux vagues, les losanges montrent la réserve de la vague suivante.
- **Dernier souffle** : « Disponible » dans un cadre vert, puis « Utilisé » dans un cadre gris dès qu'il a sauvé la forteresse, jusqu'à la mission suivante.
- **Or versé** : Trésor de guerre affiche « 100 or versés » et Fortune royale « 150 or versés » (avec « Prix −20 % ») une fois acquis. Les offres annoncent toujours « +100 or » et « +150 or ».
- **Fiches détaillées** : le même état s'affiche à côté du titre, avec le pictogramme de l'effet, atténué une fois l'effet épuisé.
- **Survol** : l'état en toutes lettres (« Protections restantes : 3 / 5 · Réserve par vague. », « Dernier souffle utilisé dans cette mission. »).

**Aucune règle ni valeur de jeu ne change** : l'état se lit dans la mission sans la modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`e999b439`, `408e6724`, `6ad58132`, `a9f28ece`, `001bbdc7`), branchement demandé le 6 décembre. Fiche : `design/Bonus_acquis_etats_v0305.md`.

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
