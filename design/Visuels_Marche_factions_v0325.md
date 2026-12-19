# Filtrage des douze attaquants de faction

Les 38 textures des attaquants de faction utilisent les mipmaps. Le contour des deux gardes est plus régulier. La latéralité des onze marches en miroir reste à corriger séparément.

Dans chaque moitié, deux vues de l’Alliance sur vert et deux de la Horde sur gris. Les rangées correspondent aux profils 1, 4, 5, 6, 7 et 10. Les diagonales du casque, des boucliers et des épaulières présentent moins de marches. Les petits visages des éclaireurs perdent du détail. Le Capitaine orc garde ses quatre vues dessinées. Sa texture d’élimination a été contrôlée au chargement uniquement.

![Marche comparée](essais/cadrage_v0325/Marche.gif)

![Image centrale](essais/cadrage_v0325/walkpair25.png)

Ces textures représentent 84 044 648 pixels de base. Si les 38 sont résidentes en même temps en RGBA8, les niveaux supplémentaires représentent environ 107 Mio. Estimation théorique à distinguer d’une mesure de mémoire en partie. Les fichiers PNG, la cadence et les points d’appui restent inchangés.

Comparaison dans ValleyView à taille native. À gauche, import initial. À droite, après réimportation. Les 35 images du GIF à 50 images par seconde correspondent à un déplacement piloté de 1,75 case par seconde. Le retour au point initial est la reprise du comparatif. Le PNG central conserve les couleurs du rendu Godot.

Examen du diff sur les 38 fichiers d’import. Seule la génération des mipmaps change. Les tests enemy_art, enemy_walk et animation_library passent 267, 1 278 et 270 contrôles. Le validateur rapporte 92 dossiers sans problème.
