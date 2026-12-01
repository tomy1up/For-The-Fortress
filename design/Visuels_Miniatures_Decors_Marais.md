# Bassins et végétation dans les miniatures des marais

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (5f183bd2), à brancher.

![Avant-après à taille de jeu](essais/miniatures_decors_marais_v0275/Miniatures_marais_decors_avant_apres.png)

[Écran complet du Carrefour des Eaux](essais/miniatures_decors_marais_v0275/Mission_58_ecran_complet.png)

## Dessin essayé

Dans les missions 41 à 60, les bassins vectoriels laissent place aux calques déjà utilisés en combat. Roseaux, saules et ruines ponctuent les berges. Les traits cyan signalent toujours les tronçons inondés sur la chaussée.

- Lire `MarshArt.pool_layer()` et reprojeter son rectangle source comme les calques du Gué. Réduire la texture à la taille de la miniature avec Lanczos, puis dessiner sur le sol avant la chaussée. Le calque peut être mis en cache par texture source et dimensions. Si la carte n’a pas de calque, garder les bassins vectoriels.
- Choisir les pièces via `scenery_for()`, `MarshArt.prop_texture()` et `MarshArt.bounds()`. Appliquer un facteur supplémentaire de 0,85 aux saules et 1,12 aux roseaux et ruines. Essayer une ruine en premier et chaque famille avant une seconde occurrence. Retenir jusqu’à trois pièces et appliquer les dégagements de la [nécropole](Visuels_Miniatures_Necropole.md). Les pièces passent après la chaussée et sous les repères.
- Conserver la présentation des tronçons inondés approuvée pour les [missions 51 à 60](Visuels_Miniatures_Marais.md).

## Contrôles

Vingt captures couvrent les missions 41, 45, 51 et 58 ainsi que la mission 1 en témoin, dans les deux factions. Les deux paires du témoin sont identiques. Les différences sur les cartes des marais restent dans la miniature et les états de progression, routes et numéros d’entrée concordent. La maquette place deux ou trois pièces sur chacune des vingt cartes vérifiées dans les deux factions. Les suites de l’aperçu de campagne, du décor de terrain et des ressources de décor passent avec 44 395 contrôles réussis.
