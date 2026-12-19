# Boutique · or de combat

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/butin_boutique_v0322/Comparatif.png)

[Marchand mercenaire](essais/butin_boutique_v0322/Marchand.png) · [Pillard gobelin](essais/butin_boutique_v0322/Pillard.png)

## Lecture

Le coffre identifie le butin. La cible rapporte 120 % d’or de combat supplémentaire si elle est éliminée dans les 4 s qui suivent le tir, quel que soit le défenseur qui l’achève. Au niveau 1 sans bonus, une récompense de 5 or passe ainsi à 11 or. Le jeu arrondit le gain à l’entier. Le prix de déblocage en PO reste sur sa propre ligne.

## Intégration proposée

Pour les types 36 et 41, lire loot_bonus et loot_seconds dans les statistiques de la recrue. Afficher « Gain normal » pour les deux unités de base. Réutiliser la disposition de la cible marquée avec un bandeau de 912 × 48 px sur fond #393322, le pictogramme butin_24.png et le bonus en #ffce65. Ajouter 56 px à la hauteur du panneau et le recentrer.

## Contrôles

Atelier isolé en 1280 × 800. Seules les deux fenêtres prévues changent sur 40 paires de captures. Vérification du bonus et du délai entre catalogue et modèle, du focus clavier et du profil en mémoire. Aucun changement dans le jeu.
