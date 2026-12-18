# Guerrier orc — les deux appuis en dessins complets

![Huit dessins lus de gauche à droite, avec une réduction proche de la taille du plateau](essais/infanterie_v0326/Guerrier_poses8.png)

Étude en trois quarts vers la droite. La jambe proche porte une botte claire, la jambe éloignée une botte sombre. Les quatre premières poses transfèrent le poids sur la botte claire. Les quatre suivantes inversent l’appui. La hache reste dans le poing droit et avance lorsque la jambe sombre passe devant.

Les deux feuilles de quatre dessins complets proviennent de la génération d’images. La [première](essais/infanterie_v0326/Guerrier_contacts.png) donne les contacts et les passages, la [seconde](essais/infanterie_v0326/Guerrier_transferts.png) les transferts et les extensions. Lire les cases dans l’ordre habituel en alternant les feuilles. Le montage Godot place chaque dessin entier par rapport à la boucle de ceinture et au bas des bottes, avec une échelle commune. Aucune articulation ni déformation.

## Contrôle avant les intervalles

Les huit silhouettes restent dans leurs cases de 627 pixels au seuil alpha de 50 %. L’alternance des jambes est lisible sur les deux rangs. Le passage de 4 à 5 reste trop brutal pour la hache et le poing libre. La botte sombre doit encore passer du genou levé à la prise de contact. Entre 7 et 8, la botte claire se déplie trop vite. La hauteur visible varie de 577 à 604 pixels environ. Surveiller la remontée de tête en 5 et 7. Dessiner ensuite les intervalles complets et reprendre les variations de gabarit. Aucun essai de fluidité en combat à ce stade. Ne pas brancher ces huit dessins tels quels.

## Seize dessins — contrôle des intervalles

![Lecture lente à gauche et double vitesse à droite](essais/infanterie_v0326/Guerrier_lecture16.gif)

Essai au ralenti, indépendant du jeu. À gauche, une pose toutes les 80 ms. À droite, deux cycles sur la même durée, avec une pose sur deux pour exposer les écarts si le rendu saute une image. Ce montage ne mesure pas la cadence du moteur. Les 16 images décodées du GIF ont un écart moyen maximal de 0,52 sur 255 par canal par rapport aux rendus.

![Séquence dans l’ordre de lecture et réduction à chaque rangée](essais/infanterie_v0326/Guerrier_poses16.png)

Les images impaires reprennent les huit dessins précédents. Les nouvelles feuilles de quatre poses complètes fournissent les [images 6, 8, 12, 14](essais/infanterie_v0326/Guerrier_intervalles.png) et les [images 2, 4, 10, 16](essais/infanterie_v0326/Guerrier_retombees.png). Aucune silhouette ne touche son bord de case au seuil alpha de 50 %.

La reprise de la jambe claire en 12 et l’extension en 14 précisent la seconde moitié du pas. Le bras armé avance en 6 puis repart en arrière en 7. La tête remonte trop vite entre 8 et 9. C’est aussi la plus forte variation moyenne du panneau de gauche, 13,6 sur 255 contre 11,0 au raccord 16–1. Refaire le passage du genou sombre sous la ceinture et la sortie du pas avant de multiplier les intervalles. Étude non livrable en jeu.

## Reprise des poses 6 à 9

![Nouvelle lecture lente à gauche et une image sur deux à droite](essais/infanterie_v0326/Guerrier_reprise16.gif)

Les [quatre dessins complets du pas sombre](essais/infanterie_v0326/Guerrier_pas_sombre.png) remplacent les cases 6 à 9. Les douze autres restent identiques. [Examiner les seize poses dans l’ordre](essais/infanterie_v0326/Guerrier_suite16.png).

Sur l’agrandissement de gauche, le centre des pixels clairs de la lame reculait de 8,7 pixels entre 6 et 7. Il avance désormais de 2,5 pixels. Le petit retour de 0,5 pixel entre 7 et 8 concerne la forme de la lame. Entre 8 et 9, le haut du bandeau remonte de 1 pixel au lieu de 13. Le plus grand écart moyen par canal sur les cinq transitions entre 5 et 10 passe de 13,58 à 11,37 sur 255. Ces repères de dessin sont mesurés avant encodage, sans prétendre mesurer la fluidité perçue. Les seize images décodées de 80 ms restent sous 0,54 d’écart moyen par canal avec les rendus.

La jambe sombre passe encore rapidement du genou levé à la jambe tendue en 7–8. Le plus grand changement sur la boucle est maintenant en 13–14, sur l’extension de la jambe claire. Dessiner les deux sorties de genou et vérifier les semelles en déplacement. Essai hors jeu.
