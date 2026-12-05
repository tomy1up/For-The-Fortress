# Variation du maximum de PV après le choix d’un bonus

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Variations de PV maximum au retour sur le plateau](essais/bonus_forteresse_v0296/Bonus_forteresse.gif)

Après le choix de Maçonnerie renforcée, Forteresse blindée, Forteresse imprenable ou Pari risqué, une pastille signale la variation du maximum de PV. Le nouveau plafond est souligné. La couleur accompagne le signe du nombre. Le compteur affiche les PV actuels et maximum réellement obtenus, y compris le soin complet de Forteresse imprenable ou le minimum de 1 PV de Pari risqué.

## Pour l’intégration

- Relever les PV maximum juste avant et juste après le choix effectif. Utiliser le nombre signé du changement de plafond. Le nombre de PV actuels conserve son affichage normal, mis à jour par le jeu.
- Reprendre la pastille de 57 × 20 px et le trait sous les chiffres du maximum de la maquette du Pacte de sang. Pastille verte pour un gain, cuivrée pour une perte. Durée totale de 1,05 s avec fondu de 0,28 s.
- Afficher au retour visible sur le plateau. Si un autre choix suit immédiatement, garder le retour en attente jusqu’à la fermeture du dernier panneau. Vérifier ce cas et la coexistence des signaux au branchement.

## Contrôles de l’atelier

Huit choix dans le moteur et 200 captures, avec les quatre bonus pour chaque faction. Maçonnerie renforcée passe de 12/20 à 16/24, Forteresse blindée à 20/28, Forteresse imprenable à 32/32. Pari risqué passe de 2/20 à 1/16. Les différences visuelles se limitent à la pastille, au trait et à la place du libellé pendant le signal. Après le fondu, la ligne retrouve le rendu témoin. Deux suites ciblées réussies, 488 contrôles Godot et 17 tests Python.
