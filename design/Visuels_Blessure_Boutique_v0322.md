# Boutique · dégâts sur cible blessée

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/blessure_boutique_v0322/Comparatif.png)

[Archer double](essais/blessure_boutique_v0322/Archer.png) · [Lanceur double troll](essais/blessure_boutique_v0322/Troll.png)

## Lecture

Le pourcentage entre parenthèses mesure le bonus par rapport au tir de la même recrue sur une cible intacte. La pastille à droite compare les deux défenseurs sur la même cible. Le troll passe ainsi de 6,2 à 11,47 dégâts par tir, soit encore 4,53 de moins que les 16 du lanceur de haches.

## Intégration proposée

Pour les types 23 et 27, dédoubler la ligne des dégâts directs. Calculer chaque colonne avec Model.target_multiplier avant de calculer les écarts. Conserver la précision des dégâts et arrondir les PV dans les écrans qui en affichent. Ajouter 42 px à la hauteur du panneau, le recentrer et décaler les lignes suivantes avec leurs icônes et leurs écarts. Rétablir les positions à chaque changement de fiche. Bandeau de 912 × 36 px sur fond #402e29, pictogramme degats_24.png.

## Contrôles

Atelier isolé en 1280 × 800. Seules les deux fenêtres prévues changent sur 40 paires de captures. Focus clavier et profil en mémoire conservés. Sur une cible de 100 PV maximum, vérification à 100, 99, 50 et 1 PV pour chaque paire. Les dégâts passent de 6,5 à 12,35 pour l’Archer double et de 6,2 à 11,47 pour le Lanceur double troll. Aucun changement dans le jeu.
