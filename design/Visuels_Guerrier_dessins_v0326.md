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

## Sortie des genoux et premier contrôle des semelles

![Dix-huit dessins au ralenti, lecture une image sur deux à droite](essais/infanterie_v0326/Guerrier_pas18.gif)

La [planche de lecture](essais/infanterie_v0326/Guerrier_pas18.png) intercale deux dessins complets. La pose 8 vient du haut gauche des [extensions](essais/infanterie_v0326/Guerrier_extensions.png), la 15 du haut droit du [pas clair](essais/infanterie_v0326/Guerrier_pas_clair.png). Les autres propositions de ces deux feuilles sont écartées. La première variante du pas clair tirait la botte d’appui trop loin en arrière. L’écart moyen maximal sur l’extension claire passe de 12,68 à 12,31 sur 255. Les 18 images du GIF durent 80 ms chacune et restent sous 0,56 d’écart moyen par canal avec les rendus.

### Appuis à reprendre avant intégration

Simulation rectiligne horizontale au pas actuel de 25,6 px par cycle. Pour chaque pose, prendre la moyenne des abscisses des pixels opaques à plus de 50 % sur les huit dernières lignes visibles, soustraire l’abscisse de référence de la ceinture, multiplier par 0,058 et ajouter le déplacement cumulé. Exclure les doubles contacts du bilan. La semelle claire en appui plat recule d’environ 4 px entre 3 et 4 puis repart de 1,5 px vers l’avant entre 4 et 5. La sombre recule de 4,4 px entre 12 et 14. Ce repère de silhouette est une approximation, hors combat. Revoir la position du pied porteur dans les dessins complets, sans déplacer brutalement le buste.

Pour reproduire le montage, les feuilles dans l’ordre sont contacts, transferts, intervalles, retombées, pas sombre, extensions et pas clair. Numérotation à partir de zéro par rangée sur les sept feuilles successives.

- Cases retenues — 0, 12, 4, 13, 1, 16, 17, 20, 18, 19, 14, 6, 10, 3, 25, 11, 7, 15.
- Abscisses locales de référence — 355, 356, 355, 353, 355, 365, 363, 366, 373, 371, 362, 350, 375, 361, 354, 360, 359, 357.

## Réduire le glissement sans secouer le buste

![Lecture ralentie, cycle complet à gauche et une image sur deux à droite](essais/infanterie_v0326/Guerrier_equilibre18.gif)

La [nouvelle séquence](essais/infanterie_v0326/Guerrier_equilibre18.png) prend les dessins de gauche de la feuille [appuis fixes](essais/infanterie_v0326/Guerrier_appuis_fixes.png) pour 3 et 12, et le dessin inférieur gauche de [relève claire](essais/infanterie_v0326/Guerrier_releve_claire.png) pour 13. Les autres dessins de ces deux feuilles ne sont pas utilisés. Chaque correction de placement porte sur le dessin entier.

Sur la simulation horizontale, l’amplitude du déplacement du repère de semelle descend de 4,02 à 0,97 px en 3–5 et de 4,38 à 1,36 px en 12–14. Un premier calage réduisait ces amplitudes à environ 0,2 px, mais faisait sauter le haut du corps. Le calage retenu limite la variation moyenne par canal de 13 à 14 à 12,18 sur 255 contre 14,22 pour ce premier calage. Le GIF conserve les 18 images de 80 ms, écart moyen maximal par canal inférieur à 0,56 sur 255.

Le recul à la poussée reste visible au calcul entre 6 et 7 (3,27 px) et entre 14 et 15 (2,27 px). Distinguer le passage du talon à la pointe d’un véritable glissement en suivant l’avant de la semelle sur une route défilante. Aucun changement dans le jeu.

Ajouter les deux feuilles ci-dessus dans cet ordre aux sept précédentes. Cases retenues et abscisses locales pour l’atelier, numérotation des cases depuis zéro.

- Cases — 0, 12, 28, 13, 1, 16, 17, 20, 18, 19, 14, 30, 34, 3, 25, 11, 7, 15.
- Abscisses — 355, 356, 355, 345, 356, 363, 363, 366, 373, 371, 362, 363, 370, 350, 354, 360, 359, 357.

## Contrôle de la poussée sur sol défilant

![Les graduations défilent sous les deux bottes. Un cycle à gauche et deux à droite, avec réduction en bas.](essais/infanterie_v0326/Guerrier_route18.gif)

