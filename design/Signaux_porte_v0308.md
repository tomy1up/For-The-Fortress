# Signaux près de la porte : passage bloqué, Dernier souffle et protections restantes (v0.308)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, quatre maquettes de Codex (branche `art/codex`) :
- **Passage bloqué** : commit `e06c3792`, fiche `Visuels_Signal_Protections.md` ;
- **Dernier souffle** : commit `24707134`, fiche `Visuels_Dernier_Souffle.md` ;
- **Protections restantes** : commit `e6bbb2a5`, fiche `Visuels_Protections_Forteresse.md` ;
- **Signaux simultanés près du vol d'or** : commit `cdc81dbd`, fiche `Visuels_Cumul_Signaux_Forteresse.md`.

Branchement demandé le 6 décembre 2026 (« Oui, v0.308 »).

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. Les signaux lisent le journal du combat et l'état des protections sans les modifier.

## Passage bloqué et Dernier souffle

![Passage bloqué par la Herse ou la Muraille vivante, Dernier souffle, dans les deux factions, avant et après](essais/signaux_porte_v0308/Passage_bloque_et_Dernier_souffle.png)

- **Passage bloqué.**
  - Le signal part de l'événement réel du passage (`herse` ou `muraille`), jamais d'un écart de PV.
  - Un médaillon de 26 px montre le pictogramme de la protection qui a servi (`herse_24` ou `forteresse_16`, en 16 × 16).
  - Un anneau extérieur s'élargit de 14 à 18 px en 0,24 s.
  - Le signal dure 0,55 s, dont 0,22 s de fondu.
  - Un passage avec perte garde son seul signal : le cartouche rouge.
- **Dernier souffle.**
  - Le signal part de l'événement `dernier souffle` du bonus, une fois par mission.
  - L'icône `dernier_souffle_24` (24 × 24) est posée dans un losange doré de 36 × 36.
  - Trois étincelles montent du bord supérieur en 0,55 s.
  - Le signal dure 0,9 s, dont 0,28 s de fondu.
  - Un passage ordinaire ou la défaite après consommation ne le déclenchent pas. Le cartouche reste celui d'avant : rien quand la forteresse est sauvée.
- **Place.**
  - Le signal se pose à (+63, −18) du centre de la forteresse.
  - Il est dessiné au-dessus du plateau, comme une annotation d'écran, et sous les panneaux de l'interface.
  - Il garde sa place jusqu'à la fin du fondu.

## Près du vol d'or

![Herse et vol d'or du Crabe pilleur dans la même mise à jour, avant et après](essais/signaux_porte_v0308/Vol_d_or.png)

- **Encombrement.** Au départ du signal, son encombrement de 18 px de rayon est comparé aux pastilles de vol visibles.
- **Décalage.** S'il en touche une, le signal descend sous la plus basse des pastilles de la même colonne, à 26 px de son bord (au moins 6 px d'écart), du même côté de la forteresse.
- **Sans vol effectif,** à zéro or ou quand le Crabe est bloqué, le signal garde sa place habituelle.
- Les pastilles de vol sont celles que la vue dessine, rangée par rangée (`theft_areas`), avec la même largeur et la même place.

## Protections restantes

![Herse et Muraille vivante prêtes, utilisées, avec « Chiffres du combat » ouvert et épuisées, avant et après](essais/signaux_porte_v0308/Protections_restantes.png)

- **Cadres.**
  - Un cadre de 234 × 22 par protection acquise (Herse, puis Muraille vivante), espacé de 3 px, dans le panneau gauche.
  - Ils se placent en (22, 153), sous « Chiffres du combat », ou en (22, 274), sous le temps de combat quand les chiffres sont ouverts.
- **Contenu de chaque cadre.**
  - Le pictogramme de la protection en 16 × 16 et son nom en 12 px.
  - Un losange de 10 px par passage qu'elle peut bloquer, au pas de 13 px, le dernier à x = 220.
- **Lecture des losanges.**
  - Un losange plein est un passage encore bloquable dans la vague ; un losange vide, un passage déjà bloqué.
  - Un cadre épuisé s'assombrit et son pictogramme passe à 60 % d'opacité.
