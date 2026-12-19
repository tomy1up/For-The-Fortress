# Horaires par entrée dans la prévision des vagues

Maquette contrôlée sur la v0.320, acceptée pour le prototype par le porteur le 10 décembre 2026. À intégrer.

![Comparatif à taille de jeu du survol sur la carte et sur une puce](essais/pistes_entrees_v0320/Horaires_par_entree.png)

[Mission 197, prévision et itinéraire sur le plateau](essais/pistes_entrees_v0320/Mission_197_entree_2.png)

Survoler une entrée sur le plateau montre ses apparitions dans tous les groupes concernés. Survoler une puce d’entrée montre les apparitions du groupe de cette ligne. Les repères reprennent la couleur de l’entrée sur le plateau et les puces. L’échelle de temps est commune à la vague. Les capacités et le compte d’ennemis par entrée gardent leur place.

## Pour l’intégration

- Prolonger le survol croisé de la prévision. Déclencher le repère au survol d’une puce précise ou d’un cartouche d’entrée sur le plateau. Revenir aux pistes actuelles au survol simple d’une ligne et hors des zones visées.
- Dans les lignes ciblées, assombrir le trait du groupe à 70 % vers le fond de piste. Dessiner un repère de 3 × 4 px à chaque apparition planifiée pour cette entrée, à la couleur de l’entrée. Réutiliser la planification et son affectation des trajets, avec la projection de la piste existante et son échelle commune. Le passage de ×1 à ×2 modifie le libellé de l’échelle et conserve les positions relatives.
- Garder le fonctionnement actuel dans les prévisions sans piste ou sans entrée multiple. Au survol du cartouche du plateau, un groupe qui n’emprunte pas cette entrée conserve uniquement son trait atténué. Aucun changement de règles.

## Contrôles de l’atelier

Missions 131 et 197, deux et trois entrées, à ×1 et ×2 dans les deux factions. 174 apparitions comparées aux effectifs et bornes horaires fournis par le modèle, 52 déclenchements suivis d’un retour à l’état de repos. Les 40 comparaisons d’images limitent les différences aux lignes de 4 px des pistes. La prévision d’une vague à un seul groupe garde son état actuel. Les rapports de partie sont identiques avant et après le survol.

Les suites ciblées `test_forecast_marks_v311.gd` et `test_route_forecast.gd` passent sur le jeu actuel (404 031 contrôles Godot). L’atelier vérifie séparément le survol proposé.
