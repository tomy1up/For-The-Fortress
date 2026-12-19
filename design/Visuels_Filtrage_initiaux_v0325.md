# Filtrage de l’Archer elfe, du Mage humain et du Lanceur de haches troll

Les cinq planches des types 0, 2 et 3 emploient désormais les mipmaps. Le Mage et le Troll gardent leur illustration de repos, dont la netteté se rapproche de celle des attaques après correction.

Chaque paire présente la garde puis la pose à 45 % de l’attaque. La différence de netteté entre les deux poses était particulièrement visible sur le chapeau du Mage et la crête du Troll. Sur l’Archer, les traits fins de la chevelure perdent un peu de contraste. Sa silhouette et son arc restent distincts.

![Comparaison des trois défenseurs](essais/cadrage_v0325/initiaux0.png)

La planche de désactivation de l’Archer a été contrôlée au chargement uniquement.

Comparaison dans ValleyView à taille native. À gauche, import initial. À droite, après réimportation. Dans chaque moitié, deux poses vers la droite puis les mêmes vers la gauche. Les numéros indiquent les types du catalogue. Les angles supplémentaires ont été vérifiés au chargement. Les captures fixes ne mesurent pas la fluidité.

Examen du diff sur les 5 fichiers d’import. Seule la génération des mipmaps change. Les tests shop_art et animation_library passent 201 et 270 contrôles. Le validateur rapporte 92 dossiers sans problème.
