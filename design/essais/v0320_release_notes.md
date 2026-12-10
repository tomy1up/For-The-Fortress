# Prototype v0.320 — Hiver éternel, capacités dans la prévision, dégâts de passage groupés et prochain rang d'un talent

- **Hiver éternel** (offre héroïque H-05) : le détail montre la distance parcourue en 5 s par le même ennemi, en trois bandes : vitesse de base, Hiver éternel dès l'entrée (×0,7), Hiver éternel et ralentissement (×0,42). Les facteurs sont ceux de la règle du combat (×0,8 et ×0,48 avec les règles d'avant la v0.261). Une note rappelle qu'Hiver éternel s'applique aussi aux champions Insensibles.
- **Prévision de vague** : la Gardienne (« Protège », avec son bouclier), Gueule-de-Vase (« Soin · eau ») et le Revenant (« Relève ») ont leur repère de capacité, comme les attaquants des biomes depuis la v0.311. Pictogramme seul quand la menace prend la place.
- **Dégâts de passage** : quand plusieurs ennemis arrivent ensemble, la bulle au-dessus de la forteresse garde « −N PV » à gauche et montre le pictogramme des ennemis et « ×N » à droite, à la place de « · N passés ». Une arrivée isolée ne change pas.
- **Écran des talents** : la fiche du talent consulté sépare la description, un bandeau « Prochain rang » avec les gains du rang suivant (plus clair quand le rang est disponible) et le coût ou ce qui bloque l'investissement. Sans rang suivant, la fiche ne change pas.

**Aucune règle ni valeur de jeu ne change.** Les quatre repères lisent les valeurs du jeu.

Maquettes de Codex acceptées pour le prototype par le porteur le 9 décembre 2026 (`16f48775`, `89d760cc`, `e9b3406f`, `261cc9d7`), branchées dans cette version à sa demande. Toutes les maquettes de Codex acceptées sont maintenant branchées. Fiche : `design/Reperes_v0320.md`.

## Contrôles

- Régression complète : 205 suites sur 205, 2 073 631 contrôles Godot, 17 tests Python. Deux nouveaux tests écrivent telles quelles les valeurs des quatre maquettes, dans les deux factions :
  - `test_offer_sheet_v320.gd` (335 contrôles) : Hiver éternel ;
  - `test_marks_v320.gd` (2 386 contrôles) : capacités, bulle de groupe, prochain rang.
- Suites adaptées au nouveau comportement :
  - `test_forecast_marks_v311.gd` (402 565 contrôles) balaye désormais aussi la Gardienne, Gueule-de-Vase et le Revenant dans les prévisions des 200 missions, en Normal et en Héroïque ;
  - `test_offer_sheet_v313.gd` (38 919) et `test_offer_sheet_v319.gd` (32 974) attendent l'aperçu d'Hiver éternel ;
  - `test_board_markers_v293.gd` et `test_breach_feedback.gd` attendent « ×N ».
- **Hiver éternel égal au combat** : pour chacun des 19 types d'ennemis, dans les deux factions, avec les règles actuelles et celles d'avant la v0.261 (76 cas), les distances que le combat fait parcourir en 5 s donnent exactement les rapports affichés (×0,7 et ×0,42 ; ×0,8 et ×0,48). Le ralentissement seul donne ×0,6. Un champion Insensible n'est ralenti que par l'hiver. Les 28 distances de l'atelier de Codex passent sur le jeu branché.
- **Prévision** : missions 11 (Gardienne), 51 (Gueule-de-Vase) et 197 en Héroïque (Revenant), dans les deux factions. Repère entier, puis pictogramme seul avec la forteresse à 1 PV (6 cas). Le bouclier n'apparaît que pour la Gardienne, y compris sur un cadre réutilisé d'une ligne à l'autre.
- **Bulle** : texte, largeur et place du filet, du pictogramme et du nombre pour une ou plusieurs arrivées (5 groupes de 2 à 12 arrivées). Les 10 scénarios de l'atelier de Codex (arrivée isolée, groupe, groupe avec arrivée bloquée, arrivée bloquée, arrivées fatales) passent sur le jeu branché.
- **Prochain rang** : les 882 fiches de l'atelier (deux factions, sept profils, huit états). 100 bandeaux, dont 95 en 14 px, 2 en 13 px et 3 en 11 px ; chaque taille est la plus grande qui tient, calculée indépendamment. Fiche d'origine pour les rangs maximum et la sauvegarde à vérifier. Bandeau retiré en passant à un rang maximum, mis à jour après un investissement. Fiche d'origine quand rien ne tient, même en 11 px (cas construit). Le profil n'est jamais modifié par la lecture.
- **Défauts introduits exprès** : 89. 87 sont détectés. Les deux autres ne peuvent rien changer à l'écran : le titre « Prochain rang » tient toujours sur une ligne, plus basse que celle des gains, et un libellé ignore déjà la souris par défaut.
- **Comparaison aux maquettes** : les quatre ateliers de Codex, rejoués avec le jeu branché dans les deux factions, donnent 64 images identiques au pixel près à ses maquettes rejouées sur la v0.319 (8 d'Hiver éternel, 24 de capacités, 20 de passages, 12 de talents).
- **Paquet Windows** : 1 050 cas sans erreur, 1 219 contrôles de sources. Sur 1 049 captures comparées à la v0.319 :
  - 475 sont identiques ;
  - 555 ne changent que par le numéro de version ;
  - 12 écrans des talents montrent le bandeau ;
  - 4 bulles de passage montrent « ×N » ;
  - 3 diffèrent par une image d'animation d'un ennemi ; deux d'entre elles variaient déjà entre la v0.318 et la v0.319.
- **Régression visuelle du combat sur le jeu exporté** : 251 captures. Seuls les deux écrans des talents changent, par le bandeau du prochain rang : leurs références sont mises à jour, puis confirmées par une nouvelle capture. Aucune fenêtre du jeu n'est apparue sur le bureau du porteur.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes ; ils restent des habillages de prototype à confirmer.
- Avec les règles d'avant la v0.261, la fiche d'Hiver éternel montre ×0,8 alors que la description du bonus dit « 30 % » (question O-032).
- La bulle de groupe n'a pas été essayée en partie réelle sur une carte dense.
