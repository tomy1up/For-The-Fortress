# Amélioration héroïque dans la boutique (v0.328)

**Statut.** Trois maquettes de Codex (branche `art/codex`) sont branchées. Le porteur les a acceptées provisoirement pour le prototype le 14 décembre 2026, puis a demandé leur branchement le 19 décembre 2026 :
- « Gains avant achat héroïque » `77960339` (`Visuels_AvantBoost_Exemple_v0324.md`) ;
- « Amélioration héroïque dans le comparatif » `95b85672` (`Visuels_BonusDuo_Exemple_v0324.md`) ;
- « Aperçu des dégâts héroïques » `fb90b233` (`Visuels_GainHero_Exemple_v0324.md`).

**Aucune règle ni valeur de jeu ne change.** L'amélioration donne toujours +30 % de dégâts en Héroïque et en Mythique (`ValleyModel.HEROIC_UPGRADE_BONUS`). Libellés, couleurs et tailles sont ceux des ateliers de Codex : ce sont des réglages et habillages de prototype à confirmer.

## Gains avant l'achat

![Pyromancien, bouton Améliorer survolé](essais/boutique_v0328/Gains_avant_achat.png)

- Au survol ou au focus clavier de « Améliorer », si l'achat est possible, la carte montre « 9 → 11,7 » dans un cadre violet à la place des dégâts par tir.
- La ligne de l'effet fait de même pour les dégâts par voisin, par rebond, de brûlure ou de malédiction. Elle garde la limite de cibles ou les deux échéances.
- Le statut laisse la place à « Héroïque et Mythique · +30 % de dégâts ». Le solde prévu reste affiché en haut.
- La carte revient à ses valeurs dès que l'aperçu cesse, que la page change, que le comparatif s'ouvre ou que l'achat est fait.
- La phrase de l'infobulle du bouton, devenue un doublon, reste disponible pour les aides d'accessibilité. Quand l'amélioration est fermée, l'infobulle dit toujours pourquoi.

## Comparatif

![Deux renforts améliorés, pastille survolée](essais/boutique_v0328/Comparatif.png)

- Une pastille « +30 % » marque chaque unité améliorée : la recrue à droite, et le renfort choisi à gauche quand les deux sont comparés.
- Au survol ou au focus de la pastille, une seule infobulle donne les dégâts avant et après : impact direct, puis voisin, rebond, ou brûlure ou malédiction (deux applications).
- Ces valeurs sont lues dans le combat, au niveau 1 et sans autre bonus. Les multiplicateurs de situation et les explosions à la mort de la cible n'y figurent pas.
- Les chiffres du tableau et les écarts restent de base. La mention « Amélioration acquise » quitte le pied de fiche.

## Code

- **`shop_comparison.gd`** : `heroic_rows` (dégâts avant et après, gardés en mémoire par type), `heroic_frame`, `_heroic_chips`, `_heroic_gain`, `_show_gain`, `_end_gain`.
- **`shop_screen.gd`** : `_show_heroic_gain` et `_clear_heroic_gain`, pilotés par l'aperçu du solde.
- **Choix** : la maquette `95b85672` donnait à la pastille une infobulle de texte ; `fb90b233`, dessinée par-dessus, la remplace par les dégâts. Le texte reste le nom accessible de la pastille.
- **Tests** : nouveau `test_shop_heroic_v328.gd` ; attentes adaptées dans `test_shop_comparison_v325.gd`, `test_shop_v302.gd` et `test_heroic_upgrades.gd` (mention du pied retirée, phrase du bouton passée en description accessible).

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Au tactile, les gains avant achat n'apparaissent pas : ils demandent un survol ou un focus.

## Contrôles

- **régression complète** : 211 suites sur 211, 2 186 952 contrôles Godot, 17 tests Python. Le nouveau `test_shop_heroic_v328.gd` compte 2 189 contrôles ;
- **défauts introduits exprès** : 24 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **ateliers de Codex** rejoués avec le jeu branché : 184 images (80 pour « avantboost », 52 pour « bonusduo », 52 pour « gainhero »), identiques au pixel près à ses maquettes rejouées sur la v0.324 ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.327, 487 sont identiques, 559 ne diffèrent que par le numéro de version et 3 par une image d'animation. Aucune ne montre l'amélioration héroïque : ce sont les ateliers et les tests qui la couvrent ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.
