# Cadre des cartes de bonus héroïques

Proposition d’habillage pour la v0.272. Le cadre ambre aux angles biseautés distingue le bonus héroïque dès le choix de la carte. Le fond olive sombre garde les textes clairs lisibles. Le libellé « Héroïque » continue d’identifier la rareté par son nom.

[Comparaison à taille native](essais/carte_bonus_heroique_v0272/Cadre_heroique_en_jeu.png) · [PNG du cadre](essais/carte_bonus_heroique_v0272/cadre_bonus_heroique.png)

Le PNG transparent mesure 96 × 96 px. Dans Godot, le poser en fond de carte avec un StyleBoxTexture, 24 px de marge de texture sur chaque côté et un centre étiré. Les coins gardent ainsi leur taille dans la carte de choix et dans les petits formats des bonus acquis. Appliquer le cadre aux cartes héroïques visibles et rétablir le fond standard quand un emplacement réutilisé reçoit une autre rareté. La fiche de détails conserve son fond actuel.

Sur les six captures de choix de bonus, les différences de pixels sont limitées à la carte héroïque, en première position côté Horde et en troisième côté Alliance. L’offre composée de bonus ordinaires, rares et épiques est identique avant et après. Une [capture de la liste des bonus acquis](essais/carte_bonus_heroique_v0272/Cadre_heroique_bonus_acquis.png) confirme le rendu sur les deux rangées de cartes compactes. Les suites de rareté, aperçu des bonus et bonus héroïques passent (55 967 contrôles). Habillage validé pour le prototype par le porteur le 29 novembre 2026 (lot fe3b26f3).
