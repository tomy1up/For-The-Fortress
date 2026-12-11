# Prototype v0.322 — Horaires par entrée, noms des défenseurs et Sceau des anciens

- **Horaires par entrée** : au survol d'une entrée, les pistes de la prévision montrent quand cette entrée lâche chaque ennemi. Une puce d'entrée agit sur sa ligne, un cartouche d'entrée du plateau sur toutes les lignes. Le trait de la piste s'assombrit, et chaque apparition par cette entrée prend un repère à sa couleur.
- **Noms des défenseurs** : dans le détail des offres, les noms des défenseurs tiennent sur une ligne (194 px au lieu de 149). Les valeurs se décalent à droite. Les sept noms qui passaient sur deux lignes, du Pyromancien humain au Chef de guerre vétéran, n'en prennent plus qu'une.
- **Sceau des anciens près du panneau du boss** : quand le cadre du rappel scellé manque de place, il perd « Rappel · » et garde « Scellé ». C'est le cas pour huit missions en Héroïque, de la 142 à la 158.
- **Sceau des anciens dans l'offre H-04** : le détail de l'offre montre ses effets sur la mission dans des cadres :
  - l'affixe rappelé annulé ;
  - les PV de l'attaquant rappelé, avant et après (« 181 → 73 PV » pour la Horde en mission 113) ;
  - le gain de dégâts de vos défenseurs.
  
  Sous les cadres, l'affixe du biome est rappelé comme toujours actif.

**Aucune règle ni valeur de jeu ne change.** Les quatre repères lisent la partie sans la modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 10 décembre 2026 (`f58451d1`, `1671ac6e`, `5516b622`, `450658d4`), branchées à sa demande après l'audit de la boîte de Codex. Fiche : `design/Reperes_v0322.md`.

## Contrôles

- Régression complète : 207 suites sur 207, 2 131 463 contrôles Godot, 17 tests Python.
- **Nouveau test `test_mock_ups_v322.gd`** (40 025 contrôles), dans les deux factions :
  - **horaires** : les 200 missions en Normal et en Héroïque, chaque vague, comparées à la prévision (nombre, premier et dernier horaire, ordre, entrées) ; survol des lignes, des puces et des cartouches du plateau pour les missions 197 (vague 7, Héroïque) et 131 (vague 3), aux vitesses 1 et 2 ; retour au repos ; partie inchangée ; une seule entrée et un seul groupe ;
  - **noms** : chaque défenseur de la faction aux niveaux 1 et 4, dans chaque offre qui le concerne, comme l'atelier de Codex ;
  - **Sceau près du boss** : les 280 scènes de l'atelier, dont les 16 compactes (huit missions, deux factions), et l'en-tête des missions 142 et 158 à l'arrivée du boss ;
  - **fiche du Sceau** : valeurs des missions 21 à 200 avec les règles actuelles et d'avant la v0.261, comparées aux PV donnés par le moteur à l'apparition et au gain de dégâts du combat ; fiches des missions 31, 32 et 113, sans défenseur concerné, sans affixe du biome ; les autres offres sont inchangées.
- **Suites adaptées** : `test_offer_sheet_v313.gd` (38 414 ; tous les noms du jeu sur une ligne, un nom fictif plus long passe encore à la ligne) et `test_mission_marks_v312.gd` (10 164).
- **Défauts introduits exprès** : 58. Le premier passage en a détecté 56.
  - Le retrait des repères d'un survol à l'autre, sans mise à jour entre deux, n'était pas contrôlé. Il l'est maintenant, et ce défaut est détecté.
  - Le dernier défaut ne peut rien changer en partie : il relève des horaires sur une carte à un seul trajet du réseau, et aucune carte n'en a. Les cartes à une entrée n'ont pas de réseau, les autres en ont au moins deux.
- **Comparaison aux maquettes** : les quatre ateliers de Codex rejoués sur la v0.321, puis avec le jeu branché en vérification seule. Toutes leurs vérifications passent avec les mêmes nombres : 174 horaires et 52 retours au repos, 3 638 valeurs de défenseurs (nom le plus long : 191 px), 280 scènes du Sceau dont 16 compactes, 8 fiches du Sceau.
  - Numéro de version mis à part, 53 images sur 59 sont identiques au pixel près.
  - Les six autres sont les fiches H-04 avec des défenseurs, selon les règles actuelles. Elles ne diffèrent que par les valeurs des défenseurs, à x = 258 (maquette des noms) au lieu de x = 211.
- **Paquet Windows** : 1 050 cas sans erreur, 1 220 contrôles de sources. Sur 1 049 captures comparées à la v0.321 :
  - 487 sont identiques ;
  - 554 ne changent que par le numéro de version ;
  - 2 montrent les nouvelles mesures des lignes des défenseurs dans le détail d'une offre ;
  - 6 ne diffèrent que par une image d'animation d'un ennemi ou du souverain. Cinq d'entre elles variaient déjà entre la v0.320 et la v0.321.
  
  Aucune capture du paquet ne montre le survol d'une entrée ni l'offre H-04 : ces deux repères sont contrôlés par le nouveau test et par les ateliers.
- **Régression visuelle du combat sur le jeu exporté**, sur le bureau caché : 251 captures, aucun écart. Aucune fenêtre du jeu ne s'est ouverte à l'écran.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes ; ils restent des habillages de prototype à confirmer.
- Avec les règles d'avant la v0.261, la description de H-04 en haut du détail garde le texte actuel ; la fiche du Sceau montre les valeurs de ces règles (PV ×0,6, aucun gain). Ce décalage existait déjà.
