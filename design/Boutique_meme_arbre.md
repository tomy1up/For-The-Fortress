# Boutique : « Défenseurs du même arbre »

**Décision du porteur, 2 janvier 2027** (« Oui, intègre », sur maquette) : la boutique montre ce qu'une recrue apporte à l'armée. Le jeu limite chaque type à deux exemplaires ; la recrue compte à part, donc quatre défenseurs peuvent profiter du même arbre de talents.

![La ligne dans la comparaison et sur la carte](essais/boutique_meme_arbre.png)

## Pourquoi

Depuis la v0.356, onze recrues de la Fureur de guerre sont plus faibles et plus chères que le Lanceur de haches gratuit dans « Comparer les chiffres ». Leur intérêt est de s'ajouter aux deux Lanceurs, et rien ne le disait ([mesure](Boutique_Fureur_apres_v0353.md)).

## À l'écran

- **Carte** : deux portraits de l'unité de base, « + », deux portraits dorés de la recrue, « 2 max. de chaque ». Cette ligne remplace « Talents partagés avec » et le nom de l'unité de base, qui reste écrit dans la comparaison. La phrase « Talents communs : … » reste lue par les aides d'accessibilité.
- **Comparaison** : dernière ligne du tableau, 2 max. sans la recrue, 4 max. avec elle, « +2 » en vert. Elle remplace la phrase « Les talents de cette famille s'appliquent aux deux unités ». Le panneau gagne 24 px.
- **Comparaison entre deux recrues** : inchangée. Chacune ajoute deux défenseurs, la ligne montrerait donc « 4 » des deux côtés ; cet écran indique déjà l'arbre de chacune.

## Dans le code

- `ValleyModel.MAX_COPIES` (2) porte la limite, lue par l'achat, le combat et la boutique. La règle ne change pas.
- `ShopComparison._same_tree`, `copy_frame` et `SAME_TREE` ; `ShopScreen._build_identity` et `_show_identity`.
- Tests : `test_shop_comparison_v325.gd` (pour chaque recrue, achète dans le combat les exemplaires annoncés et se voit refuser le suivant) et `test_shop_cards_v330.gd`. Défauts volontaires : `C:/Projet/.tools/copieprof/mutation_meme_arbre.py`.

## Limites

- La ligne dit combien de défenseurs on peut aligner, pas que l'or ou les emplacements suffiront pour les quatre.
- L'intérêt d'une recrue de la même famille n'a été mesuré que pour la Fureur de guerre. Pour les autres arbres, la ligne énonce seulement la règle.
- Couleurs et place dans l'écran : habillage posé par Claude Code, que Codex peut reprendre.
