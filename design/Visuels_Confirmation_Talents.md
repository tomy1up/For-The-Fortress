# Confirmation de réinitialisation des talents

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. La confirmation garde le cadre de la fenêtre actuelle. Elle affiche l’emblème de la faction et deux nombres pour les points à placer avant et après. Le nombre de points rendus apparaît sous la flèche. « Gratuit » reste visible près du nom de la faction.

![Confirmation de réinitialisation côté Alliance](essais/reset_talents_v0294/Reset_Alliance.png)

[Voir la version actuelle](essais/reset_talents_v0294/Reset_avant.png) · [Voir la Horde](essais/reset_talents_v0294/Reset_Horde.png) · [Voir les 51 points rendus](essais/reset_talents_v0294/Reset_Plafond.png)

## Pour l’intégration

- Conserver la fenêtre de 650 × 300, les boutons et la vérification de l’aperçu au moment de confirmer. Remplir les champs avec `reset_quote.faction`, `free_before`, `free_after` et `active`. La mention « Gratuit » suit le tarif actuel de 0 PO.
- Dans la zone intérieure de 610 px, afficher l’emblème à 38 px avec les images `alliance_48.png` et `horde_48.png`. Le repère des points reprend `talent_24.png`.
- Les deux cases font 214 × 74 px avec un arrondi de 7 px. À partir du coin de la zone intérieure, les cases commencent en (0, 75) et (396, 75). Le résultat reprend la teinte de la faction `#233e4b` pour l’Alliance et `#49352b` pour la Horde. La flèche et le nombre de points rendus occupent l’espace entre les deux.
- Assombrir l’écran derrière la fenêtre avec `#030906a6` pendant l’ouverture. Mettre le focus initial sur **Annuler**. Garder les boutons accessibles à la souris et au clavier, et conserver le comportement de fermeture de la fenêtre.
- Le texte indique que les talents appris sont retirés, que les PO et l’XP sont conservées et que l’autre faction garde ses talents. Conserver l’invalidation d’un aperçu devenu obsolète et la désactivation du bouton quand aucun talent n’est investi.

## Contrôles

Quatre cas en jeu et neuf captures. Annulation par Entrée ou Espace quand le focus est sur Annuler, confirmation par Espace après déplacement du focus, vérification des PO, de l’XP, du nombre de points et de l’autre faction, refus après changement de l’aperçu, et bouton désactivé sur un arbre vide. Les suites ciblées de progression et des états de talents ont passé 284 contrôles. Maquette sans modification du jeu.
