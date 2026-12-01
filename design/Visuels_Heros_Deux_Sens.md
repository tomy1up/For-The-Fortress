# Départs des héros vers la gauche et vers la droite

Maquette du 1er décembre 2026 sur copie v0.279. Les deux héros tirent depuis E2 vers la gauche à L’Entrée de la Mine et vers la droite au Gué.

![Comparatif en combat](essais/heros_deux_sens_v0279/Heros_deux_sens.png)

- [Paladin dans les deux sens](essais/heros_deux_sens_v0279/Heros_48.gif).
- [Seigneur dans les deux sens sur le rendu existant](essais/heros_deux_sens_v0279/Heros_49.gif).
- [Seigneur, avant-après lorsque la cible dépasse la lame](essais/heros_deux_sens_v0279/Seigneur_cible_depassee.gif).

## Cible qui dépasse le point de frappe

À la Mine, le Seigneur frappe à gauche. À l’instant prévu pour l’impact, l’ennemi a progressé d’environ 25 px sur l’écran au-delà de l’origine de l’étincelle, dans la direction opposée à la frappe. Le rendu existant dessine donc la traînée vers la droite.

L’essai conserve l’éclat au point de contact et l’impact au même instant sur la cible. Pendant la durée du vol, il conserve une lueur au sol si `(arrival_point(shot).x - shot_origin(shot).x) * shot_facing(shot) <= WARLORD_NEAR`. La condition réutilise le seuil de proximité existant. Les dégâts et la synchronisation avec les indicateurs du modèle restent identiques. Validé pour le prototype le 1er décembre 2026 (cd44387f), à brancher.

## Vérification

456 captures, six séquences de 76 images. Le vol vers la droite du Seigneur est identique pixel par pixel dans le cadrage d’essai avant et après. Le Paladin conserve un départ du marteau à 0,46 s. Le Seigneur conserve le départ au sol à 0,808 s et son instant d’impact prévu. Deux suites totalisent 115 contrôles ciblés réussis. L’essai couvre une situation de dépassement et un vol témoin, à E2 sur chaque carte.
