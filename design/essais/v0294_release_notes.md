# Prototype v0.294 — Prévision allégée

- **Vague à un seul groupe, plusieurs entrées** : la prévision ne répète plus « Entrée 1 · 5 ». Les cartouches de la carte le disent déjà (« 1 │ ×5 »). Le panneau perd 16 px de haut.
- **Concerne** la première vague des 114 missions à plusieurs entrées, en Normal et en Héroïque. Les autres vagues ont plusieurs groupes et gardent leurs étiquettes : elles seules disent quel groupe passe où.
- **Gardés** : l'infobulle du groupe (effectif et horaires par entrée), et le survol du groupe, qui surligne ses routes.

**Aucune règle ni valeur ne change.**

Fiche : `design/Prevision_un_groupe_v0294.md`.

## Contrôles

- Régression complète : 178 suites sur 178, 865 761 contrôles Godot, 17 tests Python. Nouveau test `test_forecast_single_group_v294.gd` (142 903 contrôles) : les 2 000 vagues des 200 missions, dans les deux factions, en Normal et en Héroïque, renforts et rappels compris. Il vérifie les étiquettes, la hauteur des lignes et du panneau, et l'infobulle. Pour les 456 vagues à un seul groupe sur plusieurs entrées, il compare les effectifs des cartouches à ceux du groupe. Il teste aussi le survol. 18 défauts introduits exprès, tous détectés. Trois anciens tests et la vérification du paquet suivent la règle.
- **Combat inchangé** : seul `main.gd` change, de trois lignes d'affichage ; les règles ne sont pas touchées.
- Paquet Windows vérifié : 1 050 cas et 835 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 240 changent, toutes dans le panneau de prévision ; six autres ne diffèrent que par une pose d'animation.
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 identiques aux références.
- Douze écrans rendus à taille de jeu (missions 2, 26 et 124, vagues 1 et 2, deux factions) et regardés.
- Aucun essai en jeu par le porteur à ce stade.
