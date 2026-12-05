# Taupe en surface et sous terre dans la fiche d’inspection

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Comparatif des deux états à taille de jeu](essais/taupe_inspection_v0295/Taupe_avant_apres.png)

[Voir la Taupe enfouie sur le plateau entier](essais/taupe_inspection_v0295/Taupe_taille_native.png)

La fiche de la Taupe indique « En surface » ou « Sous terre · À couvert ». Sous terre, les défenseurs ne peuvent pas la viser et les dégâts de zone ne l’atteignent pas. Une malédiction déjà appliquée peut encore lui faire perdre des PV. Son repère reste distinct du statut d’enfouissement.

## Pour l’intégration

Sur la ligne de statut, utiliser un cadre de 22 px de haut et reprendre le pictogramme `biome_mines_24` de la prévision. Basculer sur la valeur de `model.enemy_underground(enemy)`. Cette lecture respecte le changement d’état à la frontière du tronçon et le retour en surface sur la dernière case. Le rendu, la profondeur et le survol de la Taupe sur le plateau gardent leur fonctionnement actuel. Les PV de la fiche sont en entiers.

Dans les textes qui décrivent la capacité au joueur, préciser que l’enfouissement protège du ciblage et des zones. Il ne rend pas la Taupe invulnérable aux malédictions déjà présentes. La légende de la planche de prévision a été corrigée en conséquence.

## Contrôles

Vingt-quatre captures à taille de jeu dans les deux factions sur les Piliers fissurés. Les cas couvrent la surface, la limite d’enfouissement, la traversée souterraine, la remontée et la dernière case. Une malédiction déjà appliquée a exécuté un déclenchement de dégâts pendant l’enfouissement. Les paires de l’ennemi témoin restent identiques. Les autres différences se limitent à la ligne de statut, avec les PV arrondis dans les deux colonnes. Les deux suites ciblées totalisent 1 060 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
