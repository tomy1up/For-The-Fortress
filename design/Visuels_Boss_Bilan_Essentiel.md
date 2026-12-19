# Sort du boss final dans le bilan essentiel

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le portrait du boss et son sort dans le bilan](essais/boss_bilan_v0296/Boss_bilan.png)

[Voir le bilan complet côté Horde](essais/boss_bilan_v0296/Bilan_Horde.png)

Le portrait et le nom du boss accompagnent une pastille d’état. Les cas « Éliminé », « Forteresse atteinte » et « Encore en chemin » ont des libellés distincts. Pour les deux derniers, les PV restants s’affichent en entiers. Le portrait est atténué quand le boss n’est pas apparu ou que son issue est inconnue.

## Pour l’intégration

- Lire `RunReport.boss_encounter` et le portrait de profil 7 pour la faction défendue. Ne pas déduire le sort du boss du résultat de la mission.
- Réutiliser la zone « Boss final » de l’onglet Essentiel. Portrait dans une réserve de 50 × 53 px, nom en 19 px et pastille à sa droite. Le cœur et les PV restent absents sans observation ou après élimination.
- Arrondir les PV affichés à l’entier le plus proche, avec un minimum de 1 pour une valeur positive. Le rapport et le rejeu gardent les valeurs exactes. Conserver les états « Vague 10 non atteinte », « Pas encore apparu » et « Issue inconnue ».

## Contrôles de l’atelier

Les six états ont été vérifiés dans les deux factions, en 24 captures. Les éliminations proviennent de simulations de campagne. Les autres issues ont été testées en atelier et l’état inconnu avec un relevé incomplet. Les changements d’image se limitent à l’encart. Le rapport reste identique avant et après le rendu. Deux suites ciblées réussies, 62 contrôles Godot et 17 tests Python.
