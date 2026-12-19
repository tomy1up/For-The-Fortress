# Boutique · rôles des renforts

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Alliance](essais/roles_exemple_v0324/Alliance.png)

![Horde](essais/roles_exemple_v0324/Horde.png)

## Intégration proposée

Uniquement dans la comparaison de deux renforts, placer deux bandeaux de 288 × 36 en (318, 320) et (618, 320), fond 213d33, coins de 5 px. Centrer le pictogramme en (18, 18) dans le bandeau. Afficher le rôle à x 36 en 14 px. Au survol du bandeau, préciser le nom de l’unité de base avant le texte de compromis du catalogue.

Libellés courts proposés pour le type 9 « Explosion à l’impact », les types 39 et 44 « Mort de la cible sous 4 s » (lire volatile_seconds) et les types 40 et 45 « Dégâts croissants par vague ».

| Types | Pictogramme |
|---|---|
| 6, 12, 18 | cadence_24 |
| 7, 11, 17 | degats_24 |
| 8, 26 | rebond_24 |
| 9, 13, 19 | explosion_24 |
| 10, 16 | portee_24 |
| 14, 20 | prix_recrue_24 |
| 15, 21 | brulure_24 |
| 22 | cibles_24 |
| 23, 27 | execution_24 |
| 24, 28 | perce_armure_24 |
| 25, 29 | si_rapides_16 |
| 30, 33 | ralentissement_24 |
| 31, 34 | marque_24 |
| 32, 35 | soutien_24 |
| 36, 41 | butin_24 |
| 37, 42 | si_pres_entree_16 |
| 38, 43 | forteresse_24 |
| 39, 44 | explosion_mort_24 |
| 40, 45 | xp_24 |

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 couples de renforts, contrôle de largeur des libellés et des textures pour les 40 rôles. Contrôle de présence des bandeaux sur 44 captures dont deux comparaisons directes. Aucun changement dans le jeu.
