# Les douze attaquants des factions sur les quatre diagonales

Atelier Godot du 14 décembre 2026 sur la v0.324. Rendu natif de ValleyView._draw_pillager, à deux cases du départ sur quatre segments rectilignes de cinq cases. Les bandes de sol servent de repères. Chaque colonne montre une direction demandée au jeu. Cette vue fixe ne teste ni la transition au sommet ni les superpositions dans une vague.

Seul le Capitaine orc dispose des quatre marches indépendantes parmi les douze attaquants de faction. Les onze autres utilisent encore le miroir horizontal. Priorité graphique aux deux gardes, dont le bouclier change de côté, puis au Capitaine humain. Le moteur reconnaît déjà les quatre variantes.

Sur la ligne du Garde royal, comparer les deux descentes. La plume et le bouclier s’inversent ensemble. Même constat pour le Garde noir. Le Capitaine orc montre au contraire le dos en montée, avec une occultation différente du bouclier selon le côté. Conserver ce pilote comme témoin. La montée du Capitaine humain laisse encore voir le plastron.

Contrôle croisé des clés de marche des douze fiches avec animation_library.gd. Tests Godot des illustrations, marches, garnisons et du catalogue, respectivement 267, 1 278, 206 et 1 374 contrôles sans échec.

![Alliance](essais/silhouettes_v0324/famille13.png)

![Horde](essais/silhouettes_v0324/famille14.png)
