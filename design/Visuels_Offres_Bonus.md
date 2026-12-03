# Pictogrammes dans les offres de bonus

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Une rangée de pictogrammes entre le nom et les chiffres indique les effets d’une offre. La pastille est attachée à l’effet qu’elle qualifie. Sur **Tir tendu**, la flèche rouge accompagne l’épée, car le bonus réduit les dégâts et augmente la portée. Sur **Pacte de sang**, la flèche accompagne la tour, car la perte touche la forteresse.

![Comparaison des offres normales](essais/offres_bonus_v0294/Offres_avant_apres.png)

[Offres héroïques](essais/offres_bonus_v0294/Offres_heroiques.png) · [Écran complet](essais/offres_bonus_v0294/Offres_en_jeu.png)

## Pour le branchement

Dans `_update_bonus_panel`, intégrer le dessin lorsque les cartes d’offre sont visibles. Lire les données de `design/icones_interface.json` par code et par faction. Dans l’offre ouverte, la bande commence 18 px après le bord gauche et 59 px après le haut de la carte. Réserver 36 px de hauteur. Les cases de 32 px avancent par pas de 45 px. L’or utilise son motif natif de 24 px centré. La pastille de 16 px se place à (20, 20) dans la case de l’effet. Pour H-12, la flèche sur la tour suffit puisque le déclenchement figure sur la ligne de perte de PV.

Le texte chiffré commence à y = 230 dans le panneau d’offres, avec 74 px disponibles. La police reste à 25 px sur la plupart des cartes et se réduit à 22 px dans les cas les plus longs. Conserver les détails, les portraits des bénéficiaires, les boutons et les règles. Cette maquette traite les offres visibles avant le choix. L’inventaire des bonus acquis garde son habillage actuel dans cette comparaison.

## Contrôle

Les 75 bonus ont été essayés dans les deux factions, soit 150 cartes distinctes et 18 vérifications supplémentaires sur les exemples. Douze captures Godot à taille native. Les écarts d’image sont confinés à la bande des effets. Les six allers-retours entre l’offre et les détails ont rendu le focus au bouton de détail et gardé la partie d’essai identique. Les trois suites d’origine totalisent 55 637 contrôles réussis (choix, aperçu, catalogue). [Mesures](essais/offres_bonus_v0294/Mesures.json)
