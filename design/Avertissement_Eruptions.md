# Avertissement des Éruptions — proposition du 11 novembre 2026

Sur le Cratère Fumant, trois coins chauds signalent l’emplacement dès le début de l’avertissement. Des fissures se prolongent entre les coins et des braises montent bas autour des bottes. La lueur augmente à l’approche de l’éruption. La pose et l’arme du défenseur restent lisibles. C’est une proposition à essayer avant de choisir l’habillage final entre lave et cendres.

![Maquette de l’avertissement sous l’archer en E3](essais/avertissement_eruptions/Plateau_avertissement_E3.png)

La planche [Avertissement_fissures.png](essais/avertissement_eruptions/Avertissement_fissures.png) contient 24 images transparentes de 80 × 60 px, en bande horizontale de 1 920 × 60 px. Ancre à `(40, 40)` sur le centre de l’emplacement. Les 24 images sont distinctes et leurs marges restent transparentes. La maquette a été examinée sur les six emplacements du Cratère Fumant avec la silhouette de l’archer. La vidéo est un montage sur capture du plateau, à ×1 puis ×2. [Contrôle des six emplacements](essais/avertissement_eruptions/Controle_six_emplacements.png) · [Vidéo](essais/avertissement_eruptions/Avertissement_x1_x2.mp4)

Pour le branchement par Claude Code, utiliser la planche uniquement lorsque `eruption_status().state == "warning"`, au sol avant le dessin des unités. Lire la progression de l’avertissement avec `1 - remaining / warning_duration`, bornée entre 0 et 1. À 3 secondes de jeu, cela donne 8 poses/s à ×1 et 16 poses/s à ×2. Retirer la planche au passage à `active` pour laisser la place à la désactivation. Ce rendu reprend l’emplacement et le temps déjà fournis par l’affixe. L’essai à faire en jeu porte sur la transition vers les cendres, la lisibilité avec les deux factions, les vitesses de combat et la pause.

La planche est livrée hors ressources d’exécution. Le branchement, l’essai en jeu et l’habillage commun de la désactivation sont à faire séparément.

**Retour du porteur, 11 novembre 2026** — la maquette lui paraît « plutôt propre ». Ce retour porte sur l’aperçu des fissures et des braises. Le rendu et sa transition vers la désactivation seront à juger en jeu.

## Désactivation par les cendres

Proposition sur les sources de la v0.180, le 12 novembre 2026. Le bord de la case s’allume plus nettement pendant l’annonce, même si les fissures sont sous les bottes. À l’éruption, le sol s’assombrit et deux volutes de cendres montent autour des pieds. L’arme et le visage restent dégagés. Les cendres se dissipent vers la fin de l’état, puis le plateau retrouve son rendu normal.

`effect.eruption/disabled` utilise 60 images de 80 × 60 px sur 5 s en mode `event`. L’ancre reste en (40, 40). La planche est dessinée au-dessus du bas de l’unité pour éviter que l’effet soit couvert. L’âge est calculé avec le temps de combat à partir de `duration - remaining`. L’avertissement conserve son mode `progress` et son dessin sous l’unité.

Contrôle en situation de combat sur la mission 71, avec les six emplacements, les trois défenseurs de base par faction et les vitesses ×1 et ×2, soit 24 passages. L’essai charge une vue isolée qui dessine la planche de cendres pendant l’état `active`. L’avertissement, la désactivation puis sa fin sont vérifiés contre l’état du jeu. La vérification du rendu compare aussi l’état du combat avant et après chaque capture. Le validateur signale zéro problème et les trois suites ciblées passent (4 173 contrôles Godot, 17 tests Python).

La v0.182 affiche la planche pendant l’état `active`. Le rendu intégré a été contrôlé sur la mission 71, dans les deux factions, sur E1–E6 à ×1 et ×2 (24 passages).

- [Les quatre étapes à ×2](essais/eruption_cendres/Eruptions_etapes_x2.jpg)
- [Sapeur gobelin en combat, ×1](essais/eruption_cendres/Eruption_en_combat.gif)

## Bandeau d’alerte sans numéro d’emplacement

Cet essai avec le nom du défenseur a été remplacé le 1er décembre 2026 par le repère sur l’unité.

Proposition sur copie v0.287. Le bandeau peut indiquer « Éruption dans 1 s · Arbalétrier nain » puis « Éruption · 4 s d’arrêt · Arbalétrier nain ». Le repère au sol et les chevrons déjà essayés identifient le socle pendant l’annonce, puis les cendres marquent ce même défenseur. Sur une carte avec deux exemplaires de la même unité, le nom indique le type et le repère au sol indique l’exemplaire.

![Bandeau et socles dans les deux factions et en rappel héroïque](essais/bandeau_eruptions_v0287/Alerte_par_nom.png)

[Mission 77 à taille de jeu](essais/bandeau_eruptions_v0287/Mission_77_taille_native.png).

Utiliser le nom de la fiche du défenseur à l’emplacement reçu par l’alerte. Mesurer la chaîne complète avec le préfixe du rappel, la police du bandeau et la largeur disponible de 382 px. Si elle dépasse, substituer « défenseur signalé » au nom. Conserver le pictogramme, le compteur, les couleurs du bandeau et la règle de priorité des affixes.

60 captures en vague 4 des missions 77 et 80 en Normal et 101 en Héroïque, dans les deux factions, avec deux exemplaires de la même unité. Les instants, la cible et la priorité des bandeaux concordent entre l’actuel et la maquette. Les 672 mesures couvrent 48 noms, les deux phases, les durées affichées et le rappel. 19 libellés nécessitent le texte de repli. Trois suites ciblées ont donné 28 808 contrôles réussis avec la maquette désactivée. Le contrôle de largeur et les captures vérifient la proposition activée. L’intégration et l’export restent à faire après validation.

## Repère sur le défenseur et bandeau allégé

Maquette sur copie v0.287, le 1er décembre 2026. Le bandeau affiche « Éruption dans 1 s » pendant l’annonce puis « Éruption · 4 s d’arrêt » pendant la désactivation. Le préfixe « Rappel · » reste visible en Héroïque. Le pictogramme au-dessus du défenseur indique quel exemplaire est concerné, y compris au milieu d’unités identiques.

![Comparatif en combat dans les deux factions](essais/icone_eruptions_v0287/Alerte_sur_unite.png)

[Mission 77 à taille de jeu](essais/icone_eruptions_v0287/Mission_77_taille_native.png) · [Rappel héroïque à taille de jeu](essais/icone_eruptions_v0287/Rappel_heroique_taille_native.png).

Réutiliser le pictogramme Éruptions de chaque phase, en 18 px dans un médaillon de 22 px, avec une petite pointe orientée vers le défenseur. Bordure orange pendant l’annonce et rouge pendant l’arrêt. Centrer le médaillon 14 px au-dessus du haut de la pose fixe pour stabiliser sa hauteur. Utiliser la profondeur du point d’appui du défenseur et dessiner le médaillon après son sprite et ses cendres dans la même file. Conserver l’effet au sol et les cendres existants. Retirer le médaillon à la fin de l’arrêt.

Les 60 captures de combat couvrent les missions 77 et 80 en Normal et 101 en Héroïque dans les deux factions. Entre les deux rendus, les temps, les cibles et la priorité du bandeau concordent. Les trois suites ciblées totalisent 28 808 contrôles réussis avec la maquette désactivée. Le contrôle par capture couvre l’état de la proposition, son texte et sa largeur. Le porteur a accepté le repère sur l’unité pour le prototype le 1er décembre 2026. Le branchement de ce repère reste à faire.
