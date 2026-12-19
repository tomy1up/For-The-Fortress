# Protections de la forteresse dans les bonus acquis

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Losanges de la Herse et de la Muraille vivante](essais/protections_acquises_v0296/Protections_bonus_acquis.png)

[Voir l’inventaire complet côté Horde](essais/protections_acquises_v0296/Inventaire_Horde.png)

La Herse et la Muraille vivante reprennent les losanges du compteur proposé pour le combat. Un losange plein représente une protection encore disponible, un losange vide une protection déjà consommée. Pendant la préparation, les cartes montrent la réserve de la vague suivante. La réserve est aussi visible dans la fiche de la Muraille.

## Pour l’intégration

- Afficher la pastille dans les cartes acquises R-47 et H-11 et dans leurs fiches consultées. Reprendre la même source d’état que le [compteur en combat](Visuels_Protections_Forteresse.md). Utiliser la capacité du modèle, qui peut varier selon les règles de la partie. La Herse intervient en premier.
- La pastille reprend le pictogramme de protection à 16 px et les losanges de 10 px, espacés de 13 px. Cadre de 22 px de haut, à 5 px au-dessus du bouton de détail. Dans la fiche, placer le cadre sous la description. Le contrôle de survol peut indiquer le nombre de protections restantes pour la vague.
- La maquette couvre les vues acquises. Vérifier l’absence du repère dans les offres et le rendu avec les pictogrammes du lot bonus lorsqu’ils seront branchés.

## Contrôles de l’atelier

56 captures des deux factions, en inventaire à deux et huit cartes. Le moteur a consommé la Herse puis la Muraille, fait baisser les PV après épuisement et rendu tous les losanges disponibles pour la prochaine vague. La fiche de la Muraille reprend les losanges de sa carte. La comparaison d’images confirme que les modifications se limitent aux pastilles.
Deux suites ciblées réussies, 1 783 contrôles Godot et 17 tests Python.
