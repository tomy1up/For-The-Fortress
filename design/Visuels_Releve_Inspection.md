# Relève des ennemis dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Le Revenant et le champion avant et après leur relève](essais/releve_fiche_v0295/Relève_disponible_et_utilisée.png)

[Voir le plateau entier avec deux traits et une malédiction](essais/releve_fiche_v0295/Champion_taille_native.png)

La fiche indique les PV que l’ennemi retrouvera s’il se relève. Le Revenant de la Nécropole revient avec 50 % de ses PV maximum, le champion doté du trait revient avec 40 %. Une fois la relève consommée, le pictogramme est atténué et le libellé devient « Relève utilisée ».

## Pour l’intégration

Réutiliser le pictogramme du trait `revenant` de la planche des champions. Afficher la pastille pour le Revenant de la Nécropole ou si `Champions.has_trait(enemy,"revenant")` est vrai. Lire la part de PV dans `Revenant.RISE_FRACTION` ou `Champions.REVENANT_FRACTION` et basculer le libellé dès que `enemy.risen` est vrai. Garder les autres traits du champion et la pastille de malédiction.

Cadres de 22 px de haut, espacés de 4 px. Mesurer la largeur à partir du texte en 12 px et réserver 10 px entre le dernier cadre et le bord droit de la fiche. Si le prochain cadre dépasse, le placer sur une nouvelle ligne, 26 px plus bas. Ajuster alors d’autant la hauteur de la fiche. Le survol du plateau, la jauge de vie et le rendu de la relève conservent leurs règles actuelles.

## Contrôles

Vingt-quatre captures à taille de jeu sur la carte de la Porte des Tombeaux. Des cas préparés en atelier ont permis de provoquer les deux relèves et les éliminations finales avec la logique de combat. Les PV retrouvés, l’absence de butin à la première chute et la fermeture de la fiche après la seconde sont vérifiés dans les deux factions. Quarante-quatre mises en page supplémentaires contrôlent les onze traits pouvant accompagner la relève, avec une malédiction et dans les deux états. Le champion témoin sans relève garde un rendu identique. Les suites de référence du Revenant et des champions passent 236 contrôles. Le branchement et la vérification en campagne restent à faire après validation.
