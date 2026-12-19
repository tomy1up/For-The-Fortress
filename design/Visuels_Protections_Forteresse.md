# Protections restantes de la forteresse en combat

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026.

![Herse et Muraille vivante avant et après utilisation](essais/protections_forteresse_v0295/Protections_trois_etats.png)

[Voir les protections avec « Chiffres du combat » ouvert](essais/protections_forteresse_v0295/Protections_taille_native.png)

Chaque losange plein représente une arrivée dont les dégâts pourront encore être annulés. Les losanges vides représentent les protections consommées pour cette vague. La Herse intervient en premier, puis la Muraille vivante. Les deux se rechargent pour la vague suivante. Seuls les bonus acquis ont une ligne.

## Pour l’intégration

Utiliser des cadres de 234 × 22 px espacés de 3 px dans le panneau gauche. Dans la maquette, le premier cadre commence à (22, 153), sous « Chiffres du combat ». Quand les chiffres sont ouverts, il commence à (22, 274), sous le temps de combat. Utiliser `herse_24` et `forteresse_16`, puis des losanges de 10 px de large au pas de 13 px. Le dernier est aligné à x = 220 dans son cadre. Le survol peut indiquer le nombre de protections restantes. Les jauges, les boutons et le plateau conservent leurs zones.

Lire `B_GATE` et `H_WALL` parmi les bonus acquis. Pour la Herse, la protection est disponible si `gate_wave` diffère de la vague affichée. Pour la Muraille, lire la capacité dans `hv("wall")` et déduire `wall_blocked` si `wall_wave` correspond à la vague affichée. Entre les vagues, afficher les protections de la prochaine vague. Ces compteurs décrivent les protections globales restantes, sans prédire quel ennemi les consommera.

## Contrôles

Vingt-huit captures dans les deux factions sur le Gué. Un calendrier d’atelier déclenche des arrivées successives avec la Herse et la Muraille actives. Les premières arrivées consomment les protections avant que les PV baissent. La préparation suivante restaure les losanges. Les paires sans bonus acquis sont identiques. Les autres différences se limitent aux cadres dessinés dans le panneau gauche. Les trois suites ciblées totalisent 272 716 contrôles de référence réussis. La suite de lisibilité signale des avertissements de focus dans la boutique. L’intégration au jeu et ses tests restent à faire.
