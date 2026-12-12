# Boutique · vitesse de la cible

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/ralenti_boutique_v0322/Comparatif.png)

[Mage de givre](essais/ralenti_boutique_v0322/Givre.png) · [Chaman des marais](essais/ralenti_boutique_v0322/Chaman.png)

## Lecture

Le Mage de givre (30) et le Chaman des marais (33) réduisent la vitesse de la cible de 40 % pendant 3 s. Leur homologue de base laisse sa vitesse inchangée. La ligne suit les dégâts sur la durée quand ils existent. Les valeurs correspondent à un tir au niveau 1 sur une cible sensible, sans talents, bonus ni synergies.

## Intégration proposée

Déduire la réduction de Model.SLOW_FACTOR et lire slow_seconds dans la fiche de la recrue. Un nouveau tir prolonge l’effet sans cumuler les réductions. Le champion Insensible reste immunisé.

Agrandir le panneau de 42 px et le recentrer. Décaler la note et les commandes suivantes de 42 px. Placer le bandeau de 912 × 35 px à x = 14, 6 px au-dessus de l’ancienne position de la note. Fond #193739, rayon 4 px. Pictogramme ralentissement_24.png en (6, 5), textes de 16 px aux abscisses 34, 310 et 610. Valeur en #9ee3ed.

## Contrôles

Maquette isolée à 1280 × 800. Sur les 40 paires de captures, seules les deux fenêtres concernées changent. Vérification des valeurs du modèle, du bas de fenêtre et du focus clavier. Régression ciblée de la version de référence réussie avec 2 564 contrôles Godot et 17 tests Python. Aucun changement dans le jeu.
