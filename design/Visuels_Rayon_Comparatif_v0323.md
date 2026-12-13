# Boutique · rayon et rebonds

Maquette du 13 décembre 2026 sur la v0.323. Présentation acceptée provisoirement le 13 décembre 2026.

![Explosion](essais/rayon_comparatif_v0323/Catapulte.png)

[Rebond](essais/rayon_comparatif_v0323/Rebond.png) · [Explosion conditionnelle](essais/rayon_comparatif_v0323/Alchimiste.png)

## Lecture et intégration proposée

Sur la fiche détaillée, conserver la valeur en cases et son écart. Dessiner dans chaque colonne un repère de 100 × 30 px à x = 384 et 684, centré sur la ligne de rayon, y adapté au bandeau de déclenchement. Ignorer la souris. Laisser le tiret seul sans effet secondaire. Masquer les repères en comparaison entre renforts.

- Explosion immédiate ou conditionnelle — ellipse centrée sur la cible, demi-axes de 22 et 8 px par case, trait du centre au bord. Lire radius ou volatile_radius selon le déclenchement.
- Rebond (famille 3) — deux points reliés par une flèche, espacés de 50 px par case de radius. La distance s’applique à chaque saut. Le jeu prend pour origine le dernier ennemi atteint.

Chaque forme garde une échelle commune aux deux colonnes. Contour #78e1dd, fond #285451 et points #fff1bf.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 couples de renforts et 68 repères dessinés pendant les essais. Sur 44 captures, contrôle du diamètre horizontal, de la distance entre les points et de l’absence de repère sans effet. Aucun changement dans le jeu.
