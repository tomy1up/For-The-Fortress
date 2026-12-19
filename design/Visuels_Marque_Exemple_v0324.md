# Boutique · tir allié sur une cible marquée

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Éclaireur-observateur](essais/marque_exemple_v0324/Observateur.png)

[Totem de guerre](essais/marque_exemple_v0324/Totem.png)

## Lecture et intégration proposée

Sur les fiches détaillées des types 31 et 34, illustrer le bandeau de marquage avec le même allié dans les deux colonnes. Prendre l’Arbalétrier nain ou le Sapeur gobelin selon la faction. Le portrait identifie un exemple au niveau 1 sans bonus. Au survol, préciser son nom et l’exclusion des défenseurs qui posent une marque.

Comparer le tir direct sur une cible ordinaire avant et pendant la marque. Lire mark_bonus et mark_seconds. Sur la piste de 105 px graduée de 0 à 80, conserver les dégâts de base en corail et ajouter en violet #df98fb la différence entre les largeurs arrondies. Ici, 24 puis 37,2 donnent 32 puis 49 px. Exclure les dégâts sur les voisins du Sapeur.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification avec damage_for du tir allié, de l’exclusion du marqueur et de la fin de l’effet à 4 s. Parcours des 760 couples de renforts. Contrôle du segment violet sur les deux fiches et de son absence sur les 42 autres captures. Aucun changement dans le jeu.
