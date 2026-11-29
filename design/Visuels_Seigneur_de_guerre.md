# Seigneur de guerre · Pose fixe

Proposition du 29 novembre 2026 pour la récompense héroïque de la Horde, type 49. Le Seigneur de guerre est un orc massif en armure de fer sombre. Ses deux pointes d’ivoire, son tabard rouge court et sa grande lame tenue à deux mains distinguent sa silhouette de celle du Chef de guerre vétéran. Son visage est fermé en garde pour réserver l’ouverture de la mâchoire au cri de guerre.

[Dessin source transparent](essais/seigneur_v0270/seigneur_de_guerre_v001.png) · [Comparaison sur le plateau](essais/seigneur_v0270/Seigneur_sur_le_plateau.png)

Le dessin source est en RGBA, 1 157 × 1 360 px. Cadre (22, 33, 1 112, 1 314), ancre (506, 1 347), hauteur 66 px en jeu. Générer les mipmaps pour retrouver l’échantillonnage de l’essai. Le futur identifiant est `defender.horde.warlord`. La pose fixe a été validée le 29 novembre 2026 (8cb9733c).

Quatre captures sur la mission 171 en Héroïque, v0.270, à l’emplacement E3. Les états de combat et instants de capture relevés coïncident avant et après. Bibliothèque d’animations (266), unités héroïques (46) et illustrations de boutique (201) réussies dans la copie d’essai.

Le dessin a été produit avec l’outil d’image intégré, avec le Chef de guerre vétéran comme référence de style. Consigne initiale

> Create an original full-body transparent game sprite for the Horde’s heroic Warlord. Use the Veteran war chief for style only. Give the Warlord wide charcoal armour with two ivory spikes, a short ember-red sash and a heavy cleaver in a two-handed low guard. Grounded pose, three-quarter right, coherent anatomy and clean transparent edges.

Correction de l’expression de garde

> Close the mouth for the resting pose, preserving the tusks, stern expression, silhouette and equipment.


## Garde animée

Le Seigneur de guerre respire sous ses épaulières et maintient sa lame basse à deux mains. Les poings, le manche et la tête de la lame suivent la même rotation au cours du cycle. Les épaules se soulèvent légèrement et la tresse suit la tête avec un léger retard. Les bottes gardent leur position et la boucle se raccorde à la pose de départ.

La garde proposée contient 64 poses à 30 IPS, soit une boucle de 2,13 s. Référence pour la suite de l’animation : cellules de 224 × 230 px, appui (103, 209), hauteur de cadre 79,672493 px pour une silhouette de 66 px environ. Activer les mipmaps.

[Voir la garde sur la mission 171 en Héroïque](essais/seigneur_repos_v0270/Seigneur_repos_en_jeu.gif)

Les 64 poses ont été capturées en jeu sur v0.270 avec une horloge d’essai contrôlée. Les bottes sont identiques sur la planche source. L’écart relevé sur le plateau au niveau des bottes est au plus d’un niveau de couleur sur 255. Validateur à zéro problème sur 81 dossiers, bibliothèque d’animations (267) et unités héroïques (46) au vert dans la copie d’essai. Le porteur valide la garde le 29 novembre 2026 (5534c567).


## Coup de taille et onde de choc

Le porteur a demandé un geste plus vivant et plus imposant que le premier balayage (867c5f66). L’orc remonte la lame à hauteur d’épaule en transférant son poids vers l’arrière. Après un bref armé, la descente rapide est accompagnée par la rotation du buste et la flexion des genoux. Le corps absorbe le mouvement dans une posture basse avant de se redresser. Les deux mains suivent l’arme et les semelles restent ancrées.

Le lot defender.horde.warlord réunit la garde validée et trois planches de frappe à 64 poses sur 1,24 s (attack, attack_up et attack_down). Dimensions, appui et échelle communs à la garde. Activer les mipmaps. Les poses initiale et finale des trois angles coïncident avec la première image de garde.

[Voir le coup de taille à gauche et à droite en combat](essais/seigneur_fendre_v0270/Seigneur_coup_de_taille_en_jeu.gif)

Branchement proposé après validation. Choisir attack_up ou attack_down quand l’écart vertical dépasse max(5 px, 0,33 × écart horizontal), et attack entre les deux. Utiliser le retournement gauche/droite des défenseurs. À 0,68 s, l’onde part du tranchant, avec la coordonnée x de l’ancrage retournée à gauche. [Ancrages par angle](essais/seigneur_fendre_v0270/lacher.json). L’arc s’élargit vers la cible et arrive à 0,87 s. Si la cible se trouve à 5 px ou moins devant le point de départ sur l’axe horizontal, l’impact se joue à 0,68 s sur la cible. La portée de 3 cases, les dégâts et l’aura restent gérés par les règles actuelles. Le cri de guerre reste un visuel séparé.

167 captures en v0.270 sur la mission 171 en Héroïque. Séquences depuis E6 vers le haut à gauche et depuis E4 vers le bas à droite, et contrôle du cas à courte distance en E4. Appuis et images de raccord contrôlés sur les 192 poses. Les éventuels îlots détectés aux quatre seuils d’opacité sont d’une surface inférieure à un pixel de jeu. Validateur à zéro problème sur 81 dossiers et 335 contrôles ciblés réussis dans la copie d’essai. Cette attaque a été écartée par le porteur au profit de dessins image par image.


## Reprise image par image

Décision du porteur du 29 novembre 2026. L’attaque doit être réalisée avec des sprites dessinés image par image, à raison de 120 images par animation. Le pilote commence par une vue, de la garde au retour en garde. Les épaules, la tête, le bassin et les jambes sont dessinés ensemble dans chaque pose. Les bottes, les deux prises sur le manche et la silhouette de la lame sont les repères des raccords.

