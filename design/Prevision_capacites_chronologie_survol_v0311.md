# Prévision de vague : capacités des biomes, chronologie et survol croisé (v0.311)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, trois maquettes de Codex (branche `art/codex`) :
- **Capacités des attaquants des biomes** : commit `28e99ec5`, fiche `Visuels_Capacites_Biomes_Prevision.md` ;
- **Chronologie des groupes** : commit `fa26ce63`, fiche `Visuels_Chronologie_Prevision.md` ;
- **Survol croisé des entrées** : commit `6c76c7ec`, fiche `Visuels_Survol_Prevision_Entrees.md`.

Branchement demandé le 7 décembre 2026 (« Prévision des biomes »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. La prévision lit la partie sans la modifier ; sa hauteur, ses lignes, ses infobulles et ses puces d'entrée restent celles de la v0.310.

## Capacités des attaquants des biomes

![Bouquetin, Golem, Scorpion, Taupe, Crabe et Crabe à 1 PV de forteresse, avant et après](essais/prevision_v0311/Capacites_biomes.png)

- **Repères.** Un cadre sur la ligne du groupe, au bord droit, à la hauteur de la menace :
  - Bouquetin des crêtes : « Charge » (`si_rapides_16`) ;
  - Golem de magma : « 2 Braises » (`explosion_mort_24`, nombre lu dans `Attackers.EMBERS`) ;
  - Scorpion des dunes : « Vitesse ×2 » (pictogramme de la Tempête de sable, 1 + `Attackers.STORM_RATE`), seulement sur une carte avec la Tempête de sable ;
  - Taupe des galeries : « Sous terre » (`biome_mines_24`) ;
  - Crabe pilleur : « Vole 20 or » (`or_16`, `Attackers.CRAB_THEFT`).
- **Cadre.** 18 px de haut à y = 20 de la ligne, bord de 1 px, coins de 4 px ; pictogramme 14 × 14 en (3, 2) ; texte en 10 px à x = 20, 6 px après lui. Fond et bord partent de `172b26` et `3d594f` et prennent 10 % et 35 % de la teinte de l'attaquant.
- **Place.** La menace garde la priorité : si le cadre entier laisse moins de 6 px après elle (« −1 PV · Défaite » à 1 PV de forteresse), seul le pictogramme reste, dans un cadre de 20 px ; s'il ne tient pas non plus, rien n'est affiché et la règle reste au survol.
- **Survol.** Le cadre laisse passer la souris : l'infobulle du groupe garde la règle complète.
- **Hors périmètre.** Les repères de la Gardienne, de Gueule-de-Vase et du Revenant (maquette `89d760cc`, `Visuels_Capacites_Prevision.md`) ne sont pas branchés : cette maquette est encore soumise au porteur.

## Chronologie des groupes

![Mission 1 à ×1 et ×2, mission 124 à trois entrées, mission 197 Héroïque à cinq groupes, avant et après](essais/prevision_v0311/Chronologie.png)

- **Quand.** Dès deux groupes ; rien avec un seul groupe.
- **Échelle commune.** La plus tardive des dernières apparitions, arrondie aux 5 s supérieures (5 s au moins). Libellé « Apparitions · 0–N s » en 10 px (`a8c0b5`), aligné à droite en (64, 28) sous le titre ; N est l'échelle divisée par la vitesse choisie, à la demi-seconde la plus proche depuis la vitesse minimale ×1,5 (24 décembre 2026) : passer de ×1 à ×2 change le libellé, pas la place des groupes.
- **Pistes.** Au bas de chaque ligne (y = hauteur de la ligne − 1), à x = 51 : fond de 229 × 2 px (`2d4740`), intervalle de la première à la dernière apparition en 4 px, apparitions en carrés de 4 × 4, un seul point quand les deux horaires sont égaux. Couleur du groupe éclaircie de 38 % vers `f0deaa`. Les horaires exacts restent dans l'infobulle.

## Survol croisé des entrées

![Puce survolée, nom de groupe survolé, cartouche du plateau survolé](essais/prevision_v0311/Survol_croise.png)

- **Puce « Entrée N » survolée** : le plateau éclaire son seul trajet, et cette puce se remplit.
- **Nom du groupe survolé** : comme avant, tous ses trajets ; ses puces se remplissent, pas celles des autres groupes.
- **Cartouche d'une entrée survolé sur le plateau** : les puces de cette entrée se remplissent dans tous les groupes.
- **Puce remplie** : couleur de son entrée, filet éclairci de 20 %, texte `10271f`. Le style de repos revient dès que le pointeur sort.
- Inchangé sur les cartes à une seule entrée et les vagues à un seul groupe (pas de puce).

## Code

- **Nouveau `forecast_marks.gd`**, déclaré dans les trois listes d'export : valeurs des maquettes, `ability` (repère d'un groupe, lu dans le modèle), `scale_end`, `scale_text`, `span` et `track_color` (chronologie), `fill_chip` (puce remplie), et les nœuds `Ability` et `Track`.
- **`main.gd`** : la prévision crée un repère et une piste par ligne et le libellé de l'échelle ; `_update_wave_forecast` les place, puis `_focus_forecast_chips` applique le survol croisé.
- **Tests** : nouveau `test_forecast_marks_v311.gd`.

## Écarts avec les maquettes

- **Combinaisons.** Les trois maquettes ont été faites séparément. Ensemble (habillage de prototype à confirmer), le repère de capacité reste au-dessus des puces et de la piste, sur la même ligne ; aucune maquette ne les montre ensemble.

![Repères, pistes et puces dans la même prévision](essais/prevision_v0311/Ensemble.png)

