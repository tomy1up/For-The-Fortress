# Guerrier orc — appuis sur les quatre diagonales

> Archive du 18 décembre 2026. Essai articulé écarté par le porteur. Ne pas intégrer ni reprendre cette méthode.

![Boucle des appuis, agrandissement puis taille native](essais/infanterie_v0326/Guerrier_appuis.gif)

À gauche de chaque paire, le guerrier se déplace vers la gauche. Les deux premières vues montent, les deux dernières descendent. La caméra suit le bassin. Les points clairs sur la route donnent la vitesse de défilement. Haut ×3, bas à taille de jeu.

## Essai de marche

Les jambes sont redessinées à chaque pose en atelier Godot. Le pied en appui recule à la vitesse du sol pendant 60 % du cycle. Le retour avance en courbe, avec un décalage d’un demi-cycle entre les pieds. La jambe proche passe devant la jambe éloignée selon la diagonale. Le foulard et la hache restent dans les dessins du buste. La hache reste à droite du personnage.

La distance d’essai est de 181 unités de dessin par cycle, soit environ 12,1 px à taille native. Les points sont espacés de deux cycles. La boucle de 1,6 s montre deux cycles de 40 poses à 50 images par seconde. Le rendu et le GIF ont la même cadence.

## Contrôle et limites

Dans la première boucle, le repère au sol avançait deux fois trop vite et la fiche indiquait à tort quatre cycles. Le repère et le pied en appui parcourent désormais la même distance. Sur les quatre vues agrandies, entre les images 0 et 7, le point parcourt 6,29 px pour 6,34 px attendus. Les rendus 0 et 80 sont identiques au pixel près. Le GIF contient 80 images de 20 ms.

Le talon se lève en fin de poussée et la pointe remonte avant le contact. La semelle suit la pente de la route. Le contrôle séparé sur fond transparent échantillonne 120 phases par direction et par taille. Les 960 silhouettes ont chacune une seule composante connexe au seuil alpha de 50 %. Ce contrôle détecte les fragments séparés et ne juge pas la qualité du geste.

Le buste se déplace encore en bloc. La prochaine passe doit articuler le transfert de poids aux épaules et vérifier la continuité des appuis en virage. Distance et cadence d’atelier, sans modification de la marche en jeu.
