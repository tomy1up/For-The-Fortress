# Paladin du Rempart · Pose fixe

Proposition du 29 novembre 2026 pour la récompense héroïque de l’Alliance, type 48. Le porteur demande un homme imposant et charismatique. Le dessin montre un vétéran au visage découvert, avec une armure dorée et un bouclier bleu frappé d’une porte de forteresse. Il tient un marteau court dans la main droite et garde le bouclier au bras gauche.

Le marteau est tenu près du corps. Le bouclier reste près du buste et suit son mouvement. Le porteur valide la pose fixe le 29 novembre 2026 (8930b81a). Identifiant des futures planches `defender.alliance.paladin`.

[Dessin source transparent](essais/paladin_v0270/paladin_du_rempart_v001.png) · [Comparaison agrandie et à taille de jeu](essais/paladin_v0270/Paladin_sur_le_plateau.png)

Source RGBA de 1 022 × 1 538 px. Cadre (10, 8, 1 005, 1 521), ancre (512, 1 529), hauteur 64 px. Générer les mipmaps pour retrouver le filtrage de l’essai à taille native. Dans la copie d’essai, seul le type 48 affiche cette pose fixe, via le futur identifiant de planche.

Quatre captures de combat, mission 171 en Héroïque, comparaison du même emplacement en début de vague et après 8 s sur v0.270. Les données relevées du combat coïncident entre les captures. Les suites unités héroïques (46), illustrations de boutique (201) et bibliothèque d’animations (265) passent dans la copie d’essai.

Dessin produit avec l’outil d’image intégré, à partir du Prêtre guerrier comme référence de style. Consigne utilisée

> Create a new original full-body game sprite on genuinely transparent alpha, Paladin du Rempart, an imposing, charismatic HUMAN MAN, the heroic melee reward for the Alliance in the 2D isometric tower-defense For the Fortress. Use the attached drawing of the War Priest strictly for the game's graphic style: strong near-black outlines, chunky clean cel-shaded metal facets, clearly organized big saturated shapes and readable three-quarter gameplay angle. The character is a different man, around 40–50, strong weathered face, distinct swept-back dark charcoal hair with silver temples, neatly squared short dark beard, strong brow and a confident focused expression, open face visible. Heroic broad-chested physique, solid neck, very broad shoulders, thick plated legs and heavy boots planted apart, compact mature proportions around five and a half heads high. His rich gold plate cuirass and pauldrons with a few pale steel accents form the dominant silhouette, with deep royal blue cape falling only to just above his knees and blue waistcloth, carefully restricted decoration. Single large, tall, flat blue shield with a bright simplified ivory fortress gate emblem on his anatomical left forearm, kept close to his body; and one ONE-HANDED square-headed steel-and-gold warhammer on a short straight leather-bound handle in his anatomical right fist. The hammer is at hip height held slightly out from the body, ready for a close swing, with a clear contiguous handle entering the fist and exiting behind the hand, no bend or floating pieces. The shield is upright, arm and upper edge are naturally related, shield and hammer silhouettes stay apart. Feet fully visible with solid support. Compose in three-quarter view toward screen-right with slightly raised game camera. He looks like a sturdy veteran guarding a fortress, command presence through pose and face. Clean silhouette readable at 64px tall. Exactly two arms and two hands, only one shield and one hammer. One centered character, ample clear margin on all sides, no background, no floor, no shadow, no aura, no text, no frame.


## Garde au repos

Proposition animée du 29 novembre 2026. Le Paladin respire sous sa cuirasse et déplace légèrement le haut du corps. Le bouclier et le marteau suivent le mouvement des bras. Les bottes restent ancrées à l’emplacement, et le cycle rejoint la posture de départ pour préparer le raccord avec l’attaque.

Planche idle de 64 poses à 30 IPS, boucle d’environ 2,13 s. Images de 176 × 238 px, appui (88, 221), hauteur de cadre 72,046505 px pour une silhouette de 64 px environ. Format version 1, mode time. Activer les mipmaps comme pour l’illustration fixe.

[Capture animée sur la mission héroïque 171](essais/paladin_repos_v0270/Paladin_repos_en_jeu.gif)

