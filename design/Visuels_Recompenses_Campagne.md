# Récompenses de campagne

Maquette de la v0.294 acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le solde en haut à droite reprend la bourse des PO et le livre d’XP du choix de faction. Sur la fiche de mission, les gains de première victoire apparaissent juste au-dessus du bouton Jouer avec un signe plus. Une mission terminée affiche une coche et la mention « Récompenses déjà perçues ».

![Première victoire en Normal](essais/recompenses_campagne_v0294/Campagne_recompenses.png)

[Voir l’écran précédent](essais/recompenses_campagne_v0294/Campagne_avant.png) · [Voir une mission rejouée](essais/recompenses_campagne_v0294/Campagne_rejouee.png) · [Voir la fiche en Héroïque](essais/recompenses_campagne_v0294/Campagne_heroique.png) · [Voir une mission verrouillée](essais/recompenses_campagne_v0294/Campagne_verrouillee.png)

## Pour l’intégration

- Reprendre `po_24.png`, `xp_24.png` et la coche `choisie_24.png` dans `assets/ui/icons/`. En haut, afficher les valeurs de `profile.data.banks[faction]` à partir de la position de `balance`, en deux groupes décalés de 174 px.
- Dans `_refresh_detail`, utiliser l’état de mission et les montants de `reward_po_for` et `reward_xp_for`. Placer sous « Première victoire » les gains strictement positifs avec leur signe plus. Le Normal affiche les PO et l’XP. L’Héroïque affiche la seule récompense disponible, les PO. En cas de verrou, atténuer les cases et conserver la condition d’accès.
- Les cases occupent 174 × 28 px, espacées de 10 px, 21 px sous le haut de `rewards`. Les pictogrammes sont en retrait de 6 px et le texte de 36 px. Fond vert `#20372b`, contour `#4d6650`, valeurs PO `#efcf8b` et XP `#a4d6ef`.
- Une récompense déjà perçue utilise une coche et un libellé, sans montant futur. La fiche retire la mention redondante à côté du nombre de vagues. Les messages de sauvegarde indisponible et du Mythique en préparation restent visibles. Lancer et rejouer gardent leurs boutons et leurs règles actuels.

## Contrôles

Douze cas avec captures avant et après. Les deux factions ont été contrôlées sur une mission ouverte, verrouillée et rejouée, en Héroïque, sur le Mythique en préparation et avec une sauvegarde bloquée. Les différences de pixels restent dans les zones annoncées et les captures de sauvegarde bloquée sont identiques. Le lancement par clavier produit le bon identifiant sur les deux factions. Les suites de référence pour les états et la navigation de campagne passent 1 070 contrôles. Maquette sans modification du jeu.