Lecture ralentie en atelier, à vitesse simple et double. Les petites graduations sont espacées de 6,4 px à taille de plateau, les grandes de 25,6 px. Le sol avance en continu sous les 18 dessins. Les 72 images de 20 ms donnent 1,44 s à gauche et 0,72 s à droite par cycle. Les 36 images de la seconde boucle de droite correspondent aux premières avant encodage, hors bord de séparation. Le raccord final est identique au départ. L’écart moyen maximal par canal du GIF décodé est inférieur à 0,49 sur 255.

Le point le plus avancé des huit dernières lignes de la semelle au seuil alpha de 50 % recule de 3,80 px en 6–7 et de 2,69 px en 14–15. Le recul persiste sur les quinze dernières lignes (3,79 et 2,69 px). Le changement de contact entre talon et pointe ne suffit donc pas à expliquer le défaut.

Une nouvelle feuille de poses plus ramassées est écartée. La pose 7 proposée réduit le déplacement en 6–7 mais reporte un recul de 4,55 px en 7–8. Idem sur la botte sombre avec un recul de 2,99 px en 15–16. Garder le montage précédent comme témoin. Reprendre ensemble les phases 6 à 9 et 13 à 17 avec une trajectoire de semelle continue. Le changement de vue sur route diagonale reste à tester ensuite.

## Foulée de 36 pixels en atelier

![Une boucle à gauche et deux à droite, avec les nouvelles graduations de 9 pixels](essais/infanterie_v0326/Guerrier_foulee18.gif)

La [nouvelle pose 7](essais/infanterie_v0326/Guerrier_foulee.png) est le dessin en haut à droite. [Les dix-huit poses](essais/infanterie_v0326/Guerrier_foulee18.png) sont placées en tenant compte du déplacement de la tête et du pied sur chaque demi-cycle. Une première tentative reportait le saut sur la tête, avec un déplacement horizontal du centre du bandeau de 12 px sur l’agrandissement entre 7 et 8. Le montage retenu ramène ce déplacement à 2,9 px. Les dessins restent entiers.

L’essai augmente aussi la longueur du cycle de 25,6 à 36 px. Dans le GIF, la durée de lecture reste fixe et le sol défile donc plus vite. En jeu, à vitesse de déplacement constante, la cadence du pas diminuerait de 29 %. Aucune valeur du jeu ne change. Il reste à comparer les deux réglages à vitesse de route égale.

| Déplacement absolu de la pointe par rapport au sol | Témoin | Essai |
|---|---:|---:|
| 6 → 7 | 3,80 px | 0,49 px |
| 7 → 8 | 0,20 px | 2,70 px |
| 8 → 9 | 0,78 px | 0,20 px |
| 13 → 14 | 1,83 px | 1,59 px |
| 14 → 15 | 2,69 px | 1,31 px |
| 15 → 16 | 0,66 px | 0,73 px |
| 16 → 17 | 1,66 px | 2,05 px |

Le maximum baisse sur les deux séries, mais le défaut se décale en partie. Reprendre 7–8 et 16–17. Le raccord de la boucle et les deux tours à droite ont été contrôlés comme précédemment. Écart moyen maximal du GIF décodé inférieur à 0,49 par canal sur 255.

Pour reproduire cet essai, ajouter la feuille de foulée en dixième position. Remplacer la case 17 par 37 à la pose 7, bas de case utile à 603. Abscisses locales dans l’ordre — 355, 356, 355, 347, 357, 364, 339, 356, 363, 371, 362, 363, 367, 353, 343, 358, 360, 357.

## Même vitesse de route, deux longueurs de pas

[Voir les cinq secondes de comparaison à 50 images par seconde](essais/infanterie_v0326/Guerrier_cadence.mp4)

La même série de 18 dessins joue à gauche sur 25,6 px et à droite sur 36 px. En haut le sol défile à 35,904 px/s, en bas à 71,808 px/s. Ces vitesses d’atelier donnent un raccord commun sur cinq secondes. Elles ne proviennent pas d’une mission. Chaque ligne montre aussi le personnage réduit à environ 34 px. Les traits longs sont espacés de 17,952 px à cette échelle.

