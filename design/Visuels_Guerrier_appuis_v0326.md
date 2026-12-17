# Guerrier orc — appuis sur les quatre diagonales

![Boucle des appuis, agrandissement puis taille native](essais/infanterie_v0326/Guerrier_appuis.gif)

À gauche de chaque paire, le guerrier se déplace vers la gauche. Les deux premières vues montent, les deux dernières descendent. La caméra suit le bassin. Les points clairs sur la route donnent la vitesse de défilement. Haut ×3, bas à taille de jeu.

## Essai de marche

Les jambes sont redessinées à chaque pose en atelier Godot. Le pied en appui recule à la vitesse du sol pendant 60 % du cycle. Le retour avance en courbe, avec un décalage d’un demi-cycle entre les pieds. La jambe proche passe devant la jambe éloignée selon la diagonale. Le foulard et la hache restent dans les dessins du buste. La hache reste à droite du personnage.

La distance d’essai est de 181 unités de dessin par cycle, soit environ 12,1 px à taille native. La boucle de deux secondes montre quatre cycles. Le rendu source à 60 images par seconde contient 30 phases par cycle, puis le GIF est encodé à 50 images par seconde.

## Contrôle et limites

Le premier découpage laissait des fragments de jambes fixes sous la tunique. Après correction, une seule composante connexe par silhouette au seuil alpha de 50 % sur les 120 images, pour les quatre vues aux deux tailles. Ce contrôle détecte les fragments séparés et ne juge pas la qualité du geste.

Le buste se déplace encore en bloc. Les bottes ont un modelé simplifié. La prochaine passe doit articuler le transfert de poids aux épaules, détailler les semelles et vérifier la continuité des appuis en virage. Distance et cadence d’atelier, sans modification de la marche en jeu.
