# Filtrage de Gueule-de-Vase, de l’Aigle et du Revenant

Les dix planches des profils 9, 11 et 12 ont été réimportées avec mipmaps. Les seize poses de relève conservent leur enchaînement. Le Loup et le Sanglier restent intacts.

Chaque moitié présente les quatre diagonales de chaque profil. Les contours des ailes et des jambes du Revenant sont moins crénelés. À cette taille les doigts et les motifs des plumes se fondent davantage. Le contrôle porte sur le filtrage des trois grandes planches de marche par unité.

![Marche et vol](essais/cadrage_v0325/Neutres.gif)

![Image centrale](essais/cadrage_v0325/npair25.png)

La relève après import est présentée séparément de gauche à droite sur deux rangées. Le passage de la position au sol à la station debout reste visible. Le test revenant passe 44 vérifications.

![Relève après import](essais/cadrage_v0325/releve.png)

Comparaison dans ValleyView à taille native. À gauche, import initial. À droite, après réimportation. Les 35 images du GIF à 50 images par seconde correspondent à un déplacement piloté de 1,75 case par seconde. Le retour au point initial est la reprise du comparatif. Le PNG central conserve les couleurs du rendu Godot.

Examen du diff sur les 10 fichiers d’import. Seule la génération des mipmaps change. Les tests enemy_art, enemy_walk et animation_library passent 267, 1 278 et 270 contrôles. Le validateur rapporte 92 dossiers sans problème.