Sur les 250 images, la série courte parcourt sept cycles en haut et quatorze en bas. La longue en parcourt cinq et dix. La courte saute deux dessins en bas à cette cadence de capture. La longue montre toutes les poses mais seulement 18 changements par seconde en haut. Pour garder la foulée longue sans perdre la fréquence de la courte à vitesse égale, viser au moins 26 dessins distincts. Ce nombre ne garantit pas la fluidité.

### Contribution de chaque correction

Déplacement absolu du bord avant de la semelle sur les huit dernières lignes visibles. Onze transitions mesurées entre les poses 3 et 9 puis 12 et 17, hors doubles contacts. L’amplitude est la différence entre les positions extrêmes sur chaque appui.

| Dessins et placement | Cycle | Moyenne | Maximum | Amplitude claire | Amplitude sombre |
|---|---:|---:|---:|---:|---:|
| Témoin | 25,6 px | 1,32 | 3,80 | 6,14 | 4,61 |
| Témoin | 36 px | 1,22 | 3,22 | 3,77 | 3,48 |
| Reprise | 25,6 px | 1,17 | 3,28 | 5,56 | 4,06 |
| Reprise | 36 px | 1,10 | 2,70 | 2,96 | 2,90 |

Conserver 36 px comme hypothèse d’atelier. L’allongement réduit surtout la dérive cumulée. Le redessin et le calage réduisent aussi les écarts à longueur constante. Les deux pics à reprendre restent en 7–8 et 16–17. Dessiner d’abord un passage par appui en visant le milieu de la trajectoire de la semelle. Ne pas modifier le jeu.

Contrôle du montage hors jeu — même position des graduations dans les deux colonnes à chaque instant, écart moyen inférieur à 0,006 sur 255 dans les bandes mesurées. Le rendu suivant les 250 images est identique au premier avant compression. Comparaison des 250 images décodées du MP4 aux sources, SSIM global de 0,995.

## Vingt dessins et deux poussées

![Lecture lente sur 36 px de sol, une boucle à gauche et deux à droite](essais/infanterie_v0326/Guerrier_pas20.gif)

Le [montage de vingt poses](essais/infanterie_v0326/Guerrier_pas20.png) utilise trois dessins de la [feuille des passages](essais/infanterie_v0326/Guerrier_passages.png). Le dessin supérieur droit a été écarté car la semelle repartait en avant. Les deux appuis commencent désormais à dix poses d’intervalle. La foulée reste à 36 px en atelier.

Le repère à l’avant de la semelle, mesuré sur les huit dernières lignes comme précédemment, se déplace au maximum de 1,16 px entre deux poses sur l’appui clair (3 à 10) et de 1,33 px sur le sombre (13 à 19), contre 2,70 et 2,05 px avant la reprise. Ces mesures excluent les doubles contacts. L’amplitude totale reste de 2,02 et 1,79 px. Le centre du bandeau se décale encore de 5,2 px sur l’agrandissement entre 14 et 15, soit environ 1 px à taille de plateau. Vérifier ce passage en dessinant la suite.

Le GIF de contrôle conserve la lecture lente à 80 ms par dessin à gauche. Les 80 images décodées à 20 ms ont un écart moyen maximal par canal inférieur à 0,50 sur 255. Raccord identique au départ et deux tours identiques à droite avant encodage, hors bord de séparation. Pas de modification en jeu.

Ajouter la feuille des passages en onzième position dans l’ordre des sources. Les listes suivantes reprennent le numérotage depuis zéro.

- Cases — 0, 12, 28, 13, 1, 16, 40, 17, 20, 18, 19, 14, 30, 34, 3, 24, 25, 42, 43, 15.
- Abscisses — 355, 356, 355, 347, 357, 364, 360, 358, 364, 363, 371, 362, 363, 371, 349, 350, 351, 362, 344, 357.
- Bas des cases utiles — 584, 591, 597, 591, 584, 601, 604, 598, 600, 605, 609, 602, 609, 605, 610, 610, 609, 605, 605, 593.

## Déroulé des deux semelles en vingt-deux dessins

![Foulée de 36 px au ralenti et au double de cette cadence](essais/infanterie_v0326/Guerrier_pas22.gif)

Les deux dessins de gauche de la [douzième feuille](essais/infanterie_v0326/Guerrier_poids.png) font descendre la pointe après le contact du talon aux poses 3 et 14 de la [planche](essais/infanterie_v0326/Guerrier_pas22.png). Les deux dessins de droite sont écartés. Avec les quatre ajouts, la botte sombre reculait de plus de 3 px puis repartait en avant sur le sol défilant.

