# Format du décor par données — version 1 (v0.176)

Cadre livré par Claude Code le 11 novembre 2026 pour intégrer les décors de Codex (citadelles, terres volcaniques) sans coder carte par carte. Valeurs et placements : habillages de prototype à confirmer en jeu.

## Principe

`prototype/assets/decor/decor.json` décrit, par décor de carte (`citadel`, `volcanic`), des palettes de sol, un calque facultatif et des pièces posées par carte ; les images sont dans les sous-dossiers de `assets/decor/`. Elles sont lues brutes et incluses telles quelles dans le paquet (filtre d'inclusion `assets/decor/*`), leurs empreintes sont contrôlées automatiquement. Sans fichier valide, le jeu garde les repères de couleur neutres.

Code : `scripts/decor_art.gd` (chargeur), `valley_view.gd` (`_draw_decor_props`, palette du sol et des faces, calque de cendres).

## Structure de `decor.json`

```
{"version": 1,
 "citadel": {"assets": {"alliance": {"portail": {"file": "citadelles/alliance_portail.png", "size": [w, h], "anchor": [x, y], "height": 62}, ...}, "horde": {...}},
             "palette": {"alliance": {"ground": [r, g, b], "faces": [[r, g, b], [r, g, b]]}, "horde": {...}},
             "placements": {"citadel_gates": [{"object": "portail", "xy": [7.2, 0.5]}, ...]}},
 "volcanic": {"assets": {...}, "palette": {"ground": [...], "faces": [...]}, "overlay": {"file": "volcan/Texture_cendres.png", "position": [391, 178]}, "placements": {"volcano_threshold": [...], ...}}}
```

- `size` et `anchor` en pixels de l'image ; `height` = hauteur affichée de l'image entière en pixels de jeu (l'échelle en découle) ; l'ancre est posée sur le point logique `xy` (coordonnées de plateau, projetées par le jeu).
- `faces` : face droite puis face gauche du plateau.
- `citadel` : l'architecture et le sol sont ceux du **camp adverse** de celui qui joue (citadelle de la Horde quand on joue l'Alliance). Les placements sont communs aux deux camps ; la forteresse du joueur est inchangée.
- `volcanic` : commun aux deux camps. Le calque `overlay` est dessiné après la couleur du sol, avant la chaussée.
- Les pièces sont dessinées sous les unités et l'interface, après la chaussée.

## Cartes décorées

- Volcan : les 20 cartes des missions 61 à 80 (six pièces chacune, six types de pièces depuis les variantes de Codex en v0.178 ; placements vérifiés par test contre les marges des routes et des emplacements).
- Citadelle : les vingt cartes des missions 81 à 100 (extension de Codex en v0.178 ; marges contrôlées par test pour les deux camps).
- Marais : calques d'eau des tronçons inondés sur Les Eaux Mortes (51) et Le Carrefour des Eaux (58) (`marsh.overlays` dans `decor.json`, voir ci-dessous).

## Ajouter ou modifier

1. Déposer les images dans `assets/decor/<dossier>/` et compléter `decor.json`.
2. Vérifier : `python prototype/tests/run_regression.py --test test_decor_art.gd` (images présentes et de la bonne taille, ancres, placements dans le plateau et à 1 unité des emplacements, 0,9 de la chaussée).
3. Contrôler en jeu dans les deux camps (survol, portées, annonces d'entrée, tri en profondeur) avant d'étendre.

## Calques d'eau des marais (v0.178)

`decor.json` : `"marsh": {"overlays": {"<id de carte>": {"file": "eaux/<png>", "position": [x, y], "size": [w, h], "routes": [...], "flooded": [...]}}}`. Le PNG est dessiné à `position` (coordonnées d'écran du plateau, origine isométrique du jeu) après la chaussée et avant les emplacements et les unités ; il remplace le repère bleu provisoire des tronçons inondés. Sans PNG (ou carte non décrite), le repère bleu est conservé. Les champs `routes` et `flooded` recopient la géométrie sur laquelle le calque a été dessiné : `tests/test_decor_art.gd` les compare à la carte réelle et échoue si la géométrie évolue sans nouveau calque. Les règles de régénération restent portées par les données `flooded` du modèle.

## Terrains peints (27 décembre 2026)

`decor.json`, entrée `terrains.<biome>`. Chemins relatifs à `assets/decor/`. Exemple complet : `terrains.ford`.

| Champ | Contenu |
| --- | --- |
| `backdrop` | Fond opaque, 1280 × 800 |
| `top` | Matière des dalles, carrée, qui se répète. Une répétition couvre 900 / 85 ≈ 10,6 cases |
| `wall` | Matière des parois, 660 × 660, qui se répète, en pixels du dessin double |
| `cells` | Fichier JSON des silhouettes, au format de `design/essais/decors_biomes/gue/cases.json` |
| `colors` | `top_gain`, `top_offset`, `top_stone` (dalles grises), `wall_gain`, `wall_offset`. Couleur affichée = dessin × gain + décalage ; décalages de 0 à 255 |
| `sculpture` (facultatif) | `file`, `at` (coin haut gauche, dessin double), `cells` (cases de façade qui la portent), `shadow` (centre et demi-axes de l'ombre). Absente d'une carte où l'une de ces cases est vide |
| `yard` (facultatif) | `file` et `rect` : décalage depuis la fin du chemin, puis taille à l'écran |

- **Cases** : `origin`, puis `maps.<id de carte>` ou `maps.common` : une ligne par `v`, une colonne par `u`. −1 = vide, 0 = sol à hauteur de route, valeur positive = dessus du bloc abaissé, en pixels du dessin double. La case (i, j) couvre [i, i+1[ × [j, j+1[.
- **Dalles** : centres aux coordonnées entières, joints aux demi-entiers, dans tous les biomes. Une case porte donc quatre quarts de dalles.
- Biomes : `ford` (missions 1 à 20), `slate` (21 à 40), puis `marsh`, `volcanic`, `citadel`, `desert`, `mine`, `sky`, `coast`, `necro`. `citadel` se divise en `alliance` et `horde` : c'est le camp de la citadelle affichée, donc l'adversaire.
- Images qui se répètent ou qui sont réduites à l'écran : mipmaps activés dans leur `.import`.
- Code : `DecorArt.terrain()`, `terrain_board.gd`, `road_tiles.gd`.
- Contrôle : `python prototype/tests/run_regression.py --test test_decor_art.gd`.
- Décision, contenu et limites : [Decors_biomes.md](Decors_biomes.md).

## Revue visuelle obligatoire de chaque carte

Retours du porteur, 30 décembre 2026. Reprendre cette liste à chaque nouvelle peinture ou modification du cadrage, du chemin ou des entrées. Le Gué sert de référence pour la continuité du sol et le niveau de finition. Cette exigence vaut pour chaque carte des dix biomes, y compris les variantes qui partagent une peinture. Composer le lieu autour du tracé réel, en faisant entrer ses reliefs, ses matières et ses ombres dans les espaces entre les virages. Une fois les routes masquées, le terrain doit encore expliquer où l’on peut marcher et d’où arrivent les unités. Une fois les routes rétablies, suivre chaque franchissement de rive à rive et vérifier sur quoi reposent les six emplacements et toute la cour. Varier ces liens selon le lieu.

- [ ] Vérifier la scène entière en 1280 × 800, avec et sans interface. Une seule perspective et une même échelle de détail relient terrain, flancs et arrière-plan. Suivre les assises des murs, les racines, les rives et les niveaux d’eau. Les ouvertures font partie de la structure. Aucun faux passage ni élément déformé ou suspendu.
- [ ] Dès le croquis, vérifier chaque entrée dans la projection du plateau. Tracer le seuil entre les deux appuis et prolonger les bords de la voie dans la profondeur. Les montants restent verticaux, le linteau parallèle au seuil, les assises et les parois intérieures suivent les axes du terrain. Rejeter une façade de face sur une voie oblique. Contrôler aussi les volumes naturels, les ombres et les raccords du reste de la carte.
- [ ] Comparer les passages entre eux puis avec les autres cartes du biome. Donner à chacun une silhouette et une construction que le relief explique. Refuser les rangées de portes clonées, même avec des accessoires différents. Un miroir, un changement de teinte ou de cadrage ne donne pas une identité propre à une carte.
- [ ] Mesurer la place réellement disponible sous la voûte et entre les appuis au plan de franchissement. Superposer les silhouettes en marche, armes et poings compris. Si une unité ne tient pas, repeindre le passage avec la marge minimale utile. Ne jamais compenser par une réduction du personnage, une découpe ou un décalage de son apparition.
- [ ] Superposer chaque axe réel et les deux bords du chemin au point d’apparition. Les prolonger dans le passage. Le couloir doit rester libre et à largeur constante. Préserver la trajectoire, les virages, les voies adjacentes et l’accès à la cour.
- [ ] Contrôler le pavage à vide. Les pierres suivent la perspective, la matière et la lumière du biome. Les joints et les deux bordures disparaissent progressivement avec le sol dans l’ombre. Refuser toute première dalle visible, coupure transversale ou bande de terrain nu au seuil.
- [ ] Pour chaque mission, regarder chaque entrée en 1280 × 800 à 100 %, à vitesse normale, puis à ×0,25 et image par image. Faire passer le Colosse et le Golem de magma depuis le fond du passage jusqu’au dégagement du pied arrière. Rejouer les voies ensemble avec les défenseurs et les numéros. Inspecter aussi les bords sous agrandissement sans lisser.
- [ ] Comparer à l’entrée vide dans le même cadrage. Suivre au pixel près la courbe intérieure du tronc, les racines, la roche, les chapiteaux, les deux montants, la herse, les poutres et les lanternes suspendues. Une ligne horizontale commune ne suffit pas. Avant le franchissement, aucun pixel de l’unité, de son arme ou de son ombre ne recouvre le premier plan. Vérifier également l’absence de vide entre la silhouette occultée et le bord visible du décor.
- [ ] Suivre le sommet du crâne, la masse et son manche, les deux épaules, les poings puis les pieds. Refuser toute découpe flottante, membre isolé, transparence à travers un obstacle, tremblement ou changement de taille. Au seuil, vérifier le passage progressif devant le côté éloigné puis le dégagement complet du côté proche. Si le volume du passage est insuffisant, revoir le décor. L’unité doit émerger de l’intérieur, sans surgir au milieu du chemin.
- [ ] Rejouer systématiquement les cas témoins après modification du rendu commun. Vérifier le tronc des missions 4 et 14, les trois lanternes et les plafonds distincts des missions 29 et 39, le chapiteau gauche de la troisième arche de la 55 et le sol éclairé de la 110. Contrôler aussi les voies voisines des missions 47 et 180. Une correction locale impose de revoir toutes les cartes qui réemploient le décor.
- [ ] Régénérer les captures après chaque correction. Comparer les pixels protégés à l’image vide, contrôler que le lecteur conserve le résultat Godot et vérifier la continuité de la zone visible. Les mesures de surface seules ne détectent ni un débordement ponctuel ni un mauvais contour. Consigner séparément les contrôles automatiques, la revue visuelle individuelle et la validation dans le jeu publié.
- [ ] Contrôler les deux factions, les emplacements, la cour, la forteresse et les panneaux. Consigner séparément pour chaque mission la perspective, le gabarit de chaque passage et l’originalité de la composition. Indiquer ce qui a été réellement examiné, les corrections et les contrôles restant à faire. Les planches et mesures complètent la revue individuelle.
