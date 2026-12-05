# PV de la forteresse dans le détail d’une offre

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Comparaison des PV avec Pari risqué et Forteresse imprenable](essais/bonus_pv_offres_v0298/PV_Forteresse_Comparatif.png)

[Voir la fiche complète de Forteresse imprenable côté Horde](essais/bonus_pv_offres_v0298/Forteresse_imprenable_Horde.png)

Deux jauges sur une échelle commune montrent les PV actuels et le plafond avant et après le choix. La longueur du fond représente le maximum et la partie pleine les PV restants. Avec Pari risqué, il reste 1 PV sur 16 dans l’exemple. Forteresse imprenable porte le plafond à 32 PV et remplit la jauge. Les autres effets, dont les changements de dégâts des défenseurs et les soins de fin de vague côté Horde, restent dans la fiche.

## Pour l’intégration

- Prendre les quatre valeurs entières de `bonus_preview`. Échelonner les deux fonds sur le plus grand des deux maximums et remplir chaque fond en fonction de ses PV actuels. Garder les nombres lisibles aux côtés du cœur et la flèche entre les états.
- Pour Maçonnerie renforcée, Pari risqué, Forteresse blindée et Forteresse imprenable, remplacer uniquement les deux lignes de PV par les jauges en tête de la zone d’aperçu. La maquette réserve 82 px avant les autres effets, avec des cadres de 307 × 65 px. Garder les autres effets dans la même zone défilante et reprendre la présentation par défenseur validée séparément lors du branchement.
- Les effets différés comme Réparations ou Pacte de sang gardent leur formulation dédiée.

## Contrôles de l’atelier

Seize captures à taille native. Les huit choix réels sur le Gué correspondent aux PV affichés dans les deux factions. Contrôles du plancher à 1 PV, du soin complet, de la présence des effets sur les défenseurs et du retour de focus. Les huit comparaisons d’images limitent le changement à la zone d’aperçu. Les deux suites ciblées passent avec 54 254 contrôles Godot et 17 contrôles Python.
