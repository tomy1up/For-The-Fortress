# Noms des défenseurs dans le détail d’une offre

Maquette contrôlée sur la v0.320, acceptée pour le prototype par le porteur le 10 décembre 2026. À intégrer.

![Comparatif à taille de jeu des sept noms qui passaient à la ligne](essais/offres_noms_v0320/Noms_des_defenseurs.png)

Les noms des défenseurs tiennent sur une ligne à 15 px, avec les portraits et les valeurs avant et après en place. Les noms restent libellés comme dans le jeu.

## Pour l’intégration

Dans les lignes par défenseur de `OfferSheet`, réserver 194 px au nom à partir de x = 56. Commencer les statistiques à x = 258, au pas de 144 px, avec 140 px utiles par colonne. Conserver les cinq colonnes, leurs rangées supplémentaires et les hauteurs de ligne. Reprendre les valeurs, les couleurs et les tailles de texte actuelles.

## Contrôles de l’atelier

Sept cas avant et après obtenus dans le détail d’« Armes affûtées », avec une unité de boutique et les trois unités de base de sa faction. Les différences de pixels restent dans les lignes de statistiques et les données de partie restent identiques. Le balayage utilise les données d’aperçu des offres aux niveaux 1 et 4 (spécialisation 0 au niveau 4), dans les deux factions. Sur 3 638 mesures de statistiques, la plus large occupe 132 px et le nom le plus long occupe 191 px.

La suite ciblée `test_offer_sheet_v313.gd` passe sur le jeu actuel (38 919 contrôles Godot). L’atelier vérifie séparément la mise en page proposée.
