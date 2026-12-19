# Filtrage des douze renforts restants de la boutique

Les 57 planches des types 14, 16, 18, 20, 24, 25, 26, 28, 29, 31, 39 et 44 utilisent les mipmaps. Les PNG et les timings sont inchangés.

Garde puis instant de départ. Sur le Piquier et la Fronde, les diagonales sont plus continues. Les traits du visage de l’observateur sont plus doux. Son fanion reste lisible sur les deux fonds.

![Piquier, Arbalète lourde, Fronde, Observateur, Alchimiste et Veilleur](essais/cadrage_v0325/renforts0.png)

Le contour du bras du Lanceur de masse et les épaulières du Lance-épieu présentent moins de marches. Le tube de la Sarbacane reste visible en silhouette.

![Lance-éclats, Lance-épieu, Hache en chaîne, Lanceur de masse, Sarbacane et Gobelin des braises](essais/cadrage_v0325/renforts1.png)

Comparaison dans ValleyView à taille native. À gauche, import initial. À droite, après réimportation. Dans chaque moitié, deux poses vers la droite puis les mêmes vers la gauche. Les numéros indiquent les types du catalogue. Les angles supplémentaires ont été vérifiés au chargement. Les captures fixes ne mesurent pas la fluidité.

Examen du diff sur les 57 fichiers d’import. Seule la génération des mipmaps change. Les tests shop_art et animation_library passent 201 et 270 contrôles. Le validateur rapporte 92 dossiers sans problème.
