# Boutique · aura de soutien

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/aura_boutique_v0322/Comparatif.png)

[Prêtre guerrier](essais/aura_boutique_v0322/Pretre.png) · [Ancien des tribus](essais/aura_boutique_v0322/Ancien.png)

## Lecture

Le Prêtre guerrier et l’Ancien des tribus augmentent les dégâts des autres défenseurs de 40 % dans un rayon de 4,2 cases. La ligne « Portée » conserve les 3,5 cases de leur propre attaque.

## Intégration proposée

Pour les types 32 et 35, lire aura_bonus et aura_radius dans Model.ROSTER. Les statistiques de shop_catalogue.gd conservent 3,6 cases malgré un texte à jour. Préserver la compatibilité des relectures antérieures à la v0.222.

Reprendre la disposition du butin avec un bandeau de 912 × 48 px sur fond #1b4037, le pictogramme soutien_24.png et le bonus en #8ff2c5. Ajouter 56 px à la hauteur du panneau et le recentrer.

## Contrôles

Atelier isolé en 1280 × 800. Seules les deux fenêtres prévues changent sur 40 paires de captures. Focus clavier et profil en mémoire conservés. Dans le modèle de chaque faction au Gué, le porteur ne reçoit aucun bonus de sa propre aura. En déplaçant le voisin pour tester la limite, guardian_aura renvoie 0,4 à 4,19 et 4,2 cases, puis 0 à 4,21. Aucun changement dans le jeu.
