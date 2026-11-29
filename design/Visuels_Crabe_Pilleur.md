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

La démarche latérale a été validée le 29 novembre 2026 (841874c9). Le porteur a ensuite demandé de voir le Crabe de face dès son entrée en marchant. Le lot révisé utilise le trois quarts face gauche en descente à droite (walk_se), puis le trois quarts face droit en montée à droite (walk_ne). Pour les tronçons vers la gauche, il montre le dos gauche en descente (walk_sw) et le dos droit en montée (walk_nw). Ces angles gardent le corps de travers par rapport au déplacement et la pièce dans la pince gauche anatomique. Les appuis des deux vues réaffectées (walk_se et walk_nw) ont été recalculés selon leur nouveau sens de marche. La phase de foulée suit toujours la distance, y compris au virage.

450 captures de la vague 4 sur v0.270, missions 171 et 172, Alliance et Horde. Les essais couvrent l’apparition en mouvement et les quatre directions. Aucun fragment isolé de plus d’un pixel dans les 2 880 contrôles de contours. Validateur à zéro problème sur 79 dossiers et 2 784 contrôles ciblés réussis dans la copie d’essai.

- [Entrée et virages côté Alliance](essais/crabe_entree_v0270/Crabe_entree_alliance.gif)
- [Entrée et virages côté Horde](essais/crabe_entree_v0270/Crabe_entree_horde.gif)

L’orientation de marche révisée est validée par le porteur le 29 novembre 2026 (2fefd428). Au branchement, utiliser animation.json et les quatre planches de crabe_entree_v0270 dans assets/animations/enemy.neutral.crab/. Le choix des planches suit le fonctionnement existant du mode quatre directions.

## Élimination

Le Crabe garde sa dernière orientation et s’affaisse sur place en 0,16 s. Une petite projection de sable humide retombe près des pattes et s’efface en 0,29 s. La pièce reste dans la pince jusqu’à la disparition du Crabe. Le signal de vol d’or conserve son déclenchement à l’arrivée à la forteresse.

Proposition de branchement après validation. Jouer effect.crab_elimination/death à l’impact visuel et remplacer les particules génériques du profil 18. La planche comporte 24 poses de 96 × 66 px, ancre (48, 45), hauteur de cadre 41 px et échelle d’effet 0,88. En cas d’arrivée visuelle différée du projectile, garder la dernière pose entière avant l’impact. Le montage d’essai regroupe les signaux à 26 px et 65 ms au plus.

216 captures sur v0.270, vague 4 des missions 171 et 174, côtés Alliance et Horde. Les séquences montrent une élimination déclenchée à la fois, avant et pendant la brume. Validateur à zéro problème sur 79 dossiers et 1 312 contrôles ciblés réussis dans la copie d’essai.

- [Élimination côté Alliance](essais/crabe_elimination_v0270/Crabe_elimination_alliance.gif)
- [Élimination côté Horde](essais/crabe_elimination_v0270/Crabe_elimination_horde.gif)

Élimination validée pour le prototype le 29 novembre 2026 après le contrôle v0.272 (f8c20aff).

### Contrôle avec la marche intégrée en v0.272

[GIF en combat, à taille native et agrandi ×2](essais/crabe_elimination_v0272/Crabe_elimination_v0272.gif)

La copie v0.272 utilise la planche d’élimination déjà livrée dans crabe_elimination_v0270. L’impact garde la direction de la dernière foulée. Le Crabe s’affaisse jusqu’à 30 % en hauteur en s’effaçant sur 0,16 s. Le signal de sable dure 0,29 s. Deux éliminations proches partagent une projection légèrement agrandie selon la règle des autres effets groupés (+14 % par unité supplémentaire, limité à trois). Aucune pastille de vol d’or ne se déclenche lors de ces éliminations.

148 captures comparées sur les missions 171 (un Crabe, Alliance) et 174 (deux Crabes rapprochés, Horde). Les impacts de contrôle ont été déclenchés dans le moteur, avec 0,12 s de délai de vol visuel. Le validateur signale zéro problème sur 90 dossiers et les trois suites ciblées passent (345 contrôles). Habillage validé pour le prototype, à brancher.


## Vol d’or à la forteresse

Habillage validé pour le prototype par le porteur le 29 novembre 2026 (e51aa9a6). La perte d’or se lit dans une pastille ambre à côté de la forteresse, avec une pièce qui se tourne brièvement. La perte de PV conserve son propre bandeau rouge au-dessus de la forteresse. La pastille utilise le montant réellement retiré du trésor.

[GIF en combat](essais/crabe_vol_v0272/Crabe_vol_or_v0272.gif) · [Comparatif et cas limites](essais/crabe_vol_v0272/Crabe_vol_or_comparaison.png) · [Planche de la pièce](essais/crabe_vol_v0272/piece_vol_12.png)

Utiliser les événements visuels theft avec leur position, leur temps de combat et leur montant. Le repère dure 1,20 s avec effacement de 0,78 à 1,20 s. La planche de 12 images de 16 × 16 px se joue une fois sur les 0,23 premières secondes, puis conserve son image finale. Placer la pastille à droite des limites visuelles de la forteresse avec une marge de 10 px ou à gauche si elle déborde. Sa coordonnée verticale est le haut des limites visuelles +50 px. Hauteur 25 px, largeur du texte +40 px, police de 15 px. L’exemple utilise le fond #291d11 et le bord #e0a64d.

Si plusieurs événements ont lieu en 0,12 s au même bout de route (au plus 48 px projetés), additionner leurs montants et repartir du temps du dernier événement du groupe. Les deux Crabes de l’essai produisent deux événements de 20 or et une seule pastille « −40 or ». L’événement existant couvre aussi un trésor insuffisant. Rien à afficher en l’absence de vol effectif, par exemple quand la Herse arrête le Crabe.

84 captures en copie v0.272 avec des arrivées rapprochées mises en place pour le contrôle. Missions 171 en Alliance et 172 en Horde. Essais avec un seul Crabe, deux Crabes, un trésor limité à 7 or et une Herse. Les suites des attaquants de biome et du chapitre de la Brume marine passent (7 088 contrôles).
