# Boutique · délai des explosions

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Alchimiste](essais/delai_exemple_v0324/Alchimiste.png)

[Gobelin des braises](essais/delai_exemple_v0324/Braises.png)

## Intégration proposée

Compléter la [ligne de déclenchement](Visuels_Explosion_Boutique_v0322.md) des fiches 39 et 44. Placer explosion_24 et explosion_mort_24 en (324, 322) et (624, 322). Décaler les libellés de 30 px. Afficher « À l’impact » et « Si la cible meurt sous 4 s ».

Lire volatile_seconds pour le texte et les quatre segments dorés de 12 × 8 px, espacés de 3 px à partir de (856, 330). Chaque segment représente une seconde après le tir. Au survol, préciser que chaque nouveau tir sur cette cible renouvelle le délai.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 couples de renforts et contrôle des segments sur 44 captures. Aucun changement dans le jeu.
