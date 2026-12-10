# Prototype v0.301 — Écran des talents : pictogrammes, en-tête, paliers, prérequis et réinitialisation

- **Pictogrammes** : les talents montrent les motifs des caractéristiques (forteresse, portée, dégâts, rebonds, explosions, malédictions), atténués quand le talent n'est ni investi ni disponible.
- **En-tête** : emblème de la faction, compteur des points à placer et débloqués, panneau du prochain point avec l'XP restante, une jauge et l'XP cumulée.
- **Prochain palier** : sur le premier palier fermé de chaque arbre, une capsule « investis/seuil » avec sa jauge.
- **Prérequis** : quand le talent consulté attend son parent, la flèche s'éclaircit et des crochets encadrent le talent à monter.
- **Réinitialisation** : fenêtre illustrée, avec la faction, les points à placer avant et après et les points rendus ; l'écran s'assombrit et Annuler a le focus.

**Aucune règle ni valeur de jeu ne change.**

Première moitié du lot 5 « Boutique et talents » des maquettes de Codex (cinq maquettes acceptées par le porteur les 3 et 4 décembre 2026 ; branchement demandé le 5 décembre). La boutique suit en v0.302. Fiche : `design/Talents_v0301.md`.

## Contrôles

- Régression complète : 185 suites sur 185, 1 501 523 contrôles Godot, 17 tests Python. Nouveau test `test_talents_v301.gd` (21 155 contrôles) : réglages des maquettes (tailles, positions, teintes, polices, opacités) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. Pictogrammes : dessin des 63 nœuds comparé à la maquette dans cinq profils par faction (neuf, talents investis, plafond, sauvegarde à vérifier avec et sans talents) et trois sélections. En-tête : chaque nombre de points de 0 à 51, au seuil et juste avant le suivant, dans les deux factions, puis un point placé, une réinitialisation, un milliard d'XP et une sauvegarde à vérifier ; chaque libellé est comparé à un témoin construit comme dans les scripts de Codex. Paliers : les 192 répartitions et 3 456 seuils de la maquette, la Horde avancée, la sauvegarde à vérifier et le seuil franchi au clavier (4/5 puis 5/10). Prérequis : les 756 fiches et 72 repères de la maquette, au focus, au changement de talent et après les points du parent. Réinitialisation : les quatre ateliers de Codex au clavier (annuler par Entrée ou Espace, confirmer par Espace, aperçu devenu obsolète), le singulier, la fermeture de l'écran et l'arbre vide. Redessin quand l'état change, profil jamais modifié, déclarations dans les trois listes d'export.
- Deux tests adaptés : `test_respec_preview.gd` (bouton « Réinitialiser les talents », fiche et focus sur Annuler) et `test_talent_readability.gd` (infobulle des points et des PO portée par le compteur).
- **Défauts introduits exprès** : 68, dont 67 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Le dernier n'a pas d'effet aujourd'hui (voir les limites de la fiche).
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.300 et en v0.301.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 201 contrôles de sources (un de plus qu'en v0.300 : le script des repères), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 526 changent : 491 seulement par le numéro de version affiché, 30 dans l'écran des talents (15 par faction), 5 par une variation d'animation sans lien avec ce lot (11 à 15 px).
- Comparaison visuelle sur le jeu exporté : 249 captures sur 251 identiques aux références. Les 2 autres sont les écrans des talents de l'Alliance et de la Horde, changés par ce lot. Regardées puis renouvelées, elles repassent.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : jauges de palier et repères de prérequis identiques au pixel, en-tête, nœuds et fenêtre identiques hors des images importées. Le dessin des nœuds en liste garde les pastilles, les étoiles et les coins de sélection identiques au pixel à la v0.300 ; seuls les pictogrammes changent. Captures du paquet regardées (réinitialisation de la Horde, sauvegarde à vérifier). Planches avant/après dans `design/essais/talents_v0301/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
