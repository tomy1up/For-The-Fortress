# Comparer les prix dans les offres de bonus

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Prix des recrues et des améliorations avec Marché noir](essais/bonus_prix_v0298/Marche_noir_Comparatif.png)

[Voir Fortune royale et son versement côté Horde](essais/bonus_prix_v0298/Fortune_royale_Horde.png)

La fiche place les recrutements et les améliorations côte à côte quand les deux sont concernés. Les portraits identifient les recrues disponibles. Chaque ligne affiche le prix avant et après, avec le nouveau prix en vert pour une économie ou en corail pour un surcoût. Fortune royale affiche son versement immédiat au-dessus des prix futurs.

## Pour l’intégration

- Prendre la liste des recrues et les valeurs dans `bonus_preview`. Afficher une colonne si au moins un de ses prix change. Utiliser une position de départ commune si une seule colonne est visible. Garder les montants entiers calculés par le modèle, le repère du versement immédiat et la précision sur les achats déjà payés.
- Cadres de 476 px au pas horizontal de 501 px, rangées de 34 px au pas vertical de 37 px. Les portraits de recrues occupent 28 × 30 px. Conserver la description, le bouton de choix et le retour. Les pictogrammes près du titre restent un lot séparé.

## Contrôles de l’atelier

24 captures sur six offres, dans les deux factions. Le catalogue d’essai comprend les trois recrues de mission, une alternative de boutique et une unité héroïque. Les 70 lignes affichées tiennent dans la zone sans défilement dans ces essais. Les prix de l’aperçu et le versement ont été comparés aux valeurs du modèle après le choix. Les douze comparaisons d’images limitent le changement à la zone des prix. La suite ciblée du panneau passe avec 70 contrôles Godot et 17 contrôles Python.
