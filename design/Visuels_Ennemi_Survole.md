# Repère de l’ennemi survolé

Maquette du 30 novembre 2026 sur copie de la v0.275. Validé pour le prototype par le porteur le 30 novembre 2026 (b14765dc), à brancher.

Quand plusieurs ennemis se superposent, le chevron doré indique la barre de PV de celui dont la fiche est affichée.

![Comparatif à taille de jeu](essais/ennemi_survole_v0275/Ennemi_survole_avant_apres.png)

[Écran complet de la Horde](essais/ennemi_survole_v0275/Ennemi_protege_ecran_complet.png)

## Réglages de dessin

Ancrer le V au milieu du bord supérieur de la barre de PV correspondant à `inspected_enemy_id`. Dessiner après les acteurs, aux décalages `(-5, -8)`, `(0, -3)` et `(5, -8)` en pixels logiques. Tracer en vert sombre `#172320` sur 4 px, puis en doré `#F3D98F` sur 2 px, avec anticrénelage. Le cercle au sol, la barre de PV et les liens de protection conservent leur dessin. Sans ennemi survolé, le chevron est absent.

## Contrôles

Vingt captures avant et après dans les deux factions. Cinq cas par faction : ennemi courant, Tortue gardienne, ennemi protégé, boss et vague du boss sans survol. Les captures contrôlent la présence du chevron près de la barre, son absence sans survol et la stabilité des PV, de la fiche et des liens de protection. Les 260 contrôles ciblés existants sont passés sur la copie.

Cette livraison fournit les comparatifs et les réglages pour le branchement par Claude Code sur la version jouable.