Sur les huit lignes du bas, le déplacement maximal entre dessins successifs pendant les appuis plats atteint 1,09 px en 4–11 et environ 1,33 px en 15–21. Le calage des silhouettes entières laisse encore un saut du bandeau de 6,1 px agrandis en 16–17, soit 1,16 px sur le plateau. Reprendre ce passage et son opposé en 5–7 avec de nouveaux dessins complets. La fluidité reste à vérifier en déplacement à vitesse de jeu.

Le GIF de travail contient 88 images à 20 ms, avec un dessin tous les 80 ms à gauche et 40 ms à droite. Raccord exact et deux tours identiques à droite hors séparation avant compression. Écart moyen maximal par canal inférieur à 0,50 sur 255 après décodage. Aucun changement dans le jeu.

- Cases — 0, 12, 44, 28, 13, 1, 16, 40, 17, 20, 18, 19, 14, 46, 30, 34, 3, 24, 25, 42, 43, 15.
- Abscisses — 355, 356, 357, 358, 347, 362, 363, 359, 354, 355, 357, 365, 359, 359, 364, 375, 350, 351, 346, 356, 342, 357.
- Bas des cases utiles — 584, 591, 596, 597, 591, 584, 601, 604, 598, 600, 605, 609, 602, 605, 609, 605, 610, 610, 609, 605, 605, 593.

## Passage des jambes sur 24 dessins

![22 à gauche, 24 à droite, vitesse doublée en bas](essais/infanterie_v0326/Guerrier_24.gif)

[Comparaison à 60 images/s sur six secondes](essais/infanterie_v0326/Guerrier_24.mp4) · [Planche](essais/infanterie_v0326/Guerrier_24.png) · [Treizième feuille](essais/infanterie_v0326/Guerrier_croise.png)

Les dessins de gauche de la feuille ajoutent les poses 7 et 18. Chacun représente le guerrier entier. Le pied passe derrière la jambe claire au premier pas et devant la jambe sombre au second. La case 35 essayée à la place de la 50 provoquait un recul de 1,92 px. Le montage retenu conserve une échelle commune et cale chaque dessin entier sur le sol.

Sur les appuis plats 4–12 et 16–23, le plus grand écart entre deux positions de la pointe au sol est respectivement de 1,17 et 1,05 px environ. Un glissement cumulé reste visible, notamment en fin d’appui clair. Le déplacement horizontal maximal du centre du bandeau passe de 6,09 à 3,83 px sur l’agrandissement, soit de 1,16 à 0,73 px au format du plateau. Vérifier encore le rythme du passage 17–18 et la hauteur de la tête en 7.

Atelier Godot à 36 et 72 px/s, même sol à gauche et à droite. Les deux colonnes donnent 22 et 24 images de personnage distinctes sur le premier cycle. Le raccord et les deux tours du bas sont identiques avant encodage. Le MP4 restitue 360 images. Le GIF de 60 images dure une seconde et son écart moyen maximal par canal reste inférieur à 0,50 sur 255. Privilégier la vidéo pour la cadence. Aucune intégration en mission.

- Cases — 0, 12, 44, 28, 13, 1, 48, 16, 40, 17, 20, 18, 19, 14, 46, 30, 34, 50, 3, 24, 25, 42, 43, 15.
- Abscisses — 355, 356, 357, 355, 346, 354, 386, 368, 361, 355, 357, 359, 364, 358, 356, 356, 365, 368, 354, 355, 350, 357, 340, 357.
- Bas des cases utiles — 584, 591, 596, 597, 591, 584, 585, 601, 604, 598, 600, 605, 609, 602, 605, 609, 605, 602, 610, 610, 609, 605, 605, 593.

## Stabilité et cadence sur 30 dessins

[Vidéo à 60 images/s](essais/infanterie_v0326/Guerrier_30.mp4) · [Planche](essais/infanterie_v0326/Guerrier_30.png) · [Quatorzième feuille](essais/infanterie_v0326/Guerrier_reprise.png)

![24 à gauche, 30 à droite, double vitesse en bas](essais/infanterie_v0326/Guerrier_30.gif)

En atelier, les anciennes poses 7 et 18 avaient une ceinture trop haute. Remplacement et ajout de six dessins nets au cycle. Chaque dessin complet est normalisé sans modifier son rapport largeur/hauteur. Le sommet de la silhouette suit une légère oscillation de deux pas. Aucune articulation animée séparément.

