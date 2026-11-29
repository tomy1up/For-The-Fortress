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

Les 64 poses ont été capturées en jeu sur v0.270 avec une horloge d’essai contrôlée. Les bottes sont identiques sur la planche source. L’écart relevé sur le plateau au niveau des bottes est au plus d’un niveau de couleur sur 255. Validateur à zéro problème sur 81 dossiers, bibliothèque d’animations (267) et unités héroïques (46) au vert dans la copie d’essai. La garde attend l’avis du porteur. L’attaque et le rendu du cri restent à produire.
