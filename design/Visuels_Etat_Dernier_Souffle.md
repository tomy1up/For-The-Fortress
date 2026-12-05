# Disponibilité du Dernier souffle dans les bonus acquis

Maquette contrôlée sur le Gué en v0.295, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le Dernier souffle avant et après utilisation](essais/etat_dernier_souffle_v0295/Dernier_souffle_bonus_acquis.png)

[Voir la fiche détaillée côté Horde](essais/etat_dernier_souffle_v0295/Detail_Horde.png)

La carte du Dernier souffle affiche son état pendant la mission. La pastille verte « Disponible » devient grise et indique « Utilisé » dès que le bonus a sauvé la forteresse. Le même état est visible dans sa fiche détaillée.

## Pour l’intégration

- Afficher la pastille dans la consultation des bonus acquis pour R-53. Lire `last_stand_used` dans le modèle de la mission. Éviter de déduire l’état des PV ou de réinitialiser la pastille à chaque nouvelle vague.
- La pastille mesure 104 × 22 px, avec `dernier_souffle_24` affiché à 16 px. Dans la liste, l’aligner sur le corps de la carte, à 5 px au-dessus du bouton de détail. Dans la fiche, la placer sous la description et au-dessus de « Bénéficiaires ». Garder les boutons et leurs zones de clic.
- La maquette couvre les vues acquises et la fiche détaillée. Lors de l’intégration, vérifier l’absence de la pastille dans les offres et le retour à l’état disponible dans une nouvelle mission où le bonus est acquis de nouveau.

## Contrôles de l’atelier

Quatre activations du bonus dans le moteur, avec un et huit bonus acquis pour chaque faction. Les 32 captures couvrent la liste et la fiche avant et après le déclenchement. La différence d’image est limitée à la pastille de 104 × 22 px. Deux suites ciblées réussies, 488 contrôles Godot.
