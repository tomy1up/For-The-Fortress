# Boutique · amélioration héroïque dans le comparatif

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Un renfort amélioré](essais/bonusduo_exemple_v0324/Un.png)

![Deux renforts améliorés](essais/bonusduo_exemple_v0324/Deux.png)

[Fiche du Grenadier](essais/bonusduo_exemple_v0324/Fiche.png)

## Intégration proposée

Interroger heroic_upgraded pour chaque renfort de la faction. En fiche détaillée, seule la recrue de droite est éligible. En comparaison directe, vérifier les deux colonnes indépendamment. Retirer la mention générique du pied de fiche et conserver le statut de déblocage.

Placer une pastille de 76 × 28 px à y 69, x 528 ou 828. Fond 392d4c, bord 9873b9, coins de 6 px. Afficher heroique_16 et le pourcentage issu de HEROIC_UPGRADE_BONUS. L’infobulle rappelle le nom de la recrue et précise que le gain de dégâts concerne les difficultés Héroïque et Mythique. Garder les chiffres de base dans le tableau et les écarts. Réinitialiser les deux colonnes en changeant de fiche.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 comparaisons ordonnées, avec zéro, une ou deux améliorations selon les profils en mémoire. Contrôle de la coche et de la pastille sur 52 captures dont les 40 fiches de renfort choisi. Aucun changement dans le jeu.
