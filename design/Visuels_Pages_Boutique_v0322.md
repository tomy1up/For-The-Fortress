# Boutique · accès direct aux pages

Maquette du 13 décembre 2026 sur la v0.322. Navigation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/pages_boutique_v0322/Comparaison.png)

[Voir la cinquième page de l’Alliance](essais/pages_boutique_v0322/Boutique.png)

Chaque paire ouvre la page de ses deux recrues. La page affichée se soulève de 5 px et prend un filet doré. Les flèches gardent la navigation séquentielle. L’infobulle indique le numéro de page et les deux noms.

## Intégration proposée

Dans shop_screen.gd, construire les paires dans l’ordre de all_cards, avec la taille de page existante. Boutons de 77 × 48 à x 236 au pas de 81, y 739 ou 734 pour la page active. Portraits sans cadre de 36 × 42 à (2, 3) et (39, 3). Fond actif 3b3925, filet ffda7e sur 2 px. Distinguer le focus clavier de la page active. Garder les noms accessibles et la position dans le catalogue. Actions latérales à x 32, 188, 1050 et 1098, largeurs 148, 40, 40 et 150. Conserver le sens du retrait de la quatrième recrue dans l’infobulle de « Sans renfort ».

Actualiser le repère à chaque changement de page. Neutraliser les raccourcis et le focus des paires sous le comparatif. Ouvrir une page ne sélectionne et n’achète rien.

## Contrôles

Atelier Godot 1280 × 800. Activation clavier simulée des vingt paires après mise au focus, vérification des cartes, des limites, des portraits et du profil inchangé. Vérification des flèches et du refus de navigation sous le comparatif. Six paires de captures sur les pages 1, 5 et 10 des deux factions, différences limitées au pied de page. Sur le jeu actuel les suites test_shop_interface, test_shop_pick et test_shop_v302 passent avec 7 039 contrôles Godot et 17 tests Python. Parcours de tabulation et clics souris à contrôler après intégration.
