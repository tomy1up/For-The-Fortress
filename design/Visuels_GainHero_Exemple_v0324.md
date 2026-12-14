# Boutique · aperçu des dégâts héroïques

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Tireur](essais/gainhero_exemple_v0324/Tireur.png)

![Grenadier](essais/gainhero_exemple_v0324/Grenadier.png)

[Brûleur](essais/gainhero_exemple_v0324/Bruleur.png)

## Intégration proposée

Au survol ou au focus clavier de la pastille héroïque, montrer une seule infobulle alignée avec sa colonne. Garder les chiffres de base dans le comparatif. Placer la bulle de 302 px à x 302 ou 626 dans le repère du panneau, 8 px au-dessus, avec 6 px de marge minimale en haut de l’écran. Fermer au changement de fiche ou à la perte du survol et du focus.

Présenter les valeurs de niveau 1 sans autre bonus, avant et après amélioration. Afficher l’impact direct, puis selon les cas les dégâts par voisin, par rebond ou par application de brûlure ou de malédiction (deux applications). Exclure les multiplicateurs de situation et les explosions conditionnelles de volatilité.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification des valeurs via purchase_preview_stats sur les 40 unités dans les trois difficultés. Parcours des 760 comparaisons ordonnées. Contrôle du placement et de la présence sur 52 captures. Survol simulé par signaux et prise de focus par grab_focus. Aucun changement dans le jeu.
