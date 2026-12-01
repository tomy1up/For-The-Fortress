# Habillage des onglets de difficulté

Habillage validé par le porteur pour le prototype le 29 novembre 2026 (lot f408da3d). Un bouclier identifie le Normal, le laurier validé identifie l’Héroïque et une gemme violette identifie le Mythique. Un trait sous le libellé indique l’onglet sélectionné. Un cadenas indique une difficulté à débloquer et un sablier indique que son prérequis est rempli mais que le mode est encore en préparation. Garder ces onglets consultables, pour que le joueur puisse lire le prérequis ou l’état du mode.

[Comparaison à taille native](essais/onglets_difficulte_v0272/Onglets_difficulte_comparaison.png) · [Écran complet, Mythique en préparation](essais/onglets_difficulte_v0272/Campagne_mythique_en_preparation.png)

## Repères pour le branchement

- Boutons de 116 × 34 px, x = 454 + 123 × index, y = 24. Conserver les libellés et leurs actions. Texte centré de 14 px. Garder un contour de focus visible pour la navigation au clavier.
- PNG du Normal et du Mythique dans le dossier d’essai. Réutiliser le laurier héroïque approuvé de 16 px. Icônes de difficulté en (10, 9) et d’état en (96, 10), coordonnées relatives à l’onglet. Les icônes ignorent la souris.
- Trait actif de 96 × 2 px en (10, 30), décliné en vert doux #b8cca3, ambre #f4bf7e et mauve #c8addd. Fonds des onglets sélectionnés #263e31, #383021 et #30283a. Fond #172b23 pour un onglet jouable inactif, #141e19 pour les autres. Texte #ede7d3 sur un onglet sélectionné ou jouable et #a8b4a8 ailleurs.
- Calculer le cadenas et le sablier à partir de `difficulty_open` et `difficulty_playable`. Dès que la difficulté est jouable, masquer l’icône d’état. Garder le prérequis actuel au survol d’un onglet verrouillé. Afficher « En préparation » au survol d’une difficulté débloquée dont le contenu est à venir.

## Vérifications en copie v0.272

Huit captures sur quatre états. Le Normal est jouable dès le départ, l’Héroïque reste jouable une fois ouvert et le Mythique montre soit le cadenas, soit le sablier avec « Mythique à venir » sur le bouton de mission. Les différences de pixels restent dans la zone des onglets. Les états de campagne capturés sont identiques avant et après. Les suites de navigation et d’états de campagne passent (1 070 contrôles).

## Espacement des emblèmes en v0.274

Claude Code a relevé que le laurier frôle le mot « Héroïque ». Sur la copie d’essai, les trois emblèmes passent de (10, 9) à (6, 9) dans leur onglet. Le décalage de 4 px libère le libellé tout en conservant l’alignement des emblèmes. Le texte reste centré et les icônes d’état gardent leur espace à droite. Le porteur valide le réglage pour le prototype le 29 novembre 2026 (60f79dff).

[Comparaison agrandie et à taille native](essais/onglets_v0274/Onglets_espacement_avant_apres.png) · [Écran Héroïque entier](essais/onglets_v0274/Campagne_heroique.png)

Dix captures sur cinq états en Alliance et en Horde. Le Normal et l’Héroïque ouvert restent jouables. L’Héroïque verrouillé et les deux états du Mythique affichent toujours leurs libellés et indications respectifs. Les différences de pixels se limitent aux rectangles des trois emblèmes. Les suites de navigation, des états de campagne et des visuels v0.274 passent (6 319 contrôles).
