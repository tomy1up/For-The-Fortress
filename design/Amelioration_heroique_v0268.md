# Amélioration héroïque des unités de boutique (v0.268)

**Statut.** Décisions du porteur du 28 novembre 2026, au chantier « Récompenses » de l'Héroïque :
- **PO de première victoire en Héroïque** : celles du Normal × 1,5 sont gardées (proposition de la v0.257, désormais validée).
- **Usage des PO.** Elles servent à une **amélioration héroïque** des unités de boutique déjà achetées, pour gagner en force et continuer l'aventure. Une amélioration mythique viendra avec le Mythique.
- **Valeurs** choisies par le porteur parmi celles proposées :
  - effet : +30 % à tous les dégâts de l'unité ;
  - prix : celui de l'achat en boutique ;
  - effet seulement en Héroïque et en Mythique.

Ce sont des réglages de prototype à confirmer en jeu.

## Règles

- **Unités concernées** : les vingt unités de boutique de chaque faction, une fois achetées. Les trois types habituels ne s'améliorent pas.
- **Disponibilité** : l'amélioration s'achète dans la boutique quand l'Héroïque est ouvert pour la faction (100 premières missions réussies en Normal), entre deux missions.
- **Prix** : celui de l'achat de l'unité, de 180 à 1 300 PO ; 14 970 PO pour améliorer les vingt unités d'une faction. Une seule fois par unité.
- **Effet** : quand l'unité améliorée est l'option de boutique d'une mission héroïque (ou mythique), elle gagne **+30 % à tous ses dégâts**. Ce gain s'ajoute aux autres gains de dégâts, comme un bonus : tir direct, rebond, explosion, brûlure et malédiction. La cadence, la portée et le prix de recrutement ne changent pas.
- **Normal** : aucun effet, l'équilibre calibré du Normal ne change pas.
- **Économie** :
  - la boutique coûte 14 970 PO par faction (vingt unités), le Normal en rapporte 14 750 et l'Héroïque 22 150 ;
  - tout améliorer coûte autant que tout acheter ;
  - un joueur qui a acheté la boutique en Normal peut donc tout améliorer pendant l'Héroïque, et garde environ 7 000 PO.

**Correction.** Lors de la question au porteur, la boutique a été annoncée à 16 320 PO (21 unités, de 180 à 1 260 PO) : deux unités retirées avaient été comptées par erreur. Les bons chiffres sont 20 unités et 14 970 PO.

## Effet sur la difficulté

Le calibrage de l'Héroïque (v0.262 à v0.266) mesure la meilleure des 30 compositions des trois types habituels, sans unité de boutique. L'amélioration est donc un gain de force en plus de la cible, voulu par le porteur pour « continuer l'aventure ».

Son effet n'a pas été mesuré mission par mission. Il dépend de l'unité choisie et de la place qu'elle prend dans l'armée.

## Dans le jeu

- **Boutique.** Le bouton d'une unité déjà acquise devient « Amélioration héroïque · N PO », grisé avec une explication tant que l'Héroïque n'est pas ouvert. Une fois l'achat fait, il devient « Améliorée · Héroïque », et l'état de la carte se termine par « Héroïque : +30 % de dégâts ».
- **Écran de campagne.** La ligne de l'option de boutique ajoute « Amélioration héroïque : +30 % de dégâts en Héroïque ».
- **En combat.** Les chiffres de l'unité (fiche, comparaisons) intègrent le gain.

## Technique

- **Profil** (`meta_profile.gd`) :
  - clé facultative `shop_heroic` par faction (identifiant -> PO payées) ;
  - `heroic_upgraded`, `heroic_upgraded_types`, `heroic_upgrade_error`, `buy_heroic_upgrade` ;
  - validation `valid_heroic_upgrades` : unités possédées et de la faction, prix entiers ;
  - les profils plus anciens restent valides, sans migration.
- **Combat** (`valley_model.gd`) :
  - `HEROIC_UPGRADE_BONUS` (0,30), `heroic_upgrades`, `configure_heroic_upgrades` (refusé en Normal), `heroic_upgrade_bonus` ;
  - le gain s'ajoute aux bonus de dégâts communs de l'unité.
- **Lancement** (`main.gd`) : les types améliorés de la faction sont transmis aux missions héroïques.
- **Rapport et rejeu** :
  - champ `heroic_upgrades` du rapport ;
  - refusé dans un rapport d'avant la v0.268 (« Améliorations héroïques invalides. »).
- **Boutique** (`shop_screen.gd`) : le bouton d'achat devient celui de l'amélioration pour une unité acquise.
- **Capture de contrôle** : `--capture-shop-heroic` (état `shop_menu`).
- **Test** : `test_heroic_upgrades.gd` couvre le profil (ouverture, prix, doublon, sauvegarde, validation), le combat (+30 % sur tous les dégâts, rien en Normal ni sur les types habituels), le rapport et le rejeu, et l'écran de boutique.

## Questions restées ouvertes

- **Distinction à la fin d'un chapitre héroïque** (laurier, sans effet de jeu) : non tranchée.
- **Récompense de fin d'Héroïque** (nouvelle unité, titre ou plus tard) : non tranchée.
- **Amélioration mythique** : valeurs et prix à décider avec le Mythique (lot 6).
