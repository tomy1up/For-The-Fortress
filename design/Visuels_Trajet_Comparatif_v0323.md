# Boutique · trajet de la cible

Maquette du 13 décembre 2026 sur la v0.323. Présentation acceptée provisoirement le 14 décembre 2026.

![Chaman des marais](essais/trajet_comparatif_v0323/Marais.png)

[Mage de givre](essais/trajet_comparatif_v0323/Givre.png)

## Lecture et intégration proposée

Sur les fiches du Mage de givre et du Chaman des marais, compléter le bandeau de ralentissement. Comparer deux parcours de la même cible sensible au ralentissement et sans autre effet. Préciser cette hypothèse au survol. Afficher la durée depuis slow_seconds et la baisse de vitesse depuis SLOW_FACTOR.

Dans le bandeau, départs à x = 463 et 763, y = 17. Tracer une flèche de 105 px à vitesse normale et de 63 px en bleu sous ralentissement. Les deux graduations indiquent les positions après une et deux secondes. La pointe correspond à la troisième seconde. Prolonger la flèche bleue en pointillés jusqu’au repère de vitesse normale. Réserver ce schéma aux fiches détaillées concernées.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification avec distance_at pour trois vitesses initiales après 1, 2 et 3 secondes. Parcours des 760 couples de renforts. Contrôle du tracé et des graduations sur les deux fiches et de leur absence sur les 42 autres captures. Aucun changement dans le jeu.