[Planche de travail](essais/seigneur_image_par_image_v0270/Poses_dessinees.png). Le porteur a demandé un aperçu animé de ces poses le 29 novembre 2026. [GIF d’essai du geste](essais/seigneur_image_par_image_v0270/Seigneur_coup_de_taille_poses_dessinees.gif), avec 17 images temporisées sur une capture du plateau, à taille native et en gros plan. Le dossier contient 15 nouveaux dessins disposés entre les deux poses de garde déjà validées. Les trois sources transparentes et les cellules séparées de 224 × 230 px sont jointes. Les dessins intermédiaires et les corrections d’appuis restent à produire pour atteindre les 120 images. Un essai de calcul automatique entre les poses a révélé des doubles contours sur la lame et les gants. Seuls les dessins ont été retenus pour la reprise.

Le jeu limite actuellement chaque planche à 64 images sur une ligne. Proposition testée en copie v0.270 : 120 cellules sur une grille de 12 colonnes par 10 rangées, lues de gauche à droite puis de haut en bas. Format du pilote 2 688 × 2 300 px, champ columns facultatif, ancienne bande conservée si ce champ est absent. Les 120 positions ont été vérifiées et les 267 contrôles de la bibliothèque passent dans la copie après adaptation de la borne attendue. Intégration moteur à réaliser par Claude Code.

### Consignes de dessin

Les trois sources ont été créées avec l’outil d’image intégré.

> Draw a professional 2D game animation KEY POSE CONTACT SHEET. Original Horde Warlord from attached canon art; redraw the complete character in each of exactly eight separate CEL illustrations, arranged strictly as four equal columns by two equal rows in a single wide transparent image. Clean even transparent gutters on all sides between cells, one whole character inside each cell; no typography, no effects, no ground, no outline of the grid. The SAME ORC in ALL eight cells: olive skin, two tusks, dark short topknot, facial scar, bronze-edged dark purple charcoal iron armor, exactly two ivory spikes on his far shoulder, short vermilion tabard, huge straight-handled rectangular heavy silver cleaver. Match the reference cel shading, large body proportions, and 3/4 game camera facing screen-right. Keep the bottoms of both heavy boots at a stable ground line within each cell, camera and scale locked, character must not turn toward viewer. Both hands visibly gripping the SAME continuous straight haft in all eight drawings, full body and full weapon always visible. Key poses reading LEFT TO RIGHT, first row then second row: 1 low guard matching reference; 2 knees flex to load and hilt starts rising, blade diagonal above waist; 3 body rises and turns into a high guard, blade beside his head above right shoulder, haft diagonal, visible grip; 4 high guard remains but shoulders start lunging forward, jaw clenched, blade raised on right. 5 powerful downward strike to the right, torso lunges and shoulders rotate, two hands grip with weapon lowered in front of him; 6 very low follow-through, knees deeply flexed, blade low to the right with clearance above the boots; 7 reclaim the center stance and bring the cleaver back to horizontal at belt height; 8 low guard again matching pose 1. Staging must express transfer of weight through chest, head, hips and both legs, every entire pose drawn anew for the pose. Clear limb anatomy and balanced grounded energy, no smear frames, no action trail. Make all eight readily comparable in alignment, proportions and size, with at least 5% clear margin in each cell.

> Draw a new transparent 2D GAME ANIMATION sheet of FOUR separate full-body in-between key drawings for this exact Orc Warlord from the reference contact sheet, matching the top-right high pose and the bottom-left low strike. Layout one horizontal row of exactly FOUR equal-width columns, transparent gutters, each full character and weapon fits within his own cell. All face screen right at same three-quarter angle. Same exact grounded boots positions, charcoal purple bronze pauldrons, two ivory spikes, same exact proportions and size in all four cells. Both hands hold one straight handle; both closing fists clearly on the handle throughout. Cleaver blade stays on right side of his figure. Each frame redrawn in full to capture weight transfer, no effects. Frame 1 high guard, blade above far shoulder at 55 degrees, raised elbows; frame 2 whole torso starts pitching forward, hands and blade traveling diagonally down, blade still at head height at 35 degrees; frame 3 torso lowered, blade descending through chest height at 10 degrees and arms pushing forward; frame 4 strong forward low follow-through with both knees flexing, blade just below waist at 23 degrees to the ground to the right. Keep the two shoulder spikes, red short tabard, broad body and grip spacing consistent all the way. Match the attached art clean bold contour and cel shading, no clipping, no numbers or lettering, crisp clean actual transparency. Make four distinguishable progressive poses, not copies.

> Redraw FOUR independent full-body hand-drawn video-game frames of the attached exact olive green orc, in a horizontal row, genuine transparent background and gutters. Focus on recovery AFTER a powerful chop. Preserve the two ivory pauldrons spikes, topknot, armor style, scar and tusks, steel cleaver, and two hands visibly gripping the same straight shaft. Keep BOTH boots planted in the same location across all four panels, comparable character scale and anatomy. Same three-quarter angle facing screen right. Each pose completely redrawn, no effects, no text, no background. In frame 1 he is crouched forward with the blade very low on the right, the torso over the lead knee. In frame 2 the chest rises halfway from the crouch, blade still low but tilting back up. In frame 3 weight returns to the hips, spine straightens, blade held almost horizontally near the belt, head and shoulder align. In frame 4 he is back in the neutral broad stance with blade held across the waist horizontally. Use consistent outlines, simple clean cel shading matching the reference. Same boots, same silhouette proportions, same camera, no cropping. Four cells exactly.