- Sur un cycle de 36 px en une seconde, le rendu à 60 Hz alterne deux et trois images par dessin à gauche. À droite, exactement deux images par dessin puis une à vitesse double. Raccord et deux tours du bas identiques avant encodage.
- À 0,058 px par unité source, la hauteur varie de 33,0 à 35,1 px avant et de 33,8 à 34,4 px après. Plus grand saut entre dessins de 0,99 à 0,12 px. Écart maximal sommet–boucle de ceinture entre deux dessins de 1,10 à 0,70 px. Le centre du rouge du bandeau se décale horizontalement au maximum de 3,83 puis 1,83 px sur le rendu agrandi.
- Les volumes ne sont pas strictement identiques. La position des défenses sous le bandeau change encore, notamment entre 22 et 23. Le repère de la pointe au sol varie jusqu’à environ 1,8 px entre poses en 26–27. Reprendre les bottes en 8–9 et 26–27 avant intégration. Contrôle hors mission.

Montage depuis zéro, découpe intérieure de 3 px pour éviter les bords des autres cases.

- Cases — 0, 12, 44, 28, 52, 13, 1, 54, 16, 40, 5, 17, 20, 21, 18, 19, 14, 46, 30, 34, 33, 55, 3, 24, 25, 11, 7, 42, 43, 15.
- Abscisses — 356,357,354,353,380,350,358,386,369,358,346,357,360,360,364,368,358,354,354,365,369,325,355,352,348,365,357,361,339,358.
- Bas — 584,591,596,597,617,591,584,618,601,604,583,598,600,600,605,609,602,605,609,605,602,618,610,610,609,603,589,605,605,593.
- Facteurs uniformes — 1.01288,1.00112,0.99055,0.9848,0.96117,1.00112,1.01288,0.97116,1.0094,1.00177,1.02754,1.01871,1.01378,1.01113,1.00259,0.99063,0.98261,0.97401,0.97005,0.99055,0.9977,0.96935,0.97438,0.97442,0.98183,1.01176,1.02047,1.00347,1.00085,1.00259.

## Soixante dessins par foulée

[Comparaison à 60 images/s](essais/infanterie_v0326/Guerrier_60.mp4) · [Planche des 60 dessins](essais/infanterie_v0326/Guerrier_60.png)

La proposition à 30 dessins a été refusée pour manque de fluidité. En atelier, ancienne série à gauche et nouvelle à droite, sur le même sol à 36 px/s en haut et 72 px/s en bas. Le cycle à droite contient 60 dessins entiers différents en une seconde. En bas, une pose sur deux est visible à 60 Hz. Aucun pivot, mélange ou morphing.

La mesure sur le personnage agrandi, hors sol, donne 30 puis 60 rendus distincts. Entre deux dessins différents, l’écart absolu moyen des canaux passe de 12,22 à 7,91 sur 255. Le maximum passe de 16,22 à 16,47. Le déplacement horizontal maximal du centre du bandeau passe de 1,83 à 1,49 px agrandis. Les deux tours du bas et le raccord sont identiques avant compression. Les 360 images du MP4 sont décodées et comparées à la source en haut à droite. Au premier tour, chaque image retrouve son propre dessin comme plus proche voisin.

Le pic en 26–27, le changement de volume en 6–7 et les appuis en 43–45 restent à reprendre. Le repère de la pointe au sol varie encore de 3,3 px entre 44 et 45. Cette étude ne remplace aucune animation du jeu.

Après les 56 premières cases, réserver 56–71. Les feuilles Guerrier_60_arriere, autre, pousse, allonge et contact60 commencent respectivement à 72, 88, 104, 120 et 136. Cases de 313 px avec origines 0, 314, 627 et 940 sur chaque axe. Retrait intérieur de 3 px. Les facteurs s’appliquent aux dessins entiers.

