# Statistiques du défenseur sélectionné

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. La fiche du défenseur montre les dégâts du tir principal, l’intervalle entre deux attaques et la portée sous forme de pastilles. Le pictogramme d’explosion, de rebond, de brûlure ou de malédiction accompagne la valeur de l’effet lorsqu’il existe.

![Avant-après de la fiche en jeu](essais/fiche_defenseur_v0294/Fiche_avant_apres.png)

[Voir la fiche du Lanceur de haches en combat](essais/fiche_defenseur_v0294/Fiche_en_combat.png)

## Pour le branchement

Dans la fiche d’un emplacement occupé, partir des valeurs courantes de `model.get_stats(selected)`. Les trois premières pastilles utilisent `degats_16`, `cadence_16` et `portee_16`. La cadence est libellée en secondes par attaque. Pour un effet de zone ou de rebond, afficher les dégâts sur chaque cible secondaire et le maximum de cibles. Pour les dégâts sur la durée, indiquer l’effet et les deux instants du déclenchement dans la pastille, avec l’explication complète au survol.

La vue simple garde le rôle ou la spécialisation sur la première ligne et place les pastilles dessous. En vue chiffrée, elles passent sur la première ligne, avec l’or investi à la fin, et le texte de détail existant reste dessous. Les pastilles mesurent 24 px de haut, espacées de 8 px, avec un pictogramme de 16 px. Elles se placent dans la zone de `details_label`. Leur infobulle reprend l’intitulé et l’unité de mesure. Cette maquette porte sur les défenseurs déjà recrutés. Les aperçus d’achat et d’amélioration utilisent encore leur présentation actuelle.

## Contrôle

Les 48 défenseurs jouables ont été recrutés dans les deux factions pour contrôler les deux modes. Cinq spécialisations ont aussi été essayées pendant une vraie vague avec bonus actifs. Les 106 fiches tiennent dans leur zone et les écarts des 36 captures Godot restent confinés aux statistiques. Les boutons, l’état de partie et les aperçus gardent leur fonctionnement. Les suites d’origine de lecture, d’aperçu d’amélioration et d’effets d’unité totalisent 576 contrôles réussis. [Mesures](essais/fiche_defenseur_v0294/Mesures.json)
