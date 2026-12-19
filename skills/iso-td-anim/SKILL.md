---
name: iso-td-anim
description: Créer, détourer, importer et vérifier les animations en sprites entiers des unités isométriques de For the Fortress! dans Godot 4.
---

# Animation isométrique

1. Partir obligatoirement de deux références du même personnage, `seed_se.png` de trois quarts face vers la droite et `seed_ne.png` de trois quarts dos vers la droite. Comparer les volumes, la tenue, les mains et les armes avant de dessiner. Si une vue manque, la préparer d’abord.
2. Employer systématiquement ce style de référence.

   > isometric 2D game sprite, clean black ink outlines, cel-shaded coloring, slightly chibi heroic proportions, crisp vector-like finish, solid #00FF00 chroma key background, full body, no ground shadow

3. Dessiner chaque pose et ses intervalles en entier. Aucun pivot de partie, déformation, montage articulé ou duplication pour gonfler la cadence. Utiliser du magenta #FF00FF si le vert efface des détails. Garder une marge autour des pieds et des armes. Préparer une bande horizontale ou une grille régulière par action et direction, d’abord `_se` puis `_ne`. Produire idle, walk, attack et death. Godot applique flip_h aux directions ouest. Vérifier les asymétries puisqu’un miroir inverse aussi le bouclier.
4. Depuis la racine du dépôt, exécuter pour chaque planche, en adaptant les noms et la cadence au geste.

   ```powershell
   python prototype/tools/animation_pipeline/process_spritesheet.py --input walk_se.png --output_dir dist/iso --unit_name guerrier --anim_name walk_se --fps 12 --target_height 256 --loop true
   ```

   Utiliser `--loop false` pour attack et death. En cas d’éléments séparés, ajouter `--grid 4x3` pour quatre colonnes et trois lignes. Pour une grille déjà calée, conserver le repère commun avec `--grid 10x6 --origin 100 186` (exemple du guerrier en cellules de 200 px avec marge pour l’anticrénelage). Le centrage par botte peut sinon faire sauter le buste à chaque changement d’appui. Vérifier le nombre de dessins et le centre des appuis. Une arme au sol peut fausser le repère automatique. Corriger la source si nécessaire. Pour une très longue séquence, garder la feuille horizontale dans dist afin de ne pas dépasser les limites des textures Godot.
5. Afficher les GIF `*_preview.gif` et les planches `*_contact.png` pour validation. Le GIF arrondit les durées au centième de seconde. Comparer aussi dans Godot à ×1, ×2 et en pause, à taille réelle et agrandie. Examiner les raccords, les appuis, la perspective et le lâcher. Distinguer une validation visuelle du branchement dans le jeu.
6. Copier les PNG numérotés et leurs fichiers `*_metadata.json` dans `prototype/assets/units/<unité>/`. Attendre l’import des textures dans Godot. Ouvrir `res://tools/animation_pipeline/godot_importer.gd` et exécuter le script éditeur. Affecter la ressource `<unité>_frames.tres` au champ Frames de la scène héritée de `res://scenes/units/unit_template.tscn`. Régler la faction, les points de passage globaux et impact_frame à partir de zéro, dans les limites des deux attaques. Aucun changement de règles du combat existant.
