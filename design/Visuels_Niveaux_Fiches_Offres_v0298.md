# Promotion et Ascension dans le détail des offres

Maquette contrôlée sur le Gué et à la Grotte aux Cristaux en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Défenseurs améliorés et leurs emplacements avec Promotion et Ascension](essais/bonus_niveaux_offre_v0298/Promotion_Ascension_Comparatif.png)

[Voir la fiche complète avec six défenseurs et trois entrées](essais/bonus_niveaux_offre_v0298/Ascension_Six_Defenseurs.png)

La fiche indique combien de défenseurs gagneront un niveau au moment du choix, puis montre leurs portraits et les transitions de niveau. Les losanges dorés marquent leurs emplacements sur la miniature. Les variations chiffrées des statistiques restent accessibles en faisant défiler l’aperçu. Une fiche avec zéro bénéficiaire indique que la défense actuelle ne contient aucun défenseur éligible.

## Pour l’intégration

- Afficher cet aperçu pour R-44 et R-55. Extraire les transitions de niveau de `bonus_preview` et conserver uniquement les défenseurs dont le niveau augmente. Le choix agit immédiatement sur les unités actuellement déployées.
- Réutiliser la miniature et ses emplacements. Distinguer les emplacements occupés des emplacements bénéficiaires par le remplissage et le contour doré. Les six lignes de 35 px au pas de 39 px et la miniature de 440 × 230 px tiennent ensemble dans la zone visible.
- Conserver les variations de statistiques après la liste, avec le défilement existant. Repartir du haut à l’ouverture. Garder la description et les boutons de choix et de retour.

## Contrôles de l’atelier

Douze choix dans les deux factions et 28 captures. Essais de plusieurs niveaux sur le Gué, de six bénéficiaires à la Grotte aux Cristaux et de l’absence de bénéficiaire avec une défense déjà au niveau 3. Le défilement donne accès aux variations de statistiques. Le niveau annoncé correspond à chaque résultat après le choix, sans coût en or ni modification du prix déjà payé. Les douze comparaisons d’images avant et après limitent le changement à la zone d’aperçu. Les deux suites ciblées passent avec 54 254 contrôles Godot et 17 contrôles Python.