- Cases — 88, 89, 90, 91, 92, 52, 13, 45, 1, 54, 16, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 151, 78, 79, 80, 81, 84, 55, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135.
- Centres — 191,192,193,194,193,386,359,357,363,385,369,193,189,187,186,184,183,182,183,183,183,183,184,185,185,186,187,188,186,185,185,185,184,184,186,186,185,186,183,185,183,182,184,326,181,179,179,179,178,178,179,180,181,180,181,181,181,181,181,181.
- Bas — 306,306,305,305,304,617,591,595,584,618,601,303,304,304,303,302,301,301,301,300,300,300,300,300,301,304,291,289,289,291,293,294,296,296,296,296,299,299,289,289,290,290,290,618,306,306,306,306,305,305,305,305,306,305,305,305,307,308,308,308.
- Facteurs — 2.00155,2.00514,2.01605,2.02061,2.02581,0.96064,0.99829,0.99168,1.00766,0.96362,0.99941,2.01203,2.00841,2.01191,2.02241,2.02593,2.03621,2.03912,2.04153,2.05753,2.05865,2.05903,2.05865,2.05753,2.0486,2.03212,2.14727,2.15951,2.15576,2.13628,2.11717,2.10612,2.08805,2.08555,2.08369,2.08253,2.06738,2.06776,2.0616,2.06344,2.05864,2.06162,2.07228,0.97104,1.96174,1.96515,1.96833,1.97774,1.98008,1.98848,1.98291,1.98993,1.98291,1.98848,1.98673,1.98438,1.97492,1.96515,1.96174,1.95826.

## Raccords de la foulée complète

[Comparatif vidéo](essais/infanterie_v0326/Guerrier_raccords.mp4) · [Planche](essais/infanterie_v0326/Guerrier_raccords.png)

Le porteur apprécie la direction des 60 dessins mais signale des saccades sur la boucle. Essai hors jeu, même mise en page et vitesses que ci-dessus. À gauche, la précédente série de 60. À droite, deux nouvelles feuilles pour les passages de jambes et un calage du dessin entier sur le bandeau et le sol. Les deux séries occupent une seconde chacune à vitesse normale. Aucun membre animé séparément.

Sur le cadrage agrandi de la ligne du haut, l’écart moyen absolu des canaux entre voisins, retour compris, passe de 7,91 à 6,51 sur 255. Le plus grand déplacement horizontal du centre du bandeau passe de 1,49 à 1,18 px. Le maximum global reste pratiquement inchangé (16,47 puis 16,48). Les pics se concentrent aux quatre raccords 60–1, 16–17, 30–31 et 44–45. Reprendre en premier le décollement de la botte arrière et la main sur le manche en fin de cycle. Ne pas considérer la fluidité comme acquise.

Contrôle avant compression avec 60 images distinctes en haut à droite, même rendu à un tour d’intervalle aux deux vitesses. Décodage des 360 images et comparaison de la zone en haut à droite avec la source. Chaque pose du premier tour retrouve son propre dessin comme plus proche voisin. Les appuis sur route restent à tester.

Même découpe que ci-dessus, avec Guerrier_raccords_recul à partir de 152 et Guerrier_raccords_transit à partir de 168.

- Cases — 168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,104,105,106,107,108,109,110,111,112,113,114,115,116,117,137,138,139,140,141,142,143,144,145,146,147,148,149,150,152,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167.
- Centres — 186,185,186,186,187,186,187,187,186,186,187,186,186,185,186,186,190,186,185,185,184,183,183,184,184,183,183,183,183,183,182,183,185,183,183,184,185,184,184,185,184,183,184,184,178,178,179,179,179,179,179,179,179,178,179,179,179,178,180,179.
- Bas — 307,306,305,305,305,305,306,306,307,307,307,307,307,307,307,308,303,304,304,303,302,301,301,301,300,300,300,300,300,301,292,291,289,289,291,293,294,296,296,296,296,299,299,299,292,291,291,291,291,291,291,291,292,292,293,292,294,294,294,294.
- Facteurs — 1.98127,1.98475,1.98862,1.98624,1.98446,1.99013,1.98299,1.98336,1.98446,1.98624,1.98862,1.9915,2.00155,2.00504,2.00861,2.00526,2.02921,2.02516,2.02755,2.03632,2.03743,2.04483,2.04445,2.04334,2.05571,2.05328,2.05035,2.04703,2.04348,2.03279,2.12484,2.12909,2.14159,2.13903,2.12157,2.10509,2.09712,2.08253,2.08369,2.08555,2.08805,2.07624,2.07963,2.08325,2.04348,2.05416,2.05749,2.06044,2.07009,2.07192,2.07304,2.07343,2.06582,2.0647,2.05571,2.06044,2.05035,2.04703,2.04348,2.03985.

## Modèle à conserver après le refus de l’essai vectoriel

