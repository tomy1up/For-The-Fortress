# Fiche de combat des Vétérans

Proposition en copie v0.275. Quand le joueur sélectionne le Vétéran royal ou le Chef de guerre vétéran, la fiche affiche la contribution des vagues tenues. Exemple à la vague 3 avec un achat à la vague 1. Le total de dégâts affiché est 16,32 pour le Vétéran royal dans l’essai, dont un bonus de +32 % lié aux vagues tenues. Les textes du total et de l’aperçu d’amélioration suivent le moteur.

[Repère à taille de jeu dans les deux factions](essais/veterans_fiche_v0275/Veterans_bonus_fiche.png)

## Branchement proposé

Placer l’encart en (620, 96) dans le panneau de l’unité, taille 282 × 40 px. Il occupe la place libre à droite de Vendre et Niveau suivant, dans les deux modes de consultation. Fond `#1e332b`, contour `#4d6250`, police 13 px, texte du bonus aligné à droite. Les six traits de 40 × 4 px commencent en (11, 27) dans l’encart avec un pas de 44 px. L’encart et ses enfants laissent passer les clics.

Afficher l’encart si l’emplacement sélectionné est occupé par le type 40 ou 45. Lire `model.pivot_bonus(defender)` pour le pourcentage. Utiliser la valeur par vague de l’unité pour le nombre de traits et remplir le sixième au plafond de 90 %. La remise à zéro après revente et rachat découle de la règle du modèle.

## Vérification

32 captures comparées à la v0.275 dans une copie du projet, missions 183 Alliance et 188 Horde. Le montage utilise des vagues enchaînées par le moteur avec une forteresse d’essai renforcée. Après achat à la vague 1, la fiche indique +0 %, +32 % à la vague 3, +80 % à la vague 6, puis +90 % aux vagues 7 et 8. Le Vétéran royal revendu et racheté à la vague 4 revient à +0 %, puis atteint +16 % à la vague 5. Les dégâts et le contenu de la fiche concordent entre les versions comparées. Les pixels modifiés sont ceux de l’encart et le cas témoin sur une autre unité donne la même fiche. Les suites des Vétérans et des effets de boutique passent (644 contrôles). Le porteur valide la jauge pour le prototype le 30 novembre 2026 (24d517d2).
