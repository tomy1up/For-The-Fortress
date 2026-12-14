# Prototype v0.325 — Comparatif de la boutique : écarts chiffrés, lignes d'effets, pied d'état, navigation, renfort choisi, jauges et cibles

- **Écarts chiffrés** : chaque ligne donne l'écart signé dans un cadre vert ou rouge (« +55 or », « −1,5 s ») à la place de la pastille + ou −.
- **Jauges** : barres de prix (un pixel par pièce d'or) et de dégâts directs (échelle de 0 à 80), portée en sept cases, un trait par tir sur 6 secondes, une silhouette par ennemi touché en plus de la cible.
- **Lignes d'effets** : cible blessée, profils d'ennemis, trois étapes du trajet, bonus des vétérans, explosion à la mort de la cible, dégâts sur la durée, ralentissement, marque, butin et aura ont chacun leur ligne ou leur bandeau chiffré.
- **Pied d'état** : prix du déblocage, jauges des missions et des PO manquantes, « Achat possible » avec le solde après achat, ou recrue débloquée, choisie, améliorée.
- **Navigation** : boutons à portrait sur le voile et flèches du clavier pour passer à la recrue voisine, y compris d'une page à l'autre ; rang dans la faction en haut à droite ; Échap revient sur la page de la dernière fiche.
- **Renfort choisi** : « Comparer à mon renfort » oppose la recrue consultée au renfort retenu pour les missions, avec rôles et familles de talents.

**Aucune règle ni valeur de jeu ne change.** Les quatre recrues du trajet disent désormais « en début / en fin de trajet » au lieu de « premier / dernier tiers » : le multiplicateur change en réalité à 35 % et 65 % du chemin. Les statistiques de carte du Prêtre guerrier et de l'Ancien des tribus donnent maintenant le rayon d'aura du combat, 4,2 cases. Aucun code ne lisait l'ancienne valeur de 3,6.

Maquettes de Codex acceptées provisoirement pour le prototype par le porteur le 13 décembre 2026 : `2819948b`, `037f20fc`, `5c089aa0`, `40caea29`, `7f2e3255`, `7c7c451b`, `96f1b674`, `33fb98b3`, `8407d943`, `76cbbc7d`, `fdb3c29f`, `e3f6eea0`, `3212e59b`, `efb656e1`, `70a7baf2`, `73dcb7cb`, `46a0a650`, `7092ca61`, `18c47560`. Ces dix-neuf maquettes forment les deux derniers lots annoncés de la boutique. Fiche : `design/Boutique_comparatif_v0325.md`.

## Contrôles

- **Régression complète** : 210 suites sur 210, 2 182 617 contrôles Godot, 17 tests Python. Le nouveau `test_shop_comparison_v325.gd` compte 15 921 contrôles. Il compare aussi chaque statistique du catalogue à celle du combat ;
- **défauts introduits exprès** : 86, tous détectés. Deux ont d'abord échappé au test : les flèches consommées hors du comparatif, et le retour de « tiers » dans les descriptions. Deux contrôles ont été ajoutés pour eux : de vrais événements clavier envoyés au jeu, et la lecture des descriptions du trajet ;
- **atelier de Codex** « cibles-comparatif-323 », rejoué avec le jeu branché en vérification seule : toutes ses assertions passent (760 couples de renforts, 844 fiches). Les 44 images sont identiques au pixel près à sa maquette rejouée sur la v0.324, avec l'échelle des dégâts à 80. Ce rejeu a révélé la libération du bouton de bascule pendant son propre signal, corrigée ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. La vérification attend désormais « N max. » dans le comparatif. Sur 1 049 captures comparées à la v0.324 :
  - 483 sont identiques et 558 ne diffèrent que par le numéro de version ;
  - 4 changent dans les comparatifs de la boutique ;
  - 4 changent par une image d'animation (gobelin de la prévision, souveraine blessée) ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Libellés, couleurs et tailles sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
- Trois maquettes de la boutique ont l'accord provisoire du porteur sans être encore branchées : « Rayon et rebonds », « Dégâts secondaires » et « Dégâts sur la durée » du comparatif. Deux attendent son avis : « Trajet de la cible » et « Aperçu de l'amélioration héroïque ».
