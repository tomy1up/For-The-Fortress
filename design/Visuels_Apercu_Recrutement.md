# Statistiques avant recrutement

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur le 4 décembre, à brancher. Le survol d’une recrue montre les dégâts, l’intervalle entre deux attaques, la portée, les éventuels effets secondaires et le prix prévus à l’emplacement choisi. Les pictogrammes correspondent à ceux de la fiche du défenseur.

![Avant-après de l’aperçu de recrutement](essais/apercu_recrutement_v0294/Recrutement_avant_apres.png)

[Voir l’aperçu sur une carte à trois entrées](essais/apercu_recrutement_v0294/Recrutement_en_jeu.png) · [Voir la limite d’une recrue héroïque](essais/apercu_recrutement_v0294/Recrutement_limite_heroique.png)

## Pour le branchement

Dans `_refresh_purchase_preview`, partir du résultat de `purchase_preview_stats` et du prix de combat donné par `purchase_cost`. Réutiliser les pastilles de la fiche du défenseur, hautes de 24 px et espacées de 8 px, avec des pictogrammes de 16 px. Dans la vue simple, le rôle occupe la première ligne et les pastilles la seconde. Dans la vue chiffrée, les pastilles passent en premier et la description détaillée de la recrue reste dessous. Le bouton de recrutement conserve l’infobulle complète.

La pièce dans la pastille de prix se barre uniquement si `purchase_error` renvoie « Or insuffisant. ». Une limite d’exemplaires garde sa propre explication et prend le dessus quand le budget manque aussi. La silhouette, la portée sur la carte et les détails de couverture suivent le modèle existant.

## Contrôle

Les 48 défenseurs jouables ont été essayés dans les deux factions, en vue simple et chiffrée, avec un achat possible, un budget insuffisant et la limite d’exemplaires atteinte. Cela couvre 288 fiches, trois à cinq choix de recrutement, des synergies prévues, une carte à trois entrées et les deux limites héroïques. Les 32 captures diffèrent uniquement dans le bloc de statistiques. Le survol, le focus clavier et leur sortie ont été contrôlés sans paiement ni mutation du modèle. Les suites de référence de la prévision d’achat, de la silhouette d’aperçu et de la fiche totalisent 840 contrôles réussis. [Mesures](essais/apercu_recrutement_v0294/Mesures.json)
