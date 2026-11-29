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


## Balayage et onde de choc

Proposition du 29 novembre 2026. Le Seigneur de guerre arme sa lame à deux mains, engage les épaules dans un balayage et fait partir une onde cuivrée du tranchant. Le poids du corps accompagne le geste et les appuis restent au sol. Chaque poing suit le manche de l’armé jusqu’au retour en garde.

Le lot defender.horde.warlord réunit la garde validée et trois planches de frappe à 64 poses sur 1,12 s (attack, attack_up et attack_down). Dimensions, appui et échelle communs à la garde. Activer les mipmaps. Les poses initiale et finale des trois angles coïncident avec la première image de garde.

[Voir l’onde à gauche et à droite en combat](essais/seigneur_frappe_v0270/Seigneur_balaye_en_jeu.gif)

Branchement proposé après validation. Choisir attack_up ou attack_down quand l’écart vertical dépasse max(5 px, 0,33 × écart horizontal), et attack entre les deux. Utiliser le retournement gauche/droite des défenseurs. À 0,52 s, faire partir l’onde du point d’ancrage de la planche, avec sa coordonnée x retournée à gauche. [Ancrages par angle](essais/seigneur_frappe_v0270/lacher.json). Dans l’essai, l’arc s’élargit en allant vers la cible et arrive à 0,70 s. Lorsque la cible se trouve à 5 px ou moins devant le point de départ sur l’axe horizontal, jouer l’impact à 0,52 s directement sur elle. La portée de 3 cases, les dégâts et l’aura restent gérés par les règles actuelles. L’onde représente l’attaque ciblée. L’habillage du cri de guerre viendra séparément.

149 captures en v0.270 sur la mission 171 en Héroïque. Séquences avec onde depuis E6 vers le haut à gauche et depuis E4 vers le bas à droite, puis contrôle du cas à courte distance en E4. Les 192 poses ont été contrôlées pour les raccords et la tenue des appuis. Les 768 contrôles de contours relèvent des îlots d’au plus quatre pixels de planche, inférieurs à un pixel de jeu. Validateur à zéro problème sur 81 dossiers, 335 contrôles ciblés réussis dans la copie d’essai. Balayage en attente de validation.
