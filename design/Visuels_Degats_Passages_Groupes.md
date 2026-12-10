# Cartouche des dégâts lors de plusieurs arrivées

Maquette contrôlée sur le Gué en v0.295, proposée au porteur le 5 décembre 2026.

Acceptée pour le prototype le 9 décembre et intégrée en v0.320. [Fiche de branchement](Reperes_v0320.md)

![Comparaison des cartouches à taille de jeu](essais/passages_v0295/Degats_groupes.png)

Lorsque plusieurs ennemis arrivent ensemble, l’écu fendu et la perte en PV restent à gauche. À droite, les silhouettes du compteur d’ennemis et un nombre précédé de × indiquent combien d’ennemis ont atteint la forteresse, protections comprises. Une arrivée isolée conserve son cartouche « −N PV ». La teinte fatale reste celle du jeu.

## Pour l’intégration

- Réutiliser le calcul de placement du cartouche selon sa nouvelle largeur et garder la pointe dirigée vers la forteresse. Le pictogramme `ennemis_24`, à 18 px, et le nombre en 14 px occupent la partie droite.
- Le nombre du groupe comprend les arrivées bloquées, comme l’actuel. Le total de PV se lit séparément. Si tous les passages sont bloqués, le signal de protection suffit.
- Dans le jeu actuel, le cartouche est alimenté par l’écart de PV sur la mise à jour. Pour des passages et un soin concomitants, utiliser les dégâts réellement appliqués lors des arrivées si un événement les expose, afin d’éviter que le soin masque ou réduise le signal.
- À vérifier après branchement : recouvrement par les barres ennemies sur carte dense et transition vers le bilan en cas de défaite. Le cas fatal de l’atelier montre le cartouche avant le bilan.

## Contrôles de l’atelier

Dix scénarios dans le moteur, cinq par faction. Arrivée isolée, trois arrivées dommageables, trois arrivées dont une bloquée, arrivée entièrement bloquée et dégâts fatals. Les 20 captures confirment que les différences se limitent au cartouche des groupes. Deux suites ciblées réussies, 41 965 contrôles Godot et 17 tests Python. La maquette attend son branchement.
