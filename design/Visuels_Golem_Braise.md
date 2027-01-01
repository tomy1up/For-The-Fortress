# Golem de magma et Braise · Silhouettes

Silhouettes des Terres volcaniques validées par le porteur le 28 novembre 2026 (419f6446). Le Golem a des avant-bras massifs et un torse de basalte parcouru de fissures orange. Deux noyaux visibles annoncent les créatures libérées à sa mort. La Braise a une crête de flamme couchée et deux petits pieds de pierre. Sa forme plus vive et compacte se distingue du Golem sur le plateau.

[Captures en combat à taille de jeu](essais/magma_v0264/Golem_Braises_sur_le_plateau.jpg)

## Réglages essayés

| Attaquant | Ressource | Cadre | Ancre | Hauteur avant échelle |
| --- | --- | --- | --- | ---: |
| `enemy.neutral.magma_golem` | `golem_de_magma_v001.png` | 680 × 466 | (344 ; 466) | 38 px |
| `enemy.neutral.ember` | `braise_v001.png` | 585 × 580 | (323 ; 580) | 40 px |

Les deux PNG transparents sont dans `prototype/assets/enemies/rosters/`. Les échelles de combat donnent environ 55 px pour le Golem et 22 px pour la Braise. La copie d’essai retire les teintes provisoires des profils 14 et 15. Les silhouettes se retournent selon la direction de la route dans cette première mise en place statique. Adapter les assertions de teinte de ces deux profils au branchement.

56 captures sur la v0.264, missions 71 et 74, vague 4 Alliance et Horde. Une élimination déclenchée à 17,4 s produit deux Braises dans chaque essai. Leurs appuis sont espacés de 9,06 px à la capture suivante sur les portions rectilignes. Leurs silhouettes et leurs jauges se recouvrent. L’éclatement et la mise en mouvement restent à animer et devront rendre les deux naissances visibles. Les suites de rendu, d’attaquants de biome et d’élimination passent, avec l’assertion de teinte adaptée dans la copie.

## Consignes d’illustration

Les poses ont été générées avec l’outil intégré. L’Ours sert de référence de style pour le Golem, puis le Golem sert de référence de matière pour la Braise.

> Create one original game sprite, the Magma Golem, for this same indie isometric tower defense game. The bear is a style reference only: tightly controlled dark outlines and angular clean cel-shaded facets, clear distinct shapes at game scale, strong readable silhouette. A hulking deliberately asymmetry-free basalt golem, huge low shoulders and massive separate heavy forearms, two stout slab feet planted. Small low-set stone head built into shoulders, two bright amber eyes. Dark slate charcoal basalt with large cooled crust faces and only a few broad hot orange glowing seams; TWO small distinct orange cores in the chest express that two little embers emerge when it breaks, but do not show any separate creatures. Natural rough stone shapes with some slate-blue lit planes to be legible against a dark slate board. Three-quarters near-side / mild top-down game view facing right, full-body and entire limbs visible, compact and formidable, grounded. Simple matte graphic surfaces, no gritty microdetail, no armor, no weapon, no clothing, no environment, no ground, no cast shadow, no text. Isolated with real transparent background and clear generous margin. One character only, at stand-ready neutral pose, animated game art reference.

> Create a single original tiny lava creature game sprite 'Braise' for the same indie isometric tower defense game as the Magma Golem in the reference. It emerges from one of the two little glowing cores when the golem breaks. Make the two designs look related by material yet instantly distinguishable by silhouette at a native display of just 20 pixels high. The new creature consists of one rounded angular ember seed in bright burnt orange and golden center, wrapped by two small charcoal basalt shell fragments, two visibly separated short backward-swept dark pebble feet, tiny warm eyes, and one unmistakable swept-back flame crest shaped like a single three-tipped flick. Its posture leans forward, nimble and low. Render bold inked dark outlines and flat graphic cel-shaded facets, 3/4 side view facing to the right, very slight top-down pitch like an isometric game sprite. Strong orange silhouette dominates, small visible dark feet are crucial for animating running later. One creature, full body visible, no separate floating particles, no cast shadow, no ground, no text, no diffuse aura, genuine transparent background, generous clear margins.

