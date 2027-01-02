# Prototype v0.358 — La boutique montre ce qu'une recrue ajoute à l'armée

**Dans les deux factions : une ligne « Défenseurs du même arbre »**
- Le jeu limite chaque type de défenseur à deux exemplaires. Une recrue de la boutique compte à part : elle permet d'aligner quatre défenseurs qui profitent du même arbre de talents, au lieu de deux.
- **Sur la carte de la recrue** : deux portraits de l'unité de base, un « + », deux portraits dorés de la recrue, puis « 2 max. de chaque ». Cette ligne remplace « Talents partagés avec ».
- **Dans « Comparer les chiffres »** : une dernière ligne indique 2 max. sans la recrue, 4 max. avec elle, et « +2 » en vert. Elle remplace la phrase sur les talents communs.
- La comparaison entre deux recrues ne change pas : chacune ajoute deux défenseurs.

**Aucune règle ni valeur de jeu ne change.** La progression est conservée.

Décision du porteur du 2 janvier 2027 (« Oui, intègre », sur maquette). Fiche : `design/Boutique_meme_arbre.md`.

## Contrôles

- **Règle affichée** : pour chacune des quarante recrues, un test achète en combat les quatre défenseurs annoncés et vérifie que le jeu refuse le suivant.
- **Défauts volontaires** : quatorze erreurs introduites exprès, quatorze détectées par les tests.
- **Regardé dans le jeu** : cartes et comparaison dans les deux factions, pour une recrue à acheter, débloquée, choisie et améliorée ; comparaison entre deux recrues.
- **Régression** : 219 suites sur 219, 2 280 290 contrôles, 22 tests Python.
- **Captures de référence** : 281 comparées, aucun écart.
- **Paquet** : 1 050 cas réussis sur 1 050 ; 1 302 sources conformes au projet. Un cas (mission 129, Horde) a été relancé une fois, Windows ayant fait échouer son démarrage avant la première ligne du jeu. Face à la v0.356, numéro de version mis à part, 14 captures sur 1 049 changent : huit écrans de la boutique, et six pour une image d'animation.

## Limites

- La ligne dit combien de défenseurs on peut aligner, pas que l'or ou les emplacements suffiront pour les quatre.
- L'intérêt d'une recrue de la même famille n'a été mesuré que pour la Fureur de guerre. Pour les autres arbres, la ligne énonce seulement la règle.
