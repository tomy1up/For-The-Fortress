# Crabe pilleur · Pose fixe

Pose fixe approuvée le 29 novembre 2026 (5c5be361) pour le profil 18, `enemy.neutral.crab`, qui apparaît à partir de la quatrième vague des missions 171 à 180. Carapace corail, balanes pâles, pattes courtes et pinces épaisses. Une petite pièce coincée dans une pince rappelle son rôle. Le vol d’or survient à l’arrivée à la forteresse, selon les règles du jeu.

[Avant-après sur le plateau](essais/crabe_v0270/Crabe_sur_le_plateau.png) · [Dessin source transparent](essais/crabe_v0270/source_crabe.png)

Le PNG de plateau `prototype/assets/enemies/rosters/crabe_pilleur_v001.png` est préparé à 98 × 59 px. Cadre (0, 0, 98, 59), ancre (42, 51), hauteur 35,5 px. La pince au premier plan descend jusqu’à 4,82 px sous l’ancre. Au branchement, retirer la teinte provisoire du profil 18 et adapter ses assertions de teinte et d’ancrage. La pose fixe utilise le retournement horizontal du jeu. Le port de la pièce et la démarche latérale seront à vérifier sur les vues de marche.

56 captures avant et après remplacement sur la v0.270, missions 171 et 174, vague 4, Alliance et Horde, avant et pendant la brume. Positions, orientations et états de brume relevés identiques avant et après dans les quatre séries. Les trois suites ciblées totalisent 1 300 contrôles réussis dans la copie d’essai.

Dessin produit avec l’outil d’image intégré, avec la Tortue gardienne comme référence de style. Consigne utilisée

> Create one original Coastal Plunder Crab game sprite for the same stylized isometric fantasy tower defense as the turtle reference, used only for style. This is a natural shore crab with a broad low russet and burnt coral shell, a few muted seafoam barnacles, two clearly separate chunky pincers held forward, exactly four pairs of short pointed jointed walking legs rooted in the sides (far legs can be partly occluded), distinctly compact body with two small ochre eyes on stalks. Rounded broad body with crisp chunky cel-shaded facets, dark clean brown ink outlines, matte graphic shapes, well-separated negative spaces between pincers and legs. One small dull brass coin naturally wedged in a raised claw, if clearly small and secondary, signals that this creature steals gold. The other pincer remains empty. Slight three-quarter overhead isometric view, facing screen right, ready for a sideways gait later, readable at about 35 pixels high. Keep front claws and all body within a clean transparent cutout. No scorpion tail, no clothing, no weapons, no ground, no shadow or haze, no effects, no text, one full creature centered with clear margin.

La marche est proposée ci-dessous. L’élimination est présentée à la fin de la fiche.

## Marche latérale

Le Crabe se déplace de côté, avec des appuis alternés en deux groupes. La pièce reste tenue dans la pince gauche du Crabe. Quatre dessins distincts assurent les angles du plateau, y compris lorsque la pince passe du premier plan à l’arrière-plan. Le passage d’une vue à l’autre se fait au changement de segment, avec la phase de foulée conservée.

Quatre planches de 60 poses de 102 × 76 px. Ancre (50, 58), hauteur de cadre 64,6 px, foulée 15 px en mode distance. La description indique directions four et réutilise walk_se pour le repli walk. L’entrée walk désigne le même PNG. Pas de retournement pour les quatre diagonales. Au branchement, adapter le contrôle du profil 18 sans planche.

672 captures de combat v0.270, vague 4 des missions 171 et 172, Alliance et Horde. Les quatre vues correspondent aux signes du déplacement mesuré. Aucun fragment isolé de plus d’un pixel dans 2 880 contrôles de contours. Validateur à zéro problème sur 78 dossiers et 2 779 contrôles ciblés réussis dans la copie d’essai.

- [Virages côté Alliance](essais/crabe_marche_v0270/Crabe_marche_alliance.gif)
- [Virages côté Horde](essais/crabe_marche_v0270/Crabe_marche_horde.gif)
- [Comparaison des quatre vues et des appuis](essais/crabe_marche_v0270/poses.png)
- [Face gauche](essais/crabe_marche_v0270/sources/source_face_gauche.png), [dos droit](essais/crabe_marche_v0270/sources/source_dos_droit.png) et [dos gauche](essais/crabe_marche_v0270/sources/source_dos_gauche.png)

Les trois dessins ajoutés ont été produits avec l’outil d’image intégré à partir du Crabe approuvé. La consigne commune demandait un angle précis et rappelait la latéralité de la pièce.

> Create a single turnaround pose of this exact approved game crab. Match broad low coral shell, little greenish barnacle group, clean dark outlines, two pincers, eight slender jointed walking legs (some partially occluded) and original color blocks. Keep the small brass coin gripped inside the same anatomical LEFT claw, exactly one coin and two claws. Pincers and visible toes separated, shallow overhead isometric game camera, full body with transparent margin, genuine transparent alpha with no background or shadows, no typography. The crab's original identity and proportions remain consistent.

Marche validée le 29 novembre 2026 (841874c9). Copier animation.json et les quatre planches walk_ne.png, walk_nw.png, walk_se.png et walk_sw.png du lot dans assets/animations/enemy.neutral.crab/.

## Élimination

Le Crabe passe de trois quarts face au joueur à l’impact visuel, puis s’affaisse sur place en 0,16 s. Une petite projection de sable humide retombe près des pattes et s’efface en 0,29 s. La pièce reste dans la pince jusqu’à la disparition du Crabe. Le signal de vol d’or conserve son déclenchement à l’arrivée à la forteresse.

Proposition de branchement après validation. Jouer effect.crab_elimination/death à l’impact visuel et remplacer les particules génériques du profil 18. La planche comporte 24 poses de 96 × 66 px, ancre (48, 45), hauteur de cadre 41 px et échelle d’effet 0,88. En cas d’arrivée visuelle différée du projectile, garder la dernière pose entière avant l’impact. À l’impact, sélectionner walk_nw si le trajet va vers la gauche de l’écran, walk_ne sinon. Réutiliser la phase de foulée à l’élimination avec le mode quatre vues et son côté anatomique. Le changement de planche se fait au début de l’affaissement et concerne ce rendu uniquement. Le montage d’essai regroupe les signaux à 26 px et 65 ms au plus.

216 nouvelles captures sur v0.270, vague 4 des missions 171 et 174, côtés Alliance et Horde. Les deux essais commencent avec le Crabe de dos. L’affaissement apparaît de face sur les deux côtés de l’écran, hors brume et dans la brume. Les trois suites de cette reprise totalisent 342 contrôles réussis dans la copie d’essai.

- [Élimination côté Alliance](essais/crabe_elimination_face_v0270/Crabe_face_alliance.gif)
- [Élimination côté Horde](essais/crabe_elimination_face_v0270/Crabe_face_horde.gif)

Élimination proposée à la validation du porteur.
