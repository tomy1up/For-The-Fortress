# Prototype v0.327 — Comparatif de la boutique : exemples chiffrés, rôles et déblocage

- **Exemples des effets** : la marque et l'aura montrent un tir allié avant et après, le butin compte ses pièces d'or, la cible blessée a ses pastilles de PV, le ralentissement montre le trajet de la cible en 3 s.
- **Ennemis et route** : portraits des ennemis lourds, petits ou rapides, écarts en pourcentage, loup sur la route jusqu'à la forteresse, sept paliers des vétérans, un segment par seconde de délai des explosions.
- **Comparaison au renfort choisi** : bandeau du rôle avec son pictogramme, portrait unique quand les talents sont communs, bandeau de déblocage de la recrue comparée (prix, missions, PO, solde après achat).
- **Navigation** : les flèches portent le statut de la recrue voisine ; la coche du renfort choisi passe à côté de son portrait.

**Aucune règle ni valeur de jeu ne change.**

Maquettes de Codex acceptées provisoirement pour le prototype par le porteur le 14 décembre 2026 : `f36b3373`, `186ac461`, `51496917`, `d99a4b99`, `0918c7b8`, `37822742`, `85dace8d`, `e406cd1f`, `c271cf61`, `cd4fc758`, `bd90bea7`, `c94b8d83`, `00907c6e`, `e2f96346`. Fiche : `design/Boutique_exemples_v0327.md`.

**Correction** : les notes de la v0.326 disaient que « Trajet de la cible » attendait l'avis du porteur ; il l'avait accepté le 14 décembre. Restent à brancher : trois maquettes de l'amélioration héroïque et les statuts cumulés de la fiche des attaquants.

## Contrôles

- **régression complète** : 210 suites sur 210, 2 184 789 contrôles Godot, 17 tests Python. `test_shop_comparison_v325.gd` passe à 18 093 contrôles ;
- **défauts introduits exprès** : 30 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **ateliers de Codex**, rejoués avec le jeu branché en vérification seule :
  - « voisins-comparatif-324 » (avec la coche de « choixfixe ») : 90 images identiques au pixel près à sa maquette rejouée sur la v0.324 ;
  - « choixfixe-comparatif-324 » : 48 images identiques ;
  - les assertions de Codex sur l'affichage passent ; ses compteurs de fin, qui recensent son propre dessin, ne s'appliquent pas au jeu branché ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.326 :
  - 485 sont identiques et 557 ne diffèrent que par le numéro de version ;
  - 2 changent dans les comparatifs : la pastille de statut de la recrue voisine ;
  - 5 changent par une image d'animation (prévisions, compte à rebours, souveraine blessée, victoire) ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Libellés, couleurs et tailles sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
