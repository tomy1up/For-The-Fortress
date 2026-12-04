# Rappels héroïques sur la fiche de mission

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Chaque rappel occupe une ligne avec son portrait ou son pictogramme, son nom et son moment d’apparition. Le biome d’origine et le nombre d’attaquants par vague restent consultables au survol.

![Comparatif des rappels héroïques](essais/rappels_heroiques_v0294/Rappels_comparatif.png)

[Voir la mission 101 en plein écran](essais/rappels_heroiques_v0294/Mission_101_taille_jeu.png) · [Voir les Vents contraires en mission 42](essais/rappels_heroiques_v0294/Mission_42_taille_jeu.png)

## Pour l’intégration

- Dans la fiche Héroïque, prendre les lignes dans `Recalls.plan`, l’attaquant puis l’affixe. La première ligne commence en (870, 632) à 1280 × 800. Les lignes font 358 × 24 px et sont espacées de 2 px. Placer l’image en (5, 1) dans une zone de 24 × 22 px avec conservation du ratio. Le nom commence à x = 37. Le moment d’apparition est aligné à droite avec un retrait de 8 px.
- Réutiliser `Portraits.enemy(type, faction)` et `Portraits.affix(id)`. Les vagues viennent du rappel effectivement prévu. Le nombre par vague et le biome d’origine sont dans l’infobulle de la ligne.
- En mission 42, les Vents contraires sont permanents. Le jeu applique la cadence réduite dès la préparation. Afficher « Permanent » et garder le détail de cadence au survol. Pour les affixes à déclenchement, indiquer le décalage défini par `Recalls.AFFIX_OFFSET`. La mention permanente doit également s’appliquer aux Vents contraires dans les autres missions qui les rappellent.
- Garder le texte d’absence de rappel aux deux premiers chapitres, l’absence du bloc en Normal et l’état de lancement de la mission. La maquette ne change aucune règle de combat.

## Contrôles

400 fiches, 560 lignes et 20 captures. Les portraits et le texte tiennent dans leurs lignes. Les différences de pixels restent dans le bloc des rappels. Les deux états sans rappel sont identiques avant et après. L’essai du modèle vérifie la cadence de recrutement affichée dès la préparation avec le rappel des Vents contraires. La suite de référence des rappels héroïques passe 2 394 contrôles. Maquette sans modification du jeu.
