# Boutique · gain de pillage

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Marchand mercenaire](essais/butin_exemple_v0324/Marchand.png)

[Pillard gobelin](essais/butin_exemple_v0324/Pillard.png)

## Lecture et intégration proposée

Sur les fiches détaillées des types 36 et 41, comparer le gain normal et le gain sous pillage pour une même cible fictive qui rapporte 5 or de combat, sans autre modificateur. Garder la mention « exemple ». La cible doit être éliminée dans les 4 secondes qui suivent le dernier tir appliquant le pillage. Lire loot_seconds et loot_bonus dans le profil. Le bonus actuel de 120 % donne 11 or après arrondi.

Dans le bandeau, une icône or_16 par pièce à partir de x = 368 et 668, y = 26, pas de 18 px. Après les cinq premières pièces, ajouter 6 px et un trait vertical pour isoler le supplément. Garder les montants numériques. Ignorer la souris.

## Contrôles

Atelier Godot isolé en 1280 × 800. Pour chaque profil, vérification du gain via _settle_enemy à 0 s, 4 s et 4,01 s sans renouvellement. Gains de 11, 11 puis 5 or. Parcours des 760 couples de renforts. Contrôle du nombre de pictogrammes sur les deux fiches et de l’absence du séparateur sur les 42 autres captures. Aucun changement dans le jeu.