- **Infobulle.** Le survol d'un cadre donne le reste : « Herse · Peut encore bloquer 1 passage. » ou « Herse · Utilisée pour cette vague, prête pour la suivante. ».
- **Vague comptée.** Les cadres montrent la vague en cours, ou la suivante entre deux vagues.
  - La Herse est prête si `gate_wave` n'est pas cette vague.
  - La Muraille a `hv("wall")` passages, moins `wall_blocked` si `wall_wave` est cette vague.
- **Masqués** au choix de la faction, sur la vue d'ensemble, le bilan, le choix d'une spécialisation, les panneaux de bonus, la victoire et la défaite.

## Moment du signal

- **Arrivées simultanées.**
  - Plusieurs passages bloqués dans la même mise à jour donnent un seul signal : celui de la première protection qui a servi.
  - Les losanges comptent tous les passages.
- **Priorité du Dernier souffle.**
  - Il passe avant un passage bloqué de la même mise à jour.
  - Un passage bloqué pendant son signal ne l'interrompt pas.
  - Il remplace un signal de passage bloqué encore visible.
- **Fin de vague suivie d'un choix de bonus.** Le signal attend la fermeture du dernier panneau, comme les signaux de fin de vague de la v0.307.
- **Vitesse.**
  - En vitesse accélérée, les signaux sont les mêmes ; leur durée reste en temps réel.
  - Le jeu n'a pas de pause (vitesses ×1, ×2 et ×10).
- **Pas de répétition.** Aucun signal n'est rejoué sans nouveau passage, même après l'ouverture d'un panneau.
- **Nouvelle partie.** Elle efface le signal en cours ou en attente.

## Code

- **`gate_cues.gd`** (nouveau, déclaré dans les trois listes d'export) :
  - les constantes des maquettes ;
  - la lecture des événements (`read_events`) ;
  - la règle de place (`mark_place`) ;
  - l'état des protections (`protection_state`) ;
  - le signal `GateMark` et les cadres `ProtectionRows`, qui reprennent le dessin des ateliers de Codex.
- **`main.gd`** :
  - après chaque mise à jour du combat, la lecture du passage bloqué et du Dernier souffle ;
  - la mise en attente pendant les panneaux de choix (`_queue_wave_cues`, `_play_wave_cues`) ;
  - le rafraîchissement des cadres dans `_update_interface` ;
  - l'effacement à la remise à zéro.
- **`valley_view.gd`** : `theft_areas()` donne les cadres des pastilles de vol visibles ; `_draw_thefts` s'en sert, sans changement de rendu.

## Écarts avec les maquettes

- **Arrivées simultanées.** Les maquettes montrent des passages isolés. Le jeu montre un seul signal par mise à jour, celui de la première protection, et donne la priorité au Dernier souffle.
- **Place de repli sur le bord opposé.**
  - Elle n'est pas nécessaire aujourd'hui : sur les 200 missions, la forteresse occupe l'une de deux places.
  - La place habituelle et celle sous une pastille de vol tiennent toujours dans la zone de carte, hors des panneaux, de la jauge et de la pastille des réparations. Le test le vérifie.
- **Fin de vague suivie d'un choix.** Elle n'est pas montrée par les maquettes. Le signal attend le retour sur le plateau.
- **Infobulle d'une protection utilisée.** La maquette propose seulement d'indiquer le reste ; le texte retenu est « Utilisée pour cette vague, prête pour la suivante. » (habillage de prototype à confirmer).
- **Dernier souffle de la Horde.** Il relève aussi le maximum de 6 PV. Aucune pastille du maximum ne s'y ajoute : le losange doré reste le seul signal, comme dans la maquette.

## Contrôles

- Régression complète : 192 suites sur 192, 1 525 992 contrôles Godot, 17 tests Python. Nouveau test `test_gate_cues_v308.gd` (3 005 contrôles), qui écrit tels quels les couleurs, tailles, places et durées des maquettes pour qu'une valeur modifiée par erreur soit vue. Les passages passent par le vrai `_process` du jeu, dans les deux factions.
  - **Passage bloqué** : la Herse bloque un passage sans perte, signal à (+63, −18), ni cartouche ni souverain touché, fin à 0,55 s ; le passage suivant fait perdre un PV et ne montre que le cartouche. La Muraille vivante relance le signal à chaque passage bloqué, puis plus rien une fois épuisée.
  - **Arrivées simultanées** : Herse et Muraille ensemble (signal de la Herse, deux protections comptées), deux passages bloqués par la Muraille (un signal, deux losanges vides), un passage bloqué et un passage avec perte (signal et cartouche).
  - **Dernier souffle** : passage ordinaire jusqu'à 1 PV sans signal ; sauvetage à 11 PV en Alliance, au maximum relevé de 6 en Horde ; losange doré à (+63, −18), pas de cartouche, fin à 0,9 s ; défaite après consommation sans signal. Priorité : avec la Herse dans la même mise à jour, le Dernier souffle ; un blocage pendant son signal le garde ; après un blocage, il le remplace.
  - **Vol d'or** : Herse et Crabe pilleur ensemble, signal sous la pastille de vol à 26 px (au moins 6 px d'écart), place gardée jusqu'au fondu ; sans or ou Crabe bloqué le premier (ordre inverse), place habituelle ; sans Herse, cartouche et vol seuls ; deux vols à 0,3 s d'écart, deux pastilles, la seconde 28 px plus haut, la première effacée à 1,2 s. Règle de place vérifiée aussi sur des pastilles posées à la main (autre côté, au-dessus ou au-dessous sans contact, contact au bord).
  - **Places** : sur les 200 missions, la place habituelle et celle sous une pastille de vol tiennent dans la zone de carte, hors des panneaux, de la jauge et de la pastille des réparations ; deux places de forteresse.
  - **Protections restantes** : chaque propriété des cadres (place, taille, teintes, bord, pictogramme, libellé, losanges, infobulle) sans bonus, Herse seule, Muraille seule, pleines, Herse utilisée, chiffres ouverts puis refermés, épuisées, entre deux vagues et à la vague suivante ; cadres gardés tant que rien ne change ; partie inchangée ; cadres masqués sur la vue d'ensemble, le bilan, le choix d'une spécialisation, les panneaux de bonus, la victoire et la défaite.
  - **Fin de vague suivie d'un choix, vitesse, remise à zéro** : signal de la Herse ou du Dernier souffle gardé sous le panneau de choix, puis joué au retour ; même signal en vitesse ×10, durée en temps réel ; rien n'est rejoué sans nouveau passage, même après un panneau ; une nouvelle partie efface le signal en cours et en attente.
