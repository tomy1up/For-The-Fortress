# Scorpion des dunes · Pose fixe

Pose fixe validée par le porteur le 28 novembre 2026 (270afb28) pour le profil 16, `enemy.neutral.scorpion`, qui apparaît à partir de la vague 3 des missions 111 à 120. Carapace basse ocre et ardoise, deux pinces et dard recourbé pour être identifiable sur le sable. Quatre pattes visibles côté caméra, avec les pattes éloignées partiellement masquées par le corps. La course est proposée ci-dessous. L’élimination est proposée dans la dernière section.

[Avant-après sur le plateau](essais/scorpion_v0270/Scorpion_sur_le_plateau.png) · [Dessin source transparent](essais/scorpion_v0270/source_scorpion.png)

Le PNG de plateau `prototype/assets/enemies/rosters/scorpion_des_dunes_v001.png` est préparé à 79 × 59 px pour limiter le crénelage à taille de jeu. Essai avec un cadre (0, 0, 79, 59), une ancre (33, 54), une hauteur de 36 px et l’échelle 1 du profil. La pointe de la pince au premier plan peut dépasser de 3,05 px sous l’ancre. Au branchement, retirer la teinte provisoire du profil 16 et adapter les assertions de teinte et d’ancrage de ce profil.

56 captures avant-après sur la v0.270, missions 111 et 114, vague 4, Alliance et Horde. Les prises couvrent l’approche et la rafale. Les instants de rafale, positions, orientations et états d’accélération relevés sont identiques avant et après. La planche compare le résultat en taille réelle et en grossissement ×2. Les trois suites ciblées totalisent 6 017 contrôles réussis dans la copie d’essai, dont les dix missions du chapitre Tempête de sable pour les deux factions.

La Tortue gardienne a servi de référence de style pour l’outil d’image intégré. Dessin et retouche du Scorpion ont ensuite servi à préparer le PNG de plateau. Consignes utilisées

> Create an ORIGINAL Scorpion des dunes enemy sprite for the same indie 2D isometric fantasy tower defense game as the reference turtle, which is a style reference only. Full creature facing right at a three-quarter front/right angle, slight overhead game camera, compressed low athletic desert runner. Real recognizable scorpion anatomy: TWO hinged front pincers (one behind the other), FOUR pairs of jointed walking legs rooted along either side of the low body (near legs clearly physically attached, far legs partly occluded, eight total), and ONE thick segmented curved tail above the rear ending in a distinct hook curled toward the front. Keep both pincers and entire tail in frame and avoid limbs overlapping until they become a blob. Clear shape at a display of just 34–36 pixels high. Strong charcoal-brown underside and ink outlines, ochre/copper carapace with a few matte deep slate accent plates; use restrained ochre so the dark silhouette holds against pale sandy paths. Angular clean cel-shading and black-brown outlines with broad readable color areas, no airbrush, no dense tiny texture. No turtle features, no equipment, no sandstorm, no particle effects, no typography, no ground plane or shadow, genuine transparent background, generous margins. One character in grounded ready-to-run stance, two pincers recognizable as pincers rather than frontal legs, tail a clean characteristic arc.

> Refine the attached scorpion game sprite preserving its excellent amber and charcoal flat cel-shaded style, right-facing orientation, thick curved segmented tail, and pair of pincers. Fix two issues before it can be used in the game. First, make a clean hard sticker-like transparent cutout: remove ENTIRE brown cast glow and translucent brown haze around the sprite. All space outside scorpion proper must be fully transparent, zero alpha including under it and in the space inside the tail arc (no glow, no shadow, no vignette). Second, add a clear fourth jointed walking leg on the near side, attached at the front of the body under its cheek, with a distinct knee and small pointed ground contact visible in the gap between the existing nearest legs and large near pincer. The leg must be distinguishable from the pincer arm. Four near-side legs (all visible feet, scorpion anatomy); far-side legs can be naturally occluded. Increase the negative space slightly below jaw to reveal lower legs. Keep a very clear silhouette in stylized clean outlined isometric game art, broad matte amber and dark slate shapes, one scorpion only.

## Course