[Guerrier seul à ×1 puis ×2 sur deux rangées](essais/infanterie_v0326/Guerrier_reference.mp4). La référence est le personnage de gauche de la comparaison refusée, celui de droite dans Guerrier_raccords. Cette vidéo isole la seconde colonne de Guerrier_raccords. Même ordre des 60 dessins, mêmes défauts de raccord.

Le porteur refuse le changement de modèle et le mouvement calculé par parties du corps de f050beda. L’export en sprites fixes ne suffit pas. Reprendre directement les dessins complets de ae3e6ef6, en préservant le visage, les volumes, la main sur le manche, le tranchant et le modelé des bottes. Pour chaque raccord, comparer les deux poses voisines avec le nouvel intervalle dessiné en entier avant de refaire la boucle. Aucun changement dans le jeu.

## Reprise des quatre raccords sur les dessins d’origine

[Comparatif ×1 et ×2](essais/infanterie_v0326/Guerrier_liaisons.mp4) · [Ralenti](essais/infanterie_v0326/Guerrier_liaisons_lent.mp4) · [Passages](essais/infanterie_v0326/Guerrier_liaisons_poses.png) · [Planche transparente](essais/infanterie_v0326/Guerrier_liaisons_atlas.png)

Ancienne version à gauche, essai à droite. Les sept dessins entiers retenus de la [nouvelle feuille](essais/infanterie_v0326/Guerrier_liaisons_source.png) remplacent des poses dans le cycle d’une seconde. Les appuis et le calage ont été repris, en retirant notamment la seconde extension parasite de la jambe claire après le passage arrière. Aucun pivot, fondu ou découpage de membre. La planche de 60 dessins distincts a dix colonnes de 200 × 200, repère (100,184), échelle 0,283. Aucun dessin ne touche le bord au seuil alpha 100.

Sur les rendus agrandis du haut, le pic absolu moyen entre voisins diminue de 16,48 à 14,55 sur 255, le raccord de boucle de 16,48 à 12,4. À ×2 le pic passe de 16,65 à 14,86. Les moyennes augmentent légèrement (6,51 à 6,59 et 8,84 à 8,97). Le passage 32–33 reste visible. Retour de boucle et deux tours à ×2 vérifiés avant compression, 360 images décodées, ordre des 60 poses vérifié au premier tour. Essai hors jeu.

Même découpe des sources que précédemment. La nouvelle feuille commence à 184, retirer 6 px de plus à droite de la case 193 pour exclure le dessin voisin.

- Cases — 186,187,170,171,172,173,174,175,176,177,178,179,180,181,182,189,190,191,105,106,107,108,109,110,111,112,113,114,115,116,117,193,138,139,140,141,142,143,144,145,146,147,148,149,150,151,156,157,158,159,160,161,162,163,164,165,166,167,184,185.
- Centres — 155.64,156,186.64,186.64,187,186,186.36,186.36,186,186,187,186,186,185,186,157,157.41,157.41,184.41,183.41,183.41,185.59,184.59,184.59,184,184,183,183,183,183.64,183.64,158,183,184.36,183,183,184,183.41,184,184,185,184,183.64,184,184.64,184.64,178.36,178.36,177.41,177.41,179,178,179,179,180.59,179.59,180,179,156.64,155.64.
- Bas — 293,295,305,305,305,305,306,306,307,307,307,307,307,307,307,295,295,295,304,304,303,302,301,301,301,300,300,300,300,300,301,294,291,289,289,291,293,294,296,296,296,296,299,299,299,299,291,291,291,291,292,292,293,292,294,294,294,294,294,294.
- Facteurs — 2.12484,2.10612,1.98862,1.98624,1.98446,1.99013,1.98299,1.98336,1.98446,1.98624,1.98862,1.9915,2.00155,2.00504,2.00861,2.12067,2.11649,2.11952,2.02755,2.02934,2.03743,2.0378,2.04445,2.04334,2.04153,2.05328,2.05035,2.04703,2.04348,2.03985,2.02926,2.11372,2.12602,2.13903,2.13711,2.1204,2.10469,2.09752,2.08369,2.08555,2.08805,2.09107,2.07963,2.08325,2.08696,2.09059,2.06469,2.06764,2.07009,2.07192,2.06582,2.0662,2.05865,2.0647,2.05571,2.05328,2.05035,2.04703,2.11699,2.11323.