Contrôle du cycle complet sur 64 captures rendues par Godot dans la copie v0.270, avec une horloge de capture contrôlée. La partie basse est identique dans les 64 poses source. Au niveau des bottes sur le plateau, l’écart maximal relevé est d’un niveau de couleur sur 255. Validateur à zéro problème sur 80 dossiers. Bibliothèque d’animations (266) et unités héroïques (46) au vert. La garde est validée par le porteur le 29 novembre 2026 (74f5a44e).


## Éclat de lumière

Le porteur a demandé de remplacer le coup de contact du lot 53895ed9 par une projection de lumière. La première version paraissait trop courte par rapport à la distance de la cible. Le Paladin lève le marteau devant lui, le charge d’une lueur chaude, l’oriente vers l’ennemi et projette un éclat blanc et or. Le bouclier suit le buste et les bottes gardent leur appui durant le retour en garde.

Le lot defender.alliance.paladin contient la garde validée et trois planches de projection de 64 poses sur 1,08 s (attack, attack_up et attack_down). Elles partagent le cadrage et l’appui de la garde. Activer les mipmaps. La charge sur le métal est dessinée dans les planches. [Voir le GIF sur le plateau](essais/paladin_lumiere_v0270/Paladin_eclat_en_jeu.gif).

Branchement proposé après validation. Utiliser attack_up quand la cible est au-dessus de max(5 px, 0,33 × écart horizontal), attack_down à l’inverse, et attack dans l’intervalle. L’éclat est dessiné en ligne droite, avec un cœur blanc, des bords dorés et une courte traînée, à partir du centre lumineux du marteau. Lâcher à 0,46 s, vol de 0,17 s, arrivée à 0,63 s. Les trois ancrages écran mesurés dans les planches sont dans [lacher.json](essais/paladin_lumiere_v0270/lacher.json). Inverser la coordonnée x quand le défenseur est tourné à gauche. Dans l’essai, la cible vivante est projetée à sa position prévue à l’instant de l’arrivée. L’éclat marque brièvement l’arrivée et le rendu des PV, de l’élimination et du début du ralentissement suit cet instant. Le combat conserve sa portée actuelle de 2,5 cases et son calcul de dégâts.

146 captures en v0.270, vague 1 de la mission 171 en Héroïque, vers le haut à gauche depuis E6 et vers le bas à droite depuis E4. Les 192 poses gardent les bottes et le raccord de départ et retour à l’identique. Les 768 contrôles de contours ne détectent aucun fragment isolé. Validateur à zéro problème sur 80 dossiers et 334 contrôles ciblés réussis dans la copie d’essai. Projection de lumière validée par le porteur le 29 novembre 2026 (97edcd02), prête à intégrer.

## Aura de soutien sur le plateau

Habillage validé pour le prototype par le porteur le 29 novembre 2026 (7e9cd365). Un repère doré au pied du Paladin identifie la source de l’aura. Les seuls alliés renforcés reçoivent un petit repère bleu de même forme. Quand le Paladin est sélectionné, un contour extérieur bleu en pointillés indique le rayon de soutien. Le cercle plein plus petit conserve son rôle de portée d’attaque.

[Comparaison en jeu à taille native et agrandie](essais/paladin_aura_v0272/Aura_Paladin_en_jeu.png) · [Repère du Paladin](essais/paladin_aura_v0272/aura_paladin_source.png) · [Repère des alliés](essais/paladin_aura_v0272/aura_paladin_allie.png)

Les repères sont des PNG transparents à afficher à leur taille native, avant la silhouette et avec le filtrage du plateau. Source 42 × 24 px, décalage à partir de l’appui (−21, −10). Allié 32 × 18 px, décalage (−16, −8). Le cercle de soutien part de la même position, utilise le rayon du modèle et paraît uniquement en sélection. Dans l’essai, le tracé relie un segment projeté sur deux, d’épaisseur 1,5 px, coloré en bleu pâle à 72 % d’opacité. Les repères restent discrets durant les vagues.

Six captures en v0.272 lors de la préparation, de la sélection du Paladin et du combat. En mission 171 Héroïque, E3 donne bien +20 % de dégâts à E5 (2 cases), et aucun bonus à E6 (4,47 cases) ni à lui-même. Les suites des unités héroïques et des effets de bonus passent (425 contrôles). La suite des visuels v0.272 présente le même échec sur la référence du dépôt et avec l’aura seule (1 sur 134). Elle attend l’absence de l’animation d’annonce de Courants ascendants, alors que cette ressource est présente sur la branche.