Deux planches de 60 poses, `walk` et `walk_up`. Les pattes visibles alternent en deux groupes. Le dard suit le mouvement du corps avec une faible amplitude. En montée, une vue de trois quarts dos conserve la phase de la foulée au changement de segment. Les plaques suivent la forme du corps. Inclinaison supplémentaire du moteur omise, la perspective étant dessinée dans les planches.

Cadre 84 × 58 px, ancre (37, 46), hauteur du cadre 46 px, foulée 16 px en mode distance. Les planches ont été réduites avant import pour conserver des contours lisibles au filtrage du jeu. Au branchement, adapter l’assertion qui classe le profil 16 comme dépourvu de planche. Les paramètres de combat suivent la v0.270.

384 captures de combat sur les missions 111 et 114 avec les deux factions. Sur deux portions rectilignes de la mission 111, l’écart parcouru sur le même intervalle passe bien du simple au double pendant la rafale. La montée et le virage ont été contrôlés sur la mission 114. Aucun fragment isolé de plus d’un pixel dans 2 880 contrôles de contour à taille native. Validateur à zéro problème sur 78 dossiers et 2 775 contrôles ciblés réussis dans la copie d’essai avec les assertions artistiques adaptées.

- [Accélération et virage côté Alliance](essais/scorpion_course_v0270/Scorpion_course_alliance.gif)
- [Accélération et virage côté Horde](essais/scorpion_course_v0270/Scorpion_course_horde.gif)
- [Dessin source de la vue de dos](essais/scorpion_course_v0270/source_dos.png)

Le dessin de dos a été produit avec l’outil d’image intégré à partir du sprite approuvé. Consigne utilisée

> Create the matching REAR THREE QUARTER game sprite for this exact approved desert scorpion. The scorpion faces toward the UPPER RIGHT corner away from the viewer. We see the back plates and rear tail base closest to us at lower left, and the pincers are forward on the far upper-right side; no face or eyes visible from the rear. Same broad ochre and charcoal segmented armor, thick angular black-brown outlines, exact same tapering low silhouette, one hooked tail arch with amber plates and dark stinger, two clearly readable pincers separated from legs. Four near-side walking legs, each with a readable attachment under the same side of the abdomen and its own point of contact; far legs naturally partially occluded behind the scorpion. The four near legs fan from the lower-right edge of the body with no overlap. Slight top-down isometric view. Entire sprite centered with margins on all sides and a true transparent background including the hole inside the tail arch. No shadow, haze, text, sand, glow or detached pieces. The result must be recognizably the same creature genuinely turned away, with consistent proportions and coloring.

Course validée par le porteur le 28 novembre 2026 (5c40a3ae). Copier animation.json, walk.png et walk_up.png dans assets/animations/enemy.neutral.scorpion/.

## Élimination

Le Scorpion s’affaisse depuis la dernière pose de course et s’efface en 0,13 s au point d’appui. Un nuage bas laisse voir quelques grains projetés, puis se dissipe en 0,28 s. Jouer la planche au moment de l’impact visuel. Les prises de la mission 114 placent l’élimination pendant la rafale.

Proposition de branchement après validation. Charger effect.scorpion_elimination/death, 20 poses de 108 × 70 px, ancre (49, 47), hauteur du cadre de 54 px. Appliquer une échelle de 0,78 et retourner la poussière selon le sens de la dernière foulée. Le montage d’essai remplace les particules génériques pour ce profil et regroupe les événements à 24 px et 65 ms au plus. Les séquences capturées montrent une élimination à la fois.

192 captures dans la copie de combat v0.270 sur les missions 111 et 114, vague 4, Alliance et Horde. Une élimination déclenchée par capture, avec et sans l’accélération de la rafale. Validateur à zéro problème sur 79 dossiers et 1 308 contrôles ciblés réussis dans la copie d’essai.

- [Élimination côté Alliance](essais/scorpion_elimination_v0270/Scorpion_elimination_alliance.gif)
- [Élimination côté Horde](essais/scorpion_elimination_v0270/Scorpion_elimination_horde.gif)

Élimination validée par le porteur le 28 novembre 2026 (acac6997), à brancher.
