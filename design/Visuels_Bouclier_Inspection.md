# Bouclier restant dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Bouclier du Cor d’alarme, puis bouclier de champion entamé et brisé](essais/bouclier_fiche_v0295/Bouclier_avant_apres.png)

[Voir le bouclier et sa jauge sur le plateau entier](essais/bouclier_fiche_v0295/Bouclier_taille_native.png)

La fiche montre la réserve du bouclier avec le pictogramme du trait et une jauge dorée, de la même couleur que celle visible sur le plateau. Le repère s’applique au bouclier du champion et à celui du Cor d’alarme. Après rupture, le champion affiche « Bouclier brisé ». Pour un ennemi dont le bouclier venait uniquement du cor, le repère disparaît.

## Pour l’intégration

Lire la réserve courante dans `enemy.shield`. Réutiliser le rapport de remplissage du plateau. La valeur de bouclier et la barre de 38 × 6 px occupent la même pastille de 24 px de haut. Utiliser le format des nombres de l’inspecteur. Pour toute réserve positive inférieure à 0,01, afficher « < 0,01 ». Quand la réserve est épuisée, garder le cadre atténué seulement si l’ennemi possède le trait Bouclier.

Les autres traits, la relève et la malédiction continuent de s’afficher à côté. Replier les pastilles sur la ligne suivante lorsque la largeur manque, avec un pas vertical de 28 px et 10 px de marge au bord droit. La maquette du Cor d’alarme couvre un fantassin ordinaire. Au branchement, conserver aussi les statuts particuliers si le cor protège la Gardienne, Gueule-de-Vase ou un Revenant.

## Contrôles

Vingt-quatre captures en atelier sur La Brèche, dans les deux factions. L’impulsion réelle du cor accorde un bouclier. Les dégâts entament le bouclier du champion avant ses PV et la rupture est constatée pour les deux sources. Les paires sans bouclier temporaire sont identiques. Les autres différences se limitent à la fiche. Les trois suites ciblées de référence totalisent 1 482 contrôles réussis. Le branchement et la vérification en campagne restent à faire après validation.