- **Défauts introduits exprès** : 85, tous détectés. Exemples : place à (+60, −18), encombrement de 14 px, repli à 20 px, pas de repli ou repli compté de l'autre côté, blocage de 0,8 s, pictogrammes inversés, Dernier souffle aussi court qu'un blocage, étincelles immobiles, dernière protection au lieu de la première, journal relu depuis le début, Herse toujours prête, Muraille sans recharge, vague suivante non lue, cadres collés ou refaits sans changement, losanges remplis par la droite, signal perdu au choix, blocage prioritaire sur le Dernier souffle, cadres pendant le choix d'un bonus ou au bilan, signal gardé à la remise à zéro. Un premier passage en a laissé passer deux (signal animé au repos, repli déclenché sans contact) : le test a été complété. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses quatre ateliers sont rejoués avec le jeu branché, dans les deux factions ; les signaux sont déclenchés par le vrai `_process` du jeu, puis figés aux âges de ses images. Les 164 zones comparées (50 du passage bloqué, 38 du Dernier souffle, 50 des signaux simultanés, 26 des protections restantes) sont identiques au pixel près à ses images « après ». Le vrai `_process` déclenche aussi la réaction existante du souverain touché, que ses ateliers ne passaient pas : elle est remise au repos après chaque arrivée.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.307 et en v0.308.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 209 contrôles de sources (un de plus pour `gate_cues.gd`), sur un bureau caché, sans fenêtre sur l'écran du porteur. Sur 1 049 captures, 496 changent :
  - 490 seulement par le numéro de version affiché ;
  - 6 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis, souverain touché ; 9 à 39 px), comme dans les versions précédentes.
  Aucune capture du paquet ne montre ces signaux ni ces cadres : ils sont comparés aux images de Codex par ses ateliers rejoués.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures regardées** : passage bloqué et Dernier souffle dans les deux factions, Herse près du vol d'or, protections restantes. Planches avant/après dans `design/essais/signaux_porte_v0308/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Avec « Chiffres du combat » ouvert et les deux protections, le second cadre s'arrête 1 px au-dessus de la consigne du panneau, comme dans la maquette.
- Une carte future qui placerait la forteresse ailleurs devra vérifier la place du signal (le test le signalera).
