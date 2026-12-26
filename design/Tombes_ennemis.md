# Mort des ennemis : la tombe

**Décision du porteur, 26 décembre 2026.** Un ennemi éliminé ne chute pas : il se transforme en pierre tombale, dans l'esprit de *Worms Armageddon* (« quelque chose de plus authentique », puis « c'est bien mieux un truc dans ce sens avec la tombe ! »). **Chaque unité a sa propre tombe** (« il va falloir faire des tombes spécifiques par unité »). Cette décision remplace la chute du Guerrier orc du 25 décembre, jamais publiée ; elle reste sur la branche `feature/unite-orc-chute`, comme archive.

## Déroulement (réglage de prototype à confirmer)

Durée totale : 0,8 s de combat, pour toutes les unités.

| Instant | Ce que l'on voit | Qui le dessine |
| --- | --- | --- |
| 0 à 0,13 s | L'ennemi sursaute, puis s'écrase sur place, dans sa pose du moment | Le jeu |
| 0,05 à 0,35 s | Nuage de poussière | Le jeu (`effect.tomb_dust`) |
| 0,10 à 0,42 s | La tombe surgit, rebondit, se balance un peu | Le jeu, à partir d'**une image par unité** |
| 0,42 à 0,58 s | La tombe est immobile et lisible | |
| 0,58 à 0,80 s | Elle s'enfonce derrière sa butte de terre, petit nuage, la route est libre | Le jeu |

La tombe disparaît, contrairement à *Worms* : sur la route, des tombes qui restent cacheraient les ennemis suivants.

Un ennemi dont la tombe n'est pas encore livrée garde sa mort actuelle. **Le Golem de magma garde son éclatement, sans tombe** (décision du porteur, 26 décembre 2026 : « Garder l'éclatement ») : il montre la naissance de ses deux Braises, une information de jeu.

## Commande à Codex

**À livrer : une image par unité, plus une butte de terre commune.** Aucune animation, une seule vue pour les quatre directions.

- **Fichier de jeu** : `prototype/assets/tombs/ID.png`, par exemple `prototype/assets/tombs/enemy.horde.warrior.png`. PNG transparent de **256 × 256 px**. Même échelle que les cases de marche : le Guerrier orc y mesure 135 px de haut.
- **Source** : `design/essais/tombes/ID.png`, 1024 × 1024 px, dont le fichier de jeu est la réduction exacte par 4.
- **Place** : milieu du bas de la pierre en **(128, 208)** dans le fichier de jeu. La pierre descend jusqu'à y = 212, coupée droit : la butte cache cette coupe.
- **Taille** : pierre et objets dans **120 px de large et 105 px de haut** au plus, à peu près centrés. Le jeu agrandit ensuite selon l'unité : ne pas agrandir la tombe d'un boss.
- **Sans** terre, ombre au sol, poussière ni texte : le jeu les ajoute, ou ils seraient illisibles.
- **Butte commune** : `prototype/assets/tombs/butte.png`, mêmes dimensions, centrée sur (128, 208), 90 à 100 px de large et 20 à 25 px de haut. Elle passe devant le bas de la pierre.
- **Style** : celui des unités. Contour noir de 7 px dans la source, lumière en haut à gauche, volume en trois-quarts comme le plateau, face tournée vers le bas à gauche.

**Le jugement se fait à taille de jeu** : la tombe y fait environ 25 px de haut. À cette taille, on doit reconnaître l'unité. Donc une silhouette nette et **un ou deux objets, gros**, pris sur la peinture de l'unité (mêmes couleurs, même dessin), plutôt que des gravures. Deux tombes d'un même camp ne doivent pas se confondre.

**Trois familles de pierres**, pour lire le camp avant l'unité :
- **Alliance** : pierre claire taillée, sommet régulier, liseré bleu ou doré.
- **Horde** : pierre sombre et brute, ébréchée, os ou défenses.
- **Créatures neutres** : pas de pierre taillée. Rocher, cairn ou souche de leur milieu.

**Essai déjà vu par le porteur** : `design/essais/tombes/essai_guerrier_orc.png` et `design/essais/tombes/essai_en_combat.png`, dessinés par Claude Code avec le bandeau et la hache de ta peinture. L'idée est retenue ; le dessin est à refaire.

### Objets proposés

Propositions de Claude Code, à partir des peintures. Codex peut en changer si un autre objet se lit mieux.

