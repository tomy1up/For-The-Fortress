# Éclat du Paladin dans un virage

Essai en combat le 1er décembre 2026 au Gué, à E2 sur copie v0.279.

![Cible sur le tronçon et cible en virage](essais/paladin_virage_v0279/Paladin_virage.gif)

[Départ, virage et impact en trois images](essais/paladin_virage_v0279/Paladin_virage.png).

Un ennemi de test vivant aborde le même virage dans les deux scènes. À gauche, il est encore sur le tronçon pendant tout le vol. À droite, il tourne pendant le vol. Le projectile garde le même axe entre le marteau et le point d’arrivée prédit. Le repère du ralentissement apparaît à l’impact dans les deux cas.

152 captures, 76 par scène. La vérification contrôle la position du projectile sur l’axe, le passage du virage pendant le vol et le passage du repère de ralentissement de l’état masqué à l’état visible. Dans le moteur, le départ est prévu à 0,46 s et l’impact à 0,63 s. Le pas de capture de 20 ms montre le premier repère à 0,64 s. 115 contrôles ciblés réussis. L’essai couvre une cible qui survit au tir, sur un seul virage, sans modification à intégrer pour le Paladin.

## Contrôle de l’éclat intégré en v0.291

Contrôle du 1er décembre 2026 en mission 171 Héroïque. Le Paladin tire depuis l’emplacement 6 vers la gauche et depuis l’emplacement 4 vers la droite. L’éclat part du marteau à 0,46 s. Le vol dure 0,17 s. Le point visé reste fixe pendant les deux tirs observés. Le repère de ralentissement apparaît à l’impact sur la cible vivante.

![Quatre instants dans les deux sens](essais/paladin_eclat_v0291/Eclat_et_impact.png)

[Captures animées à ×1](essais/paladin_eclat_v0291/Paladin_x1.gif) · [Captures animées à ×2](essais/paladin_eclat_v0291/Paladin_x2.gif)

La première capture qui montre le ralentissement se situe à 0,633 s à ×1 et à 0,667 s à ×2, selon le pas de capture. Le seuil du moteur reste 0,63 s dans les quatre séquences. Le retour en garde après le geste de 1,08 s est observé dans les deux orientations. Le contrôle réunit 108 images tirées de la simulation à vitesse fixe et 428 contrôles ciblés des unités héroïques, des animations et du ralentissement. Les captures portent sur deux tirs dont les cibles survivent. Le rendu est celui de la v0.291.
