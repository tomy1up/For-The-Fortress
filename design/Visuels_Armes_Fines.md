# Filtrage des armes fines en mouvement

Essai du 30 novembre 2026 sur copie de la v0.279 au Gué. Avis du porteur attendu.

Le filtrage adoucit les contours crénelés de la javeline, des haches et du personnage à taille de jeu. Les aplats et détails fins paraissent aussi légèrement plus doux. Les GIF montrent les mêmes instants et les mêmes appuis de part et d’autre.

- [Lanceur de javeline](essais/armes_fines_v0279/Armes_fines_1.gif).
- [Lanceur double, lancer haut](essais/armes_fines_v0279/Armes_fines_2.gif).
- [Lanceur double, lancer bas](essais/armes_fines_v0279/Armes_fines_3.gif).

[Comparatif fixe](essais/armes_fines_v0279/Armes_fines_comparatif.png).

## Réglage essayé

Générer les mipmaps à l’import des quatre planches PNG de `defender.horde.javelin` et des sept planches de `defender.horde.doublethrower`. Le plateau utilise déjà le filtrage linéaire avec mipmaps. L’essai utilise les PNG, orientations, appuis, lâchers et projectiles existants. La modification vise les planches des défenseurs pendant le rendu, avec contrôle du projectile dans le même combat.

## Vérification

156 captures de jeu, soit trois séquences de 26 images, chacune avant et après filtrage. Les instants et le nombre d’ennemis coïncident image par image. L’essai porte sur E2 et un seul fond. Le réglage a été vérifié sur les onze textures réimportées, avec 536 contrôles ciblés réussis. L’export jouable reste à vérifier lors de l’intégration.
