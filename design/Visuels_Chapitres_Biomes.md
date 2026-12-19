# Biomes et progression dans la liste des chapitres

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Le chapitre garde son numéro. Son pictogramme identifie le biome partagé avec le chapitre voisin. Une case pleine indique une mission réussie, une case creuse reste à remplir. Le survol donne le nom du biome et le total exact, par exemple « Chapitre 5 · 4/10 · Marais ».

![Avant-après en Normal et en Héroïque](essais/chapitres_biomes_v0294/Chapitres_avant_apres.png)

[Écran de campagne complet](essais/chapitres_biomes_v0294/Campagne_Marais.png) · [Difficulté verrouillée et progression indisponible](essais/chapitres_biomes_v0294/Chapitres_autres_etats.png)

## Pour le branchement

Dans `campaign_screen.gd`, utiliser la série des dix PNG `biome_*_24.png` du lot 5B dans leur ordre de campagne, à raison d’un motif par paire de chapitres. Position locale (10, 5), largeur native de 24 px. Titre du chapitre à x = 42, ligne de base y = 16, corps de 13 px. Dix cellules de 7 × 5 px, à partir de (43, 23), séparées de 2 px. Selon l’état de chacune des dix missions dans la difficulté affichée, remplir en #90BA9D ou dessiner un contour en #668575. Le laurier héroïque conserve sa place à droite.

Remplacer la bande par un cadenas quand la difficulté est verrouillée, un sablier quand son contenu est à venir ou un tiret quand la progression est indisponible. Le survol précise l’état. Le libellé complet du bouton reste disponible pour la navigation assistée, avec une raison explicite quand la progression est indisponible. Conserver la zone cliquable, la sélection et le défilement existants.

## Contrôle

Quatorze captures Godot à taille de jeu dans les deux factions. Sept scénarios couvrent le début, le milieu et la fin de la campagne, les lauriers héroïques, le verrouillage, le Mythique à venir et la progression indisponible. Les 140 lignes ont été comparées à leur état de campagne. Sept changements de chapitre au clavier ont déroulé la liste jusqu’à la cible. Les écarts d’image restent dans la liste et les profils de test en mémoire sont identiques avant et après. Les suites de référence de navigation, de progression et du panneau héroïque totalisent 1 196 contrôles réussis. [Mesures](essais/chapitres_biomes_v0294/Mesures.json)
