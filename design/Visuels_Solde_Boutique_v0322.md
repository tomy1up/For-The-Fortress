# Boutique · solde après achat

Maquette du 12 décembre 2026 sur la v0.322. Aperçu accepté provisoirement par le porteur le 13 décembre 2026.

![Trois projections à taille native](essais/solde_boutique_v0322/Comparaison.png)

[Voir la boutique entière](essais/solde_boutique_v0322/Boutique.png)

Au survol ou au focus clavier d’un bouton d’achat actif, remplacer temporairement le solde simple par le portrait et le nom de la recrue, le solde de la faction et le montant restant. Employer « Après amélioration » si la recrue est déjà possédée. Le prix reste sur le bouton.

## Intégration proposée

Utiliser la carte du bouton actif et le solde courant de la faction. Soustraire card.po sans effectuer de transaction. Donner priorité au dernier dispositif utilisé. Rétablir le solde simple hors sélection, pendant la comparaison, au changement de page, après achat et en cas de blocage. Conserver les infobulles. Le cadre ignore la souris et le clavier.

Cadre de 488 × 82 en (760, 18), fond 122a21, filet 496756 de 1 px et rayon 7. Portrait 42 × 44 en (12, 19). Nom à (66, 8) en 16 px. Colonnes x 66 et 275. Libellés y 32 en 13 px et montants y 49 en 18 px. Flèche en (241, 47).

## Vérification

Sur profils temporaires dans Godot, 40 recrues et sept situations chacune. Vérification du prix exact, d’un solde insuffisant, des prérequis, de la progression bloquée et des améliorations acquises. Les 124 opérations disponibles ont donné le solde annoncé après achat dans le modèle. Aucun changement de profil ou de focus pendant la prévisualisation. 28 paires de captures en 1280 × 800, écarts limités au cadre. Atelier déclenché par script sur les boutons, branchement des événements souris et clavier à tester après intégration. Les suites test_shop_interface, test_shop_profile et test_shop_v302 du jeu actuel passent avec 7 140 contrôles Godot et 17 tests Python.
