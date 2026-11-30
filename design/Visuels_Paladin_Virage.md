# Éclat du Paladin dans un virage

Essai en combat le 1er décembre 2026 au Gué, à E2 sur copie v0.279.

![Cible sur le tronçon et cible en virage](essais/paladin_virage_v0279/Paladin_virage.gif)

[Départ, virage et impact en trois images](essais/paladin_virage_v0279/Paladin_virage.png).

Un ennemi de test vivant aborde le même virage dans les deux scènes. À gauche, il est encore sur le tronçon pendant tout le vol. À droite, il tourne pendant le vol. Le projectile garde le même axe entre le marteau et le point d’arrivée prédit. Le repère du ralentissement apparaît à l’impact dans les deux cas.

152 captures, 76 par scène. La vérification contrôle la position du projectile sur l’axe, le passage du virage pendant le vol et le passage du repère de ralentissement de l’état masqué à l’état visible. Dans le moteur, le départ est prévu à 0,46 s et l’impact à 0,63 s. Le pas de capture de 20 ms montre le premier repère à 0,64 s. 115 contrôles ciblés réussis. L’essai couvre une cible qui survit au tir, sur un seul virage, sans modification à intégrer pour le Paladin.