> **Marche remplacée en v0.355** (1er janvier 2027, « Oui, l'adopter ») : quatre vues, une peinture de Codex par direction, animées par `blocs.py`. La démarche ci-dessous, approuvée le 28 novembre 2026, sert toujours de référence pour le pas et le balancement des poings. Voir `Guide_animation_unites.md`, étape 0 ter. Éclatement, Braise et silhouettes ne changent pas.

## Marche du Golem · Premier essai

Les deux planches comptent chacune 60 poses de 136 × 111 px. L’ancre commune est (72, 99), la hauteur de référence est de 60,3 px et la foulée est réglée sur 20 px en mode distance. Le plateau utilise la variante de montée selon la pente projetée, et peut retourner la silhouette symétrique sur les trajets vers la gauche. Les pieds suivent le plan de la route tandis que les blocs du torse, des épaules et des poings conservent leur volume. Les virages utilisent la bascule d’orientation du jeu.

576 captures de la vague 4 des missions 71 et 74 sur la v0.264, pour les deux factions. Le contrôle de contour à taille native a couvert 2 880 cas, avec un plus grand fragment isolé de 1 px. Le validateur signale zéro problème sur 78 dossiers. Les tests ciblés de bibliothèque, de marche et de visuels ennemis totalisent 1 787 contrôles réussis. La version GIF ×2 accélère les captures ×1.

- [Alliance ×1](essais/golem_marche_v0264/Golem_marche_alliance_x1.gif)
- [Horde ×1](essais/golem_marche_v0264/Golem_marche_horde_x1.gif)
- [Alliance ×2](essais/golem_marche_v0264/Golem_marche_alliance_x2.gif)

L’orientation de cet essai est remplacée par la correction ci-dessous.

## Marche du Golem · Orientation et profondeur des jambes

La montée utilise désormais un dessin de trois quarts dos. Dans chaque vue, la jambe éloignée est dessinée avant la jambe proche et ses appuis suivent une ligne décalée sur la chaussée. Le changement de vue conserve la phase de la foulée. Le virage reste une bascule au changement de segment. Les deux vues, de 60 poses chacune, reprennent les dimensions, l’ancre et le réglage de distance du premier essai.

Contrôle sur 448 captures de la vague 4 de la mission 71 dans la copie v0.264, Alliance et Horde. Les deux changements de pente déclenchent chacun la vue attendue. Le contrôle des contours couvre 2 880 cas à taille native. Les plus petits résidus de contour sont au maximum de 3 px. Le validateur signale zéro problème sur 78 dossiers. Les trois suites ciblées totalisent 1 787 contrôles réussis.

- [Deux virages côté Alliance](essais/golem_virages_v0264/Golem_virages_alliance.gif)
- [Deux virages côté Horde](essais/golem_virages_v0264/Golem_virages_horde.gif)
- [Dessin source de la vue de dos](essais/golem_virages_v0264/source_dos.png)

Le dessin de dos a été produit avec l’outil d’image intégré à partir du sprite existant, puis préparé en planche. Consigne utilisée pour le dessin

> Edit this exact game character into a REAR THREE QUARTER view oriented toward upper right (NE, receding away from camera along an isometric road). Match original squat massive shape, same big low fists and very stout legs, blue charcoal basalt and a few saturated thin orange fissures, heavy dark ink contours and angular simple cel shading. This must be the REAR, so no face, eyes, nor two glowing front chest cores are visible: show shield-like interlocking back slabs, back of head offset slightly to the upper right. Camera slightly elevated like a 2D isometric game. Exactly two legs and two arms, both feet separated and visible with slightly staggered stance: nearest foot on screen lower-right, farther foot upper-left, clear dark line for ankle and hips so it can be animated. Fists close to same size as original proportions. Full isolated sprite only, centered with margin, no ground, no drop shadow, no lettering, real transparent alpha. Solid connected stone anatomy, no detached bits. Use the image only as character identity and exact visual style.

## Marche du Golem · Poses de jambes révisées

La planche de descente reprend les 60 poses à l’identique du premier essai. En montée, la vue de dos reprend l’alternance et la hauteur de levée des pieds du cycle initial. Les genoux se plient pendant le retour du pied et les appuis sont rapprochés pour garder des jambes courtes. La bascule d’orientation se fait au changement de segment, à la phase de foulée courante.

448 nouvelles captures en combat dans la mission 71, avec les deux factions sur la v0.264. Les deux clips montrent une bascule dans chaque sens. Le contrôle de contour couvre 2 880 cas à taille native et ne relève aucun fragment isolé de plus d’un pixel. Le validateur signale zéro problème sur 78 dossiers et les trois suites ciblées totalisent 1 787 contrôles réussis.

- [Six poses comparées](essais/golem_appuis_v0264/Golem_poses.png)
- [Virages côté Alliance](essais/golem_appuis_v0264/Golem_virages_alliance.gif)
- [Virages côté Horde](essais/golem_appuis_v0264/Golem_virages_horde.gif)

Le porteur valide cette version le 28 novembre 2026 (9c4ae96e). Copier animation.json, walk.png et walk_up.png de ce lot dans assets/animations/enemy.neutral.magma_golem/. L’éclatement du Golem et l’élimination de la Braise restent à produire.

## Course de la Braise

Deux cycles de 64 poses en trois quarts face et dos, synchronisés sur la distance parcourue. La coque accompagne les deux appuis et la crête de feu fléchit avec un léger retard. Le changement de vue reprend la phase de foulée au virage. Réglages de la proposition pour enemy.neutral.ember. Cellule de 112 × 102 px, ancre (55, 88), hauteur de cadre 56,5 px (silhouette d’environ 22 px sur le plateau), foulée de 16 px.

512 captures de la vague 4 des missions 71 et 74, Alliance et Horde sur v0.264. Éclatement déclenché pour les essais sur le moteur du jeu, deux Braises apparues dans chacune des quatre séquences. Les jauges se chevauchent lorsque les deux Braises courent groupées. Une séquence de la mission 74 montre la course après la disparition de l’une des deux. Le contrôle à taille native couvre 3 072 cas, sans fragment isolé de plus d’un pixel. Le validateur signale zéro problème sur 79 dossiers. Les quatre suites ciblées totalisent 2 762 contrôles réussis.

- [Virage côté Alliance](essais/braise_course_v0264/Braise_course_alliance.gif)
- [Virage côté Horde](essais/braise_course_v0264/Braise_course_horde.gif)
- [Une seule Braise dans la mission 74](essais/braise_course_v0264/Braise_course_seule.gif)
- [Dessin source de la vue de dos](essais/braise_course_v0264/source_dos.png)

Le dessin de dos a été produit avec l’outil d’image intégré à partir du sprite de face. Consigne utilisée pour le dessin

> Asset variant for the same original isometric 2D tower-defense game. Draw the exact tiny ember creature in the reference now in three-quarter REAR view facing screen upper-right, walking away from camera. Keep the same compact rounded shape, short rock feet, blazing swept back crest with three flame tips, golden core and chunky blue charcoal basalt facets, with bold near-black clean outlines and flat cel shading. From behind we see the side and back of the shell and orange inner fire, with NO facial features or eyes visible. Tail of flame clearly streams down-left behind an upper-right facing front; use the existing flame silhouette as inspiration, clear outside contour. Two squat stony feet discernible beneath the main shell separated by visible dark hip seams, the closer foot screen lower-right. Preserve the squat size relation of feet to body, shown entirely in frame. Isolated single sprite, fully transparent true alpha, no shadows or ground, no particles no text. Very legible at only 22 pixels high.

Course validée par le porteur le 28 novembre 2026 (78fb84a8). Copier animation.json, walk.png et walk_up.png de ce lot dans assets/animations/enemy.neutral.ember/.

## Éclatement du Golem

La planche de 32 poses montre un jaillissement orange, quelques fragments de basalte et une poussière basse. Elle joue en 0,42 s au point d’appui du Golem, sous les acteurs. Dans la copie d’essai, le Golem s’efface en 0,10 s. Les deux Braises sont visibles dès leur naissance. Leur écart temporaire est un décalage d’affichage horizontal de 7 à 13 px par Braise, avec une levée de 5 px, puis un retour continu à la position de combat avant 0,38 s. Les jauges des deux nouvelles Braises reparaissent à 0,25 s. Les positions et instants de combat des deux Braises suivent l’implémentation d’origine.

Pour le branchement après validation, charger effect.magma_golem_burst/death à 0,92 fois sa taille de fichier au sol, en remplacement du disque et de l’anneau génériques de l’événement burst. Réserver l’écart et la temporisation de jauge aux deux Braises produites par le Golem. Leur ordre d’ouverture dépend de l’orientation au moment de la naissance et reste stable pendant l’effet.

208 captures de la vague 4 sur la v0.270, missions 71 et 74, Alliance et Horde. L’éclatement a été déclenché dans le moteur pour chaque prise. Deux enfants apparaissent dans les quatre séquences, leur écart atteint 34,34 px à l’écran et le décalage revient à zéro. Il subsiste un chevauchement quand les deux reprennent leur course côte à côte. Validateur à zéro problème sur 80 dossiers. Les quatre suites ciblées totalisent 1 309 contrôles réussis.

- [Éclatement et naissance côté Alliance](essais/golem_eclatement_v0270/Golem_eclatement_alliance.gif)
- [Éclatement et naissance côté Horde](essais/golem_eclatement_v0270/Golem_eclatement_horde.gif)

Éclatement validé dans sa version actuelle par le porteur le 28 novembre 2026 (f70b7100).

## Extinction de la Braise

La dernière posture s’efface en 0,07 s. La flamme se replie au point d’appui, puis les fragments de basalte se posent et se dissipent avec la poussière. Le signal dure 0,30 s. La planche effect.ember_extinction/death compte 24 poses de 96 × 76 px, avec une ancre (48, 52) et une hauteur d’affichage de 38 px. Au branchement, jouer l’effet à l’impact visuel et remplacer les particules génériques pour la Braise.

Dans la copie d’essai, les éliminations à 16 px et 65 ms au plus partagent un effet centré sur leurs appuis, agrandi de 14 % par Braise supplémentaire jusqu’à trois. Un survivant poursuit sa course. Le chevauchement des deux sprites avant l’impact reste visible lorsqu’ils sont groupés.

192 captures de la vague 4 sur la v0.270. Une Braise éliminée à la fois dans la mission 74, les deux ensemble dans la mission 71, Alliance et Horde. Éliminations déclenchées dans le moteur pour les prises. L’essai vérifie le nombre de survivants et un seul effet par séquence. Validateur à zéro problème sur 81 dossiers et 1 310 contrôles ciblés réussis.

- [Extinction côté Alliance](essais/braise_extinction_v0270/Braise_extinction_alliance.gif)
- [Extinction côté Horde](essais/braise_extinction_v0270/Braise_extinction_horde.gif)

Extinction validée par le porteur le 28 novembre 2026 (67de7243), à brancher.

## Séparation des Braises au virage

Réglage validé par le porteur pour le prototype le 29 novembre 2026 (lot aeb387ff, v0.272). Garder l’éclatement et l’apparition à l’impact visuel du projectile. Dans le virage de la mission 74, les distances de départ des deux Braises se trouvent de part et d’autre du changement de tronçon. Leurs directions calculées séparément peuvent alors les décaler du même côté. L’essai prend une seule direction, celle du Golem à son point d’éclatement, pour décaler les deux silhouettes en sens opposés.

[Avant-après en Horde, mission 74](essais/golem_braises_raccord_v0272/Braises_virage_horde.gif) · [Avant-après en Alliance, mission 71](essais/golem_braises_raccord_v0272/Braises_virage_alliance.gif)

Pour le branchement, conserver la distance de chaque Braise pour la marche et le rattrapage. Calculer le signe d’ouverture des deux Braises sur la route du Golem, à la distance de son événement d’élimination. Utiliser un écart horizontal d’affichage par Braise de 11 à 14 px sur 0,12 s, plateau jusqu’à 0,24 s et retour à zéro avec smoothstep de 0,24 à 0,38 s. La levée et le retour des jauges conservent leurs réglages. L’effet ne touche ni aux positions du modèle ni au ciblage.

Comparaison sur 192 captures en copie v0.272. Un impact de contrôle a été déclenché sur deux virages et une ligne droite des missions 71 et 74, dans les deux factions. Les Braises restent cachées pendant les 0,12 s de vol visuel des tirs d’essai. Sur la mission 74, l’écart entre appuis à 0,06 s après l’impact passe de 4,1 à 25,6 px, puis atteint 36,3 px. À partir de 0,38 s, le réglage rend la main aux positions habituelles. Quand les deux Braises poursuivent leur course très groupées, leurs silhouettes peuvent se recouvrir à nouveau. Les trois suites ciblées des attaquants de biome et des éliminations passent (1 051 contrôles).

## Alerte d’éruption et naissance des Braises en v0.284

Le contour au sol peut se confondre avec l’éclatement du Golem quand il survient à proximité du défenseur ciblé. Dans la maquette, deux chevrons orange soulignent les côtés du socle pendant la dernière seconde de l’avertissement. Ils s’effacent au passage aux cendres. Sur la mission 80, la première maquette dessinait le chevron par-dessus une Braise de premier plan. Le tri par profondeur corrige ce recouvrement. [Avant-après en mission 80](design/essais/braises_eruptions_v0284/Alerte_profondeur_avant_apres.png).

![Avant-après à taille de jeu sur les missions 77 et 80](essais/braises_eruptions_v0284/Alerte_chevrons_avant_apres.png)

[Les quatre étapes de la scène témoin à taille de jeu](essais/braises_eruptions_v0284/Braises_et_eruptions.png) · [Capture complète de la mission 77](essais/braises_eruptions_v0284/Mission_77_taille_native.png).

Réglage essayé en copie locale. Insérer les chevrons dans le tri par profondeur au centre projeté du socle pendant l’état `warning` si le temps restant est inférieur ou égal à 1 s. À profondeur égale, dessiner le chevron avant le défenseur. Relativement au centre projeté de l’emplacement, le chevron droit relie les points (29, −4), (37, 0), (29, 4). Miroir horizontal pour le gauche. Tracer un fond brun `#3c2219` de 5 px puis un trait `#ffa658` de 2 px. La planche d’avertissement et les cendres gardent leur fonctionnement actuel.

Vague 4 des missions 71, 77 et 80, les deux factions. Dans une scène contrôlée, le Golem est placé sur la route près du défenseur annoncé. Le moteur déclenche son éclatement à 11,85 s, puis l’éruption à 12 s. Les 360 captures appariées couvrent l’avertissement, la naissance de deux Braises, les cendres et le retour à l’état normal. Les états des deux Braises et de l’éruption concordent entre les prises. Quelques poses d’attaque du défenseur varient entre captures, donc le contrôle visuel se concentre sur le socle. Quatre suites ciblées totalisent 10 256 contrôles réussis sur la copie d’essai. Proposition en attente d’avis. L’export Windows reste à vérifier.
