# Repères d’entrée dans la prévision de vague

Validé pour le prototype par le porteur le 30 novembre 2026 (4a177bca), après essai sur une copie v0.275. Chaque groupe affiche le numéro d’entrée et son effectif dans un repère aux couleurs de la carte. Par exemple, « Entrée 2 · 1 » annonce un ennemi de ce groupe par l’entrée 2. Le survol continue d’indiquer les horaires et de surligner les trajets concernés.

[Avant-après à taille de jeu](essais/prevision_entrees_v0275/Entrees_prevision_avant_apres.png) · [Survol sur la mission 197](essais/prevision_entrees_v0275/Entrees_prevision_survol.png)

## Branchement proposé

Lire `group.entries` et garder l’ordre des entrées. Dans une ligne de groupe, partir de (50, 39). Chaque repère mesure 73 × 15 px, avec un pas horizontal de 77 px et un libellé de 10 px. Les couleurs suivent `entry_color(entry.number - 1)`. L’essai mélange cette couleur avec un fond `#13241f` à 10 % pour le fond du repère et à 62 % pour le contour. Le texte reprend la couleur avec 26 % de blanc. Les repères laissent passer la souris pour que le survol de groupe fonctionne. Sur les cartes à une seule entrée, garder la présentation habituelle.

Le panneau v0.275 ne construit que quatre lignes alors que sa hauteur et ses totaux suivent le nombre réel de groupes. Rendre au moins les cinq lignes nécessaires à la campagne actuelle. En 197 Horde Héroïque à la vague 7, le Bouquetin des crêtes apparaît ainsi dans la prévision au lieu d’être seulement compté dans le total. La mission 11 Horde en Normal à la vague 9 présente aussi cinq groupes.

## Vérification

Dix captures comparées pour les missions 2, 120, 134, 178 et 197. Les deux dernières sont en Héroïque. Les effectifs, le survol et les données de prévision concordent entre les captures. Le cas témoin à une seule entrée garde le même rendu. Vérification des 8 000 prévisions de campagne (200 missions, 10 vagues, 2 factions, Normal et Héroïque). Les plus grandes comptent cinq groupes, avec au plus trois repères par groupe. Le plus long libellé mesuré occupe 60 px à l’intérieur des 71 px réservés. Les suites de prévision, des routes et des portraits passent (2 780 contrôles).
