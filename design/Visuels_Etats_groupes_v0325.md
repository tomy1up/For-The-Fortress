# États des renforts dans une vague dense

Sur le pont, la volatilité disparaît derrière le groupe voisin. Proposition pour Claude dans le mode compact de ValleyView — rapprocher les trois pictogrammes de leur barre de vie et conserver le dessin des cibles isolées. Maquette sans changement du jeu.

La première planche compare deux espacements de 1,65 et 0,73 case dans le rendu actuel. Alliance en haut, Horde en bas. Le Prêtre guerrier et l’Ancien des tribus confèrent leur aura à l’allié à gauche. Le givre reste au sol sous un ennemi sur deux. Les états des six attaquants sont imposés pour éprouver le cumul, sans supposer que la composition de boutique permette de les appliquer tous ensemble.

La seconde planche reprend le groupe serré. À gauche, la troisième cible perd son éclat orange et les pastilles voisines se confondent. À droite, le losange rose, la pièce dorée et l’éclat orange se distinguent au-dessus des jauges. Les repères au sol et les sprites restent inchangés.

Pour le cas le plus compact, centrer le groupe 7 px au-dessus de la barre, sur un fond sombre arrondi haut de 10 px. Espacer les centres de 9 px et conserver l’ordre marque, pillage, volatilité. Garder les règles de profondeur et les délais du jeu. Avant intégration, vérifier la transition progressive et les intersections de routes. Les petits signes perdent du détail et un chevauchement reste possible lorsque deux unités se superposent.

Les contrôles shop_effects et boss_status passent respectivement 181 et 172 vérifications sur le jeu actuel. La proposition a été contrôlée en atelier sur les deux captures fixes.

![États des renforts dans une vague dense](essais/etats_v0325/dense.png)

![États des renforts dans une vague dense](essais/etats_v0325/compact.png)

## Inspection au confluent

![Sans inspection à gauche et avec inspection locale à droite](essais/etats_v0325/Inspection.png)

Mission 70, Le Cœur du Volcan. Les six ennemis se répartissent par deux sur les trois voies. Les deux colonnes utilisent les signes compacts proposés. Sur la gauche, la rangée de trois états empiète sur la pièce du voisin. À droite, le survol du quatrième ennemi souligne ses trois signes et les relie à sa jauge. Les autres unités conservent leurs jauges et leurs repères de sol.

Le cadre de 36 × 14 px est centré 14 px au-dessus de la barre. Dans cet essai, les pastilles voisines à moins de 32 px de la cible sont masquées pendant l’inspection. Les deux groupes éloignés à gauche restent visibles. Pour une intégration, préférer un test de recouvrement des cadres pour préserver les voisins lisibles et restituer les signes dès la fin du survol. Conserver le tri par profondeur.

Capture pilotée à taille native sur les deux factions. Le seuil reste expérimental, les changements de cible en mouvement restent à contrôler. Les tests shop_effects et enemy_inspection du jeu passent respectivement 181 et 86 vérifications.
