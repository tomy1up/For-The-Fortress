# Boutique · dégâts selon la progression de la cible

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/trajet_boutique_v0322/Comparatif.png)

[Piégeur nain](essais/trajet_boutique_v0322/Piegeur.png) · [Balliste royale](essais/trajet_boutique_v0322/Royale.png) · [Poseur de mines](essais/trajet_boutique_v0322/Mines.png) · [Baliste de guerre](essais/trajet_boutique_v0322/Guerre.png)

## Lecture

Le segment doré suit la progression de la cible sur son propre chemin. Les valeurs sont les dégâts directs par tir, au niveau 1 sans bonus. Le Piégeur et le Poseur de mines passent de 39,6 à 22 puis 8,8. Les deux balistes passent de 14,4 à 36 puis 64,8.

## Intégration proposée

Remplacer la ligne de dégâts directs par trois lignes dans l’ordre du trajet. Lire entrance_mult et exit_mult dans le modèle. Le multiplicateur reste à 1 de 35 % à 65 % inclus. Le catalogue emploie « tiers » par approximation. Préférer « en début de trajet » et « en fin de trajet » dans les descriptions.

Ajouter 84 px à la hauteur du panneau et le recentrer. Prévoir neuf lignes pour la Horde. Tracer les trois segments de 28, 24 et 28 px avec 2 px d’espace. Épaissir le segment actif de 4 à 10 px. Séparer chaque bandeau de la pastille d’écart entre les deux recrues.

## Contrôles

Atelier isolé en 1280 × 800. Seules les quatre fenêtres prévues changent sur 40 paires de captures. Focus clavier et profil en mémoire conservés. Comparaison des deux colonnes via progress_multiplier sur une longueur de référence de 100 aux positions 0, 34,99, 35, 35,01, 50, 64,99, 65, 65,01 et 100. Aucun changement dans le jeu.
