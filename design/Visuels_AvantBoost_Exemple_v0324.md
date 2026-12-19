# Boutique · gains avant achat héroïque

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Pyromancien](essais/avantboost_exemple_v0324/Pyromancien.png)

![Hache en chaîne](essais/avantboost_exemple_v0324/Rebonds.png)

[Grenadier](essais/avantboost_exemple_v0324/Grenadier.png)

## Intégration proposée

Réutiliser previewed_card et la mise à jour du solde. Pour une recrue possédée dont l’amélioration est disponible, au survol ou au focus clavier du bouton Améliorer, remplacer temporairement la valeur de dégâts par le passage de la valeur initiale à la valeur améliorée. Garder la taille de la tuile. Fond 392d4c, bord 9873b9, chiffres f6e5ff.

Sur la ligne secondaire, garder la limite de cibles ou les deux échéances de brûlure ou malédiction. Utiliser les mêmes valeurs de niveau 1 que dans [l’infobulle](Visuels_GainHero_Exemple_v0324.md). Remplacer temporairement le statut par le pictogramme héroïque et les difficultés concernées avec le pourcentage. Éviter la répétition de l’infobulle générique en conservant le texte accessible. Restaurer la carte dès que le solde prévisionnel disparaît ou change de recrue.

## Contrôles

Atelier Godot isolé en 1280 × 800 avec profils en mémoire. Pour les 40 recrues, valeurs vérifiées dans les trois difficultés et solde vérifié après déduction du prix. Comparaison pixel par pixel des cartes et du solde sur 80 captures, entre signaux de survol simulés et focus clavier. Profil inchangé après consultation. Vérification du bouton déjà amélioré sur la première recrue de chaque faction. Aucun changement dans le jeu.
