# Signal de Promotion et d’Ascension au retour sur le plateau

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Montées de niveau simultanées après Promotion ou Ascension](essais/promotions_v0296/Promotions.gif)

Quand le panneau de choix se ferme, un anneau cuivré souligne brièvement le niveau des défenseurs que le bonus vient d’améliorer. Le dessin reprend le signal de la Forge ardente. Il apparaît en même temps sur chaque défenseur concerné, sans ajouter de libellé sous les unités.

## Pour l’intégration

- Lors du choix effectif de R-44 ou R-55, relever les montées de niveau avec le même identifiant de défenseur avant et après le choix. Promotion change les niveaux 1 en 2. Ascension change les niveaux 1 et 2 en 3.
- Déclencher le signal au retour visible sur le plateau. Si un autre choix suit immédiatement, conserver les bénéficiaires jusqu’à la fermeture du dernier panneau. Les défenseurs ajoutés ou améliorés plus tard ont leurs signaux habituels.
- Réutiliser la durée de 0,8 s et le calque du défenseur du [signal Forge ardente](Visuels_Forge_Ardente.md). Le repère reprend l’appui au sol comme profondeur et la position du badge existant. Vérifier à l’intégration la coexistence avec l’animation ordinaire et les autres éléments du plateau.

## Contrôles de l’atelier

Six choix testés dans le moteur, trois par faction, avec deux unités promues et un témoin déjà au niveau 3. Les cas entièrement au niveau 3 ne déclenchent aucun anneau. L’or, les coûts déjà payés et la revente restent inchangés. Les 114 captures incluent les offres, le retour au plateau et le retour au témoin à l’extinction. La maquette ne teste pas le passage direct à un second choix de bonus.
Deux suites ciblées réussies, 29 442 contrôles Godot.
