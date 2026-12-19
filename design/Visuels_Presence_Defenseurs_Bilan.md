# Vagues jouées par chaque défenseur au bilan

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Frise de présence par défenseur en Alliance et en Horde](essais/presence_defenseurs_v0296/Presence_par_vague.png)

[Voir l’onglet Défenseurs en plein écran](essais/presence_defenseurs_v0296/Bilan_defenseurs_Alliance.png)

Dans la colonne « Vagues », une case pleine indique que le défenseur était présent, une case vide une vague jouée sans lui, et un tiret une vague sans relevé. Les cases pleines des recrues vendues sont atténuées, comme leur portrait. Deux recrues du même type restent distinctes après une vente suivie d’un rachat sur le même emplacement.

## Pour l’intégration

- Lire `waves` et `present_at_end` de `RunReport.performance` par identifiant de recrue. Utiliser les numéros dans `wave_history` pour identifier les vagues relevées. Une unité présente peut n’avoir infligé aucun dégât.
- Une case de 7 × 10 px par vague, au pas de 8,6 px. Numéros alignés sous l’intitulé de colonne. Conserver le détail exact au survol et l’indication « Vendu » ou « Présent à la fin » sous le nom. Le repère n’intercepte aucun clic.
- Préserver l’état vide et le défilement existants. Vérifier la lisibilité à taille de jeu avec les barres de composition des dégâts lors du branchement.

## Contrôles de l’atelier

Six simulations et douze captures sur le Gué, dans les deux factions. Une recrue vendue après la vague 3 est distinguée de sa remplaçante arrivée en vague 4. L’essai couvre la fin à la vague 5, la fin à la vague 10 et l’absence de défenseur. Les différences d’image se limitent à la colonne « Vagues » et le rapport est identique avant et après le rendu. Deux suites ciblées réussies, 29 098 contrôles Godot.
