# Gué · sources de la vallée

Les quatre PNG sont les originaux de travail. Le jeu garde ses ressources dans prototype. La référence commune dd652e07 reste disponible avec l’option historique.

## Grilles

Dans `cases.json`, choisir `maps[id]` ou `maps.common`. Chaque tableau décrit 14 lignes de 23 cases. Lire `lignes[v + 2][u + 2]` car l’origine est (-2, -2). Les deux chapitres partagent dix tracés. Les lignes croissent vers le bas gauche, les colonnes vers le bas droit.

- −1 laisse du vide.
- 0 porte le terrain à hauteur de route.
- Une valeur positive décale le dessus du bloc vers le bas, en pixels sur le dessin double. Diviser par deux à 1280 × 800. Ce bloc appartient au socle.

La géométrie des volumes reste celle du gabarit. La case de construction (i, j) couvre [i, i+1[ × [j, j+1[. Les arêtes extérieures peuvent donc couper une dalle décorative. Ne déplacer ni les piliers ni le plateau pour aligner les joints.

## Chaussée et dalles

À taille de jeu, projeter (u, v) sur (658 + 27 × (u − v), 174 + 13,5 × (u + v)). Le centre des dalles est sur les entiers comme les sommets du chemin. Placer les joints aux demi-entiers. Les indices de couleur sont floor(u + 0,5) et floor(v + 0,5), y compris aux coordonnées négatives.

Pour le Gué, parcourir chaque segment par pas d’une case, extrémités incluses, en dédoublonnant les coudes. Peindre un losange par centre avec les quatre décalages écran (±27, 0) et (0, ±13,5). Teintes proposées #b29f7a, #bca883, #b6a27c selon (u + 5v) modulo 3. Joint #948665 de 0,75 px. Sur les seuls côtés sans voisin routier, filet #283a32 de 2 px. Le pont, les surlignages et les unités gardent leur ordre habituel. Le code de combat reste inchangé. Pour les autres biomes, vérifier les coordonnées des chemins avant d’appliquer cette convention. Ne jamais arrondir les coordonnées de déplacement des ennemis.

## Reproduction locale

Utiliser Node et sharp 0.35.6 (module accessible via NODE_PATH). Depuis un dossier de sortie vide sous dist, lancer `node chemin/vers/build.cjs valley_ford` pour une seule carte. Le générateur écrit le fond et deux PNG nommés selon la carte. Pour la référence déjà branchée, lancer `node chemin/vers/build.cjs common --historique`. Les couleurs du mur, le décalage vertical et la sculpture restent attachés à la géométrie. Les PNG de terrain ne contiennent ni chemin, ni cascade, ni cour.

## Deux dessins facultatifs à tester

- `cascade.svg` uniquement sur valley_ford. Rasteriser à 72 × 280 et afficher dans Rect2(547, 389, 36, 140), juste après la rivière et avant les routes. La chute s’efface dans la brume.
- `cour.svg` sur les dix tracés. Rasteriser à 246 × 108 et dessiner depuis le dernier point projeté de la route + (−12, −5), taille 123 × 54. Remplacer l’aplat et dessiner sous la dernière dalle routière. Les joints de la cour subdivisent les dalles en quatre.

Activer les mipmaps pour les textures de jeu. Aucun branchement livré dans ce dossier.
