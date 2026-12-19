# Guerrier orc — marche isométrique

[Lecture Godot à ×1 et ×2](Marche.mp4) · [Face](walk_se_preview.gif) · [Dos](walk_ne_preview.gif) · [Planche de face](walk_se_contact.png) · [Planche de dos](walk_ne_contact.png)

Essai autonome. La pose de face vient du premier personnage de `prototype/assets/enemies/rosters/horde_v003.png`. La pose de dos vient de la case supérieure droite de [l’étude des quatre angles](../infanterie_v0326/infanterie_guerrier.png). Les sources transparentes conservent le vert de la peau. La seconde partie de la marche de face initiale répétait le même genou. Les poses 15 à 23 viennent de source_step. Les deux planches utilisent 24 dessins entiers par seconde, sans interpolation ni pièces articulées. Le script assembler.gd place les silhouettes entières sur un repère commun à partir des mesures de cases.json.

Pour reproduire dans un projet Godot de test contenant les scripts, la scène et l’importeur de prototype, depuis la racine du dépôt avec les dépendances installées et les variables $gd et $lab réglées sur Godot console et la copie de test, utiliser PowerShell.

```powershell
$art=(Resolve-Path design/essais/guerrier_iso).Path
& $gd --path $lab --rendering-method gl_compatibility --script "$art/assembler.gd" -- $art
foreach ($k in 'se','ne') {
    python prototype/tools/animation_pipeline/process_spritesheet.py --input "$art/walk_$k.png" --grid 6x4 --origin 128 250 --target_height 160 --fps 24 --output_dir "$lab/assets/units" --unit_name orc_iso --anim_name "walk_$k"
}
Copy-Item "$art/atelier.gd" "$lab/atelier.gd"
& $gd --headless --path $lab --import
& $gd --path $lab --fixed-fps 60 --script res://atelier.gd -- $lab
& $gd --path $lab --fixed-fps 60 --script res://atelier.gd -- $lab west
```

La vidéo réunit les 480 images vers la droite puis les 480 vers la gauche. En haut, lecture agrandie à vitesse normale. En bas, deux trajets de 36 et 72 px/s, barres de vie masquées. Deux tours agrandis consécutifs donnent le même rendu aux 60 instants comparés dans les deux sens. La pause de six rendus est testée hors vidéo. Le miroir inverse la main apparente. La transition des dessins 23 à 24 de face reste sensible au niveau des bottes. Pas de validation en mission ni de remplacement des animations publiées.
