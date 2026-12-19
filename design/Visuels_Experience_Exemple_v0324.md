# Boutique · progression des vétérans

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Vétéran royal](essais/experience_exemple_v0324/Royal.png)

[Chef de guerre vétéran](essais/experience_exemple_v0324/Chef.png)

## Lecture et intégration proposée

Sur les fiches 40 et 45, indiquer les dégâts au recrutement, après une vague et après six vagues. Le bonus est calculé depuis l’achat. Il augmente de 16 points de pourcentage par vague jusqu’au plafond de 90 %.

Dans chaque bandeau, afficher sept colonnes de 12 px au pas de 16 px à partir de x = 187. Hauteur arrondie de 13 × (1 + bonus). Colorer en doré les étapes atteintes et souligner la colonne correspondant à la ligne. Au survol, donner le nombre de vagues, les dégâts et le bonus de chaque étape. Sur la piste de 105 px graduée de 0 à 80, conserver les dégâts initiaux en corail et prolonger la barre en doré selon le gain.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification des dégâts des deux unités sur dix vagues et du bonus avec une vague d’achat fixée à 4. Parcours des 760 couples de renforts et contrôle des graphiques sur 44 captures. Aucun changement dans le jeu.
