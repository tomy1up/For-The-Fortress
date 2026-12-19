# Gains et contreparties avant une amélioration

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Les pastilles de la fiche du défenseur servent aussi à comparer les valeurs avant achat d’un niveau ou d’une spécialisation. Le signe + indique un gain et le signe − une contrepartie. Un intervalle de tir plus court est favorable. Une valeur égale n’a qu’un chiffre, dans la vue chiffrée.

![Avant-après du choix de spécialisation](essais/apercu_amelioration_v0294/Specialisation_avant_apres.png)

[Voir les aperçus d’amélioration ordinaire](essais/apercu_amelioration_v0294/Amelioration_avant_apres.png)

## Pour le branchement

Dans `_refresh_upgrade_preview`, reprendre les valeurs courantes et celles de `upgrade_preview_stats`. Dans `_update_specialisation_choices`, utiliser le même rendu avec le résultat de la branche affichée. Les pastilles mesurent 24 px de hauteur, séparées de 7 px horizontalement et 4 px verticalement lorsqu’elles reviennent à la ligne. Les pictogrammes de caractéristiques du lot 5A sont dessinés à 16 px. Pour les gains et reculs, réutiliser les signes et les couleurs validés dans le comparatif de boutique. Comparer les chiffres affichés à la précision habituelle du jeu afin d’éviter une flèche entre deux valeurs identiques à l’écran.

Dans l’aperçu ordinaire simplifié, montrer les caractéristiques qui changent puis le prix et l’or restant comme actuellement. Le mode chiffré couvre aussi les caractéristiques stables, la limite de cibles et le rayon d’un effet secondaire. Le rayon et la distance de rebond conservent leur limite stricte « < ». Les comparaisons de branches sont visibles via « Voir les chiffres ». Le prix, les rôles, la portée projetée sur le plateau, le détail au survol et l’accès au clavier suivent les contrôles existants.

## Contrôle

Les 48 défenseurs jouables ont été essayés dans les deux factions pour les niveaux 2 et 3. Les 46 défenseurs disposant d’une spécialisation ont aussi été contrôlés dans leurs deux branches. Cela représente 236 présentations, 749 comparaisons et 18 captures. Les signes ont été vérifiés à partir des valeurs affichées en inversant le sens pour l’intervalle. Les scénarios incluent l’or insuffisant, l’annulation de la spécialisation et une carte à trois entrées. Les différences de pixels restent dans les zones de statistiques. Les suites de référence de l’aperçu, des fiches et des choix totalisent 719 contrôles réussis. [Mesures](essais/apercu_amelioration_v0294/Mesures.json)
