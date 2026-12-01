# Armes lourdes et explosifs à taille de jeu

Comparatif du 1er décembre 2026 sur copie v0.279 au Seuil des Cendres, à E2. Vingt captures sur les deux factions, en garde et au début du tir.

![Alliance](essais/silhouettes_siege_v0279/Silhouettes_Alliance.png)

![Horde](essais/silhouettes_siege_v0279/Silhouettes_Horde.png)

Les tenues et poses distinguent l’Arbalétrier et l’Arbalète lourde. Le fusil long de l’Arquebusier, le canon du Bombardier et la baliste sur châssis restent reconnaissables. Côté Horde, la bombe du Sapeur, le paquet porté par le Grenadier et le disque du Poseur de mines différencient les trois silhouettes. La catapulte et la baliste occupent des volumes distincts.

## Filtrage du lancer du Sapeur

L’image devient plus crénelée quand le jeu passe de la garde à la planche de lancer. L’essai active `mipmaps/generate=true` pour la seule planche `defender.horde.sapper/attack.png` dans une copie de travail. Les contours se raccordent mieux à la garde, avec des détails légèrement plus doux au visage.

![Avant-après en mouvement](essais/silhouettes_siege_v0279/Sapeur_filtrage.gif)

[Comparatif fixe](essais/silhouettes_siege_v0279/Sapeur_filtrage.png).

Le comparatif des dix unités a passé 1 290 contrôles ciblés. L’essai du Sapeur compte 26 images avant et 26 après. Neuf diffèrent pendant la lecture de sa planche, avec les mêmes instants et effectifs ennemis. Les 69 contrôles de présentation des projectiles passent aussi sur cette copie réimportée. Le porteur valide le réglage pour le prototype le 1er décembre 2026 (6e2f72f2). Le réglage d’import est livré sur la branche artistique.
