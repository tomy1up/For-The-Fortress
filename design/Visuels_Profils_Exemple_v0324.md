# Boutique · types d’ennemis

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Arbalète lourde](essais/profils_exemple_v0324/Arbalete.png)

[Fronde](essais/profils_exemple_v0324/Fronde.png) · [Lanceur de masse](essais/profils_exemple_v0324/Masse.png) · [Sarbacane](essais/profils_exemple_v0324/Sarbacane.png)

## Lecture et intégration proposée

Dans chaque ligne de dégâts conditionnels, afficher les portraits de la catégorie depuis HEAVY_ENEMY_TYPES, SMALL_ENEMY_TYPES ou FAST_ENEMY_TYPES. Employer Portraits.enemy avec la faction qui défend. Nom au survol via EnemyCatalogue.for_profile. Dans le bandeau, titre à x = 10 puis portraits sans cadre de 28 × 30 px à x = 93 et y = 3, pas de 30 px. Sept portraits maximum dans la disposition actuelle.

Types 24 et 28, lourds puis petits. Types 25 et 29, rapides puis lourds. Afficher la variation signée du tir de la recrue par rapport à ses dégâts ordinaires, calculée depuis le multiplicateur. Le badge à droite reste l’écart entre unités face à la même cible.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification des quatre fiches à taille native, des multiplicateurs sur 19 profils par fiche et du chargement des portraits. Parcours des 760 couples de renforts et contrôle des rangées sur 44 captures. Aucun changement dans le jeu.
