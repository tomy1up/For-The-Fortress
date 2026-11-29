# Paladin du Rempart · Pose fixe

Proposition du 29 novembre 2026 pour la récompense héroïque de l’Alliance, type 48. Le porteur demande un homme imposant et charismatique. Le dessin montre un vétéran au visage découvert, avec une armure dorée et un bouclier bleu frappé d’une porte de forteresse. Il tient un marteau court dans la main droite et garde le bouclier au bras gauche.

Le marteau est tenu près du corps pour préparer une frappe courte, avec transfert du poids vers la cible. Le bouclier reste près du buste et suit son mouvement. Le porteur valide la pose fixe le 29 novembre 2026 (8930b81a). Identifiant des futures planches `defender.alliance.paladin`.

[Dessin source transparent](essais/paladin_v0270/paladin_du_rempart_v001.png) · [Comparaison agrandie et à taille de jeu](essais/paladin_v0270/Paladin_sur_le_plateau.png)

Source RGBA de 1 022 × 1 538 px. Cadre (10, 8, 1 005, 1 521), ancre (512, 1 529), hauteur 64 px. Générer les mipmaps pour retrouver le filtrage de l’essai à taille native. Dans la copie d’essai, seul le type 48 affiche cette pose fixe, via le futur identifiant de planche.

Quatre captures de combat, mission 171 en Héroïque, comparaison du même emplacement en début de vague et après 8 s sur v0.270. Les données relevées du combat coïncident entre les captures. Les suites unités héroïques (46), illustrations de boutique (201) et bibliothèque d’animations (265) passent dans la copie d’essai.

Dessin produit avec l’outil d’image intégré, à partir du Prêtre guerrier comme référence de style. Consigne utilisée

> Create a new original full-body game sprite on genuinely transparent alpha, Paladin du Rempart, an imposing, charismatic HUMAN MAN, the heroic melee reward for the Alliance in the 2D isometric tower-defense For the Fortress. Use the attached drawing of the War Priest strictly for the game's graphic style: strong near-black outlines, chunky clean cel-shaded metal facets, clearly organized big saturated shapes and readable three-quarter gameplay angle. The character is a different man, around 40–50, strong weathered face, distinct swept-back dark charcoal hair with silver temples, neatly squared short dark beard, strong brow and a confident focused expression, open face visible. Heroic broad-chested physique, solid neck, very broad shoulders, thick plated legs and heavy boots planted apart, compact mature proportions around five and a half heads high. His rich gold plate cuirass and pauldrons with a few pale steel accents form the dominant silhouette, with deep royal blue cape falling only to just above his knees and blue waistcloth, carefully restricted decoration. Single large, tall, flat blue shield with a bright simplified ivory fortress gate emblem on his anatomical left forearm, kept close to his body; and one ONE-HANDED square-headed steel-and-gold warhammer on a short straight leather-bound handle in his anatomical right fist. The hammer is at hip height held slightly out from the body, ready for a close swing, with a clear contiguous handle entering the fist and exiting behind the hand, no bend or floating pieces. The shield is upright, arm and upper edge are naturally related, shield and hammer silhouettes stay apart. Feet fully visible with solid support. Compose in three-quarter view toward screen-right with slightly raised game camera. He looks like a sturdy veteran guarding a fortress, command presence through pose and face. Clean silhouette readable at 64px tall. Exactly two arms and two hands, only one shield and one hammer. One centered character, ample clear margin on all sides, no background, no floor, no shadow, no aura, no text, no frame.


## Garde au repos

Proposition animée du 29 novembre 2026. Le Paladin respire sous sa cuirasse et déplace légèrement le haut du corps. Le bouclier et le marteau suivent le mouvement des bras. Les bottes restent ancrées à l’emplacement, et le cycle rejoint la posture de départ pour préparer le raccord avec la future frappe.

Planche idle de 64 poses à 30 IPS, boucle d’environ 2,13 s. Images de 176 × 238 px, appui (88, 221), hauteur de cadre 72,046505 px pour une silhouette de 64 px environ. Format version 1, mode time. Activer les mipmaps comme pour l’illustration fixe.

[Capture animée sur la mission héroïque 171](essais/paladin_repos_v0270/Paladin_repos_en_jeu.gif)

Contrôle du cycle complet sur 64 captures rendues par Godot dans la copie v0.270, avec une horloge de capture contrôlée. La partie basse est identique dans les 64 poses source. Au niveau des bottes sur le plateau, l’écart maximal relevé est d’un niveau de couleur sur 255. Validateur à zéro problème sur 80 dossiers. Bibliothèque d’animations (266) et unités héroïques (46) au vert. La garde est validée par le porteur le 29 novembre 2026 (74f5a44e).


## Frappe au marteau

Proposition du 29 novembre 2026. Le Paladin arme le marteau en reculant légèrement l’épaule, engage le poids du corps dans le coup, puis ramène la main en garde. Le marteau reste dans le poing, le bouclier reste près du buste et les bottes restent au sol. La tête du marteau s’oriente selon la pente de la cible.

Le lot complet defender.alliance.paladin contient la garde validée et trois planches de frappe à 64 poses sur 1,04 s chacune (attack, attack_up, attack_down). Le cadre, l’échelle et l’appui sont communs à la garde. Activer les mipmaps. La première et la dernière pose de chacune des trois frappes sont identiques à la pose initiale de garde.

[Capture animée des deux diagonales](essais/paladin_frappe_v0270/Paladin_frappe_en_jeu.gif)

Branchement proposé après validation du porteur. Le rendu choisit attack_up si la cible est au-dessus de max(5 px, 0,33 × écart horizontal), attack_down selon le même seuil en dessous, et attack dans l’intervalle. Le côté gauche ou droit utilise le comportement de retournement des défenseurs. À 0,45 s, afficher un éclat de contact doré bref sur la cible, sans vol de projectile. Utiliser ce même instant pour le rendu de la perte de PV, de la disparition éventuelle et du début du marqueur de ralentissement lié au coup. Les règles de combat restent réglées sur la résolution actuelle. Ce raccord a été essayé dans la copie de contrôle v0.270.

138 captures de la vague 1 en Héroïque, mission 171, E6 vers le haut à gauche et E4 vers le bas à droite. Les 192 poses conservent les bottes à l’identique, et les 768 contrôles de contours ne détectent aucun élément détaché aux seuils examinés. Validateur à zéro problème sur 80 dossiers. Les suites animation (266), unités héroïques (46) et signal d’élimination (22) passent. Frappe en attente de validation.