| Unité | Identifiant | Ce qui la fait reconnaître |
| --- | --- | --- |
| **Lot 1 — pilote** | | |
| Guerrier orc | `enemy.horde.warrior` | Bandeau rouge noué sur la pierre, hache plantée derrière |
| Fantassin humain | `enemy.alliance.infantry` | Casque à large bord posé sur la pierre, épée |
| **Lot 2 — factions** | | |
| Éclaireur gobelin | `enemy.horde.scout` | Deux grandes oreilles taillées dans la pierre, deux dagues croisées |
| Colosse troll | `enemy.horde.colossus` | Masse à pointes, casque à pique ; pierre large |
| Garde noir | `enemy.horde.guard` | Capuche violette, bouclier noir à losange |
| Chef de guerre orc | `enemy.horde.warchief` | Épaulière rouge à cornes, grande hache ; la plus imposante de la Horde |
| Capitaine orc | `enemy.horde.garrison` | Grand bouclier rouge et gris appuyé devant, casque de fer |
| Éclaireur elfe | `enemy.alliance.scout` | Capuche bleue pointue, deux dagues courbes |
| Brise-remparts nain | `enemy.alliance.siegebreaker` | Marteau posé, barbe rousse tressée ou casque doré ; pierre trapue |
| Garde royal | `enemy.alliance.guard` | Casque à plumet bleu, bouclier bleu à losange doré |
| Maréchal | `enemy.alliance.marshal` | Casque à cimier bleu et or, cape drapée, épée ; la plus imposante de l'Alliance |
| Capitaine humain | `enemy.alliance.garrison` | Hallebarde, casque plat, pan bleu à chevrons |
| **Lot 3 — créatures** | | |
| Loup | `enemy.neutral.wolf` | Rocher en tête de loup, oreilles dressées, queue grise |
| Sanglier | `enemy.neutral.boar` | Rocher à crinière rousse et deux grosses défenses |
| Ours | `enemy.neutral.bear` | Gros rocher à deux oreilles rondes, marque de griffes |
| Tortue | `enemy.neutral.turtle` | Sa carapace moussue dressée en guise de pierre |
| Gueule-de-Vase | `enemy.neutral.drowned` | Pierre couverte de vase, crête verte, feuilles |
| Aigle | `enemy.neutral.eagle` | Cairn, tête dorée ou deux grandes plumes brunes |
| Revenant | `enemy.neutral.revenant` | Croix de bois et haillons violets, main d'os qui sort |
| Bouquetin | `enemy.neutral.ibex` | Rocher à deux grandes cornes annelées |
| Braise | `enemy.neutral.ember` | Petit rocher fendu, dernière lueur orange |
| Scorpion | `enemy.neutral.scorpion` | Pierre de sable, queue à dard dressée derrière |
| Taupe | `enemy.neutral.mole` | Taupinière, deux grosses pattes griffues |
| Crabe | `enemy.neutral.crab` | Rocher de plage, deux pinces rouges levées |

### Ordre et contrôle

1. Lot 1 et la butte dans un premier commit poussé sur `art/codex`, puis une entrée dans ta boîte. Claude Code les met aussitôt dans le jeu pour que le porteur juge en combat.
2. Enchaîner les lots 2 et 3 sans attendre, un commit par lot. Un retour du porteur sur le lot 1 s'applique aux suivants.
3. Pour chaque lot, une planche à taille de jeu : toutes les tombes à 25 px de haut, sur l'herbe et sur la route, puis les mêmes ×4, dans `design/essais/tombes/planche_lotN.png`.

Le code n'attend rien d'autre : une image posée dans `prototype/assets/tombs/` est prise par le jeu. `test_tomb_art.gd` contrôle le nom, la taille, l'appui et l'encombrement de chaque image.

## État

| Lot | État |
| --- | --- |
| Essai du Guerrier orc | Vu par le porteur le 26 décembre, remplacé par le dessin de Codex |
| Lots 1 à 3 | Livrés par Codex le 26 décembre (`b797b007`, `5e81ba9b`, `c62de6fb`) et mis dans le jeu le même jour sur `feature/mort-tombe`. **Adoptés par le porteur le 26 décembre 2026** (« Oui, je les adopte »), publiés dans la v0.346 (« Dans la 0.346 ») |

Regardé en combat le 26 décembre : les 24 tombes, chacune dans son biome, à ×1,5 et au ralenti ; files serrées, boss avec ses gardes, Taupe tuée sous terre, Aigle en vol. Le Revenant ne laisse sa tombe qu'à sa mort définitive, après s'être relevé.
