# Vérification conjointe des effets de fin de vague

Essai d’atelier sur le Gué en v0.295, dans les deux factions. Le panneau « Chiffres du combat » est replié côté Alliance et ouvert côté Horde.

![Quatre retours simultanés à taille de jeu](essais/cumul_fin_vague_v0295/Effets_simultanes.gif)

[Voir la capture complète côté Horde](essais/cumul_fin_vague_v0295/Plateau_Horde.png)

- **Pacte de sang** sur la ligne de la forteresse, avec le plafond souligné.
- **Intérêts** sur la ligne d’or de combat.
- **Forge ardente** sur le badge du défenseur amélioré, dans sa passe de profondeur.
- **Réparations** près de la forteresse, sous sa jauge quand elle est visible.

Côté Horde, la forteresse commence à 19/20 PV. Réparations lui rend 1 PV jusqu’au plafond de 20, puis le Pacte ramène le maximum à 19. Le résultat est 19/19, et la pastille de réparation affiche +1. Les deux retours décrivent les opérations qui les déclenchent.

## Contrôles et intégration

Deux fins de vague contrôlées dans le moteur, avec un dernier passage témoin réglé à zéro dégât. Les quatre événements sont vérifiés ainsi que le solde d’or, les niveaux et les PV finaux. Les 50 captures contrôlent la lecture simultanée et le retour au rendu témoin. Après le fondu, les deux images sont identiques au témoin.

Brancher chaque signal sur son événement ou sur la modification de valeur au moment précis du traitement. Le soin se mesure avant la réduction du plafond. Les essais de pause, de vitesse accélérée, de carte dense et de transition vers le bilan restent à mener après intégration.