- **Libellé de l'échelle.** Comme dans la maquette, Godot l'agrandit de 13 px à la hauteur minimale de sa police.
- **Titre et échelle.** Quand le titre est long (« Prochaine vague · 18 ennemis »), la ligne de l'échelle entre de quelques pixels dans la zone des jambages du titre. Les lettres ne se touchent pas : l'échelle commence sous la ligne de base du titre, et la partie du titre au-dessus d'elle (« 8 ennemis ») n'a pas de jambage. Le contrôle de lisibilité de la v0.291, qui compare des lignes entières, écarte ce seul couple ; `test_forecast_marks_v311.gd` vérifie la règle lettre par lettre dans les 8 000 prévisions.
- **Point survolé.** Les lignes, les cartouches du plateau et le survol croisé lisent le même point (celui donné, sinon la souris).

## Contrôles

- Régression complète : 195 suites sur 195, 1 916 795 contrôles Godot, 17 tests Python. Nouveau test `test_forecast_marks_v311.gd` (386 225 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des maquettes, dans les deux factions, sur les vraies prévisions du jeu.
  - **Capacités** : Bouquetin (mission 31), Golem (71), Scorpion avec et sans Tempête de sable (111), Taupe (131), Crabe (171), témoin sans repère (1) ; Crabe à 1 PV de forteresse (pictogramme seul, « Défaite » écrit en entier), puis cadre entier revenu ; place du repère selon la longueur de la menace (cadre entier, pictogramme seul, rien) ; aucun repère pour les 14 autres profils, Braise comprise ; règle complète gardée dans l'infobulle.
  - **Chronologie** : un groupe (rien), quatre groupes à ×1, ×2 et ×10 (libellé mis à jour, pistes à la même place, panneau de même hauteur), trois entrées (mission 124), cinq groupes en Héroïque (197) ; échelle et positions recalculées indépendamment.
  - **Survol croisé** : hors du panneau, puce de chaque groupe (son seul trajet), nom du groupe (ses puces seulement, même si l'autre groupe partage ses entrées), cartouche de chacune des trois entrées (toutes les puces de l'entrée), pointeur sorti (style de repos), cartes à deux entrées, à un seul groupe et à une seule route ; partie inchangée.
  - **Toutes les prévisions de la campagne** : 8 000 (200 missions, deux factions, Normal et Héroïque, dix vagues) : repère sur la bonne ligne et jamais sur la menace, pistes dans leur ligne et sous les puces, hauteur du panneau inchangée, aucune puce remplie sans survol.
- **Défauts introduits exprès** : 65, tous détectés. Exemples : cadre à y = 22 ou de 20 px, texte en 11 px, 4 px seulement après la menace, teintes échangées, fond sans teinte, Scorpion annoncé sans tempête, une seule Braise, vol de 10 or, Golem lu sur la Braise, pictogramme seul jamais utilisé, repère gardé sans place, échelle au pas de 10 s ou sans minimum, libellé sans la vitesse, horaires tronqués, piste à x = 50 ou sans décalage, chronologie dès un groupe, libellé à la hauteur de la police par défaut, puce survolée ignorée, groupe survolé qui remplit tous les groupes, cartouche limité au premier groupe, survol croisé absent. Un premier passage de 64 défauts en a montré deux sans effet visible (Braise traitée comme le Golem : sans teinte, la fonction s'interrompt et n'affiche rien ; puces cachées remplies : leur style est remis avant qu'elles réapparaissent), remplacés. Il a aussi montré que le test donne toujours le point survolé : les lignes, les cartouches et le survol croisé lisent désormais un même point (celui donné, sinon la souris), et deux défauts le vérifient. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Lisibilité** : la régression a signalé, dans `test_readability_v291.gd`, que la ligne de l'échelle touche celle d'un titre long (« Prochaine vague · 18 ennemis », 45 × 3 px). Les lettres ne se touchent pas : l'échelle commence sous la ligne de base du titre (y = 28 dans les deux cas) et le titre n'a pas de jambage au-dessus d'elle. Ce couple est écarté du contrôle par lignes entières et vérifié lettre par lettre dans les 8 000 prévisions.
- **Comparaison aux images de Codex** : ses trois ateliers sont rejoués avec le jeu branché, dans les deux factions, les repères des deux autres maquettes masqués. Les 42 prévisions, comparées en entier, sont identiques au pixel près à ses images « après » : 16 pour les capacités, 10 pour la chronologie, 16 pour le survol (le plateau éclairé aussi : à l'écran, seul le numéro de version change). Un premier passage a montré le libellé de l'échelle 3 px trop bas (sa hauteur suivait la police par défaut) : corrigé, et le test le vérifie.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.310 et en v0.311.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 211 contrôles de sources (un de plus : `forecast_marks.gd`), sur bureau caché. Sur 1 049 captures, 500 changent : 484 par le seul numéro de version, 15 par la chronologie de la prévision (pistes et échelle ; trois montrent aussi une variation d'animation déjà connue), 1 par une variation d'animation seule (victoire, 5 px). Aucune capture du paquet ne montre de repère de capacité ni de survol croisé : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251/251 références inchangées.
- **Captures regardées** : les 42 prévisions rejouées, les combinaisons sans maquette (planche `Ensemble.png`) et les 16 captures du paquet qui changent au-delà du numéro de version. Planches dans `design/essais/prevision_v0311/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les textes des repères sont ceux des maquettes (habillage de prototype à confirmer).
- L'infobulle de la Taupe dit toujours « intouchable » sous terre ; la remarque de Codex (une malédiction déjà posée continue) n'est pas reprise dans ce lot.
