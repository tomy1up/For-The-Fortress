# Portraits des partenaires de synergie

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher.

![Comparatif à taille de jeu](essais/synergies_portraits_v0295/Partenaires_avant_apres.png)

[Voir la Horde sur le plateau entier](essais/synergies_portraits_v0295/Horde_taille_native.png)

Sous le plateau, la ligne « Synergies » montre un portrait par défenseur réellement lié à l’unité sélectionnée. Le filet doré reprend la couleur du lien de proximité et le filet bleu celle du lien de spécialisation. Quand les deux liens existent avec le même défenseur, un filet bleu au bas du cadre doré signale la spécialisation. Deux exemplaires du même type occupent deux cadres si chacun est lié. La mention du partenaire encore à recruter reste à côté des portraits en préparation. Les portraits reprennent les images d’interface existantes.

## Réglages pour l’intégration

Utiliser la position de la ligne d’aide sous le plateau. Laisser 74 px avant le premier cadre, centrer l’image sur 26 × 26 px dans un cadre de 30 × 28 px et avancer de 36 px par partenaire. Le cadre commence 2 px au-dessus de la ligne. Le libellé et les portraits partagent la zone de survol existante. Survoler cette zone continue à montrer les bonus et les conditions. La maquette réunit les résultats réels de `synergy_partners` par emplacement, en parcourant les règles de proximité puis de spécialisation. Lors des aperçus, l’aide existante garde la priorité. Sans partenaire actif et à la fin de la mission, la ligne existante s’affiche. Les portraits restent dans l’interface sous le plateau, en dehors de l’ordre de profondeur.

## Contrôles

Vingt-quatre captures sur le Gué couvrent les deux factions, le défenseur seul, un premier lien avec un partenaire encore manquant, deux liens de proximité, la spécialisation à distance, la vague lancée et la défaite. Les quatre captures de référence sans portrait ajouté restent identiques par paire. Dans les autres comparaisons, seuls les pixels de la ligne d’aide changent. Les défenseurs, l’or et les synergies du modèle concordent avant et après. Les trois suites ciblées totalisent 9 219 contrôles réussis sur le jeu de référence. L’intégration et ses tests restent à faire après validation.
