# Prototype v0.323 — Bouton Talents, Cor d'alarme, arrivées rapprochées, XP du bilan, repères de campagne et Sceau en 32 px

- **Bouton Talents** : sur l'écran de campagne, le bouton qui ouvre les arbres montre un pictogramme, « Talents » et une pastille ambrée avec le nombre de points à placer. Sans point à placer, il garde son libellé (« Préparer les talents »). Le texte complet reste le nom accessible du bouton.
- **Cor d'alarme** : dans le bandeau de combat, le Cor a ses deux pictogrammes, l'un pour l'annonce, l'autre pour l'impulsion, y compris en rappel de l'Héroïque.
- **Arrivées rapprochées** : la bulle de la forteresse additionne les pertes des arrivées qui suivent la première de moins de 0,40 s de combat (« −4 PV ×2 »), au lieu de les remplacer d'une image à l'autre. Les arrivées bloquées par la Herse ou la Muraille vivante ne comptent pas comme des pertes.
- **XP dans le bilan** : une fois le résultat d'une mission de campagne enregistré, des cadres montrent le gain d'XP, la mission déjà réussie, le total de la faction, puis le prochain point ou le plafond.
- **Repères de campagne** : le blason de la faction précède le titre, et la légende du chapitre ne montre que les marques visibles sur ses dix missions.
- **Sceau des anciens** : le cadre « Vos défenseurs » de l'offre H-04 prend le pictogramme des dégâts dessiné à 32 px.

**Aucune règle ni valeur de jeu ne change.** Les six repères lisent la partie et le profil sans les modifier.

Maquettes de Codex acceptées pour le prototype par le porteur les 11 et 12 décembre 2026 (`da8826b0`, `7098806a`, `aff6faf6`, `3bdc1463`, `3e5f4d7a`, `8128dd95`), branchées avant celles de la boutique à sa demande. Fiche : `design/Reperes_v0323.md`.

## Contrôles

- **Régression complète** : 208 suites sur 208, 2 133 595 contrôles Godot, 17 tests Python. Le nouveau `test_mock_ups_v323.gd` compte 2 025 contrôles ;
- **défauts introduits exprès** : 69. Au premier passage, 65 sont détectés. Trois contrôles ajoutés attrapent ensuite trois des quatre restants : blocage de la sauvegarde après coup, première arrivée lue dans le journal, cadres cachés quand la note revient. Le dernier, la garde contre un temps de combat qui recule, ne peut pas jouer en partie, puisque la bulle est effacée à chaque vague et à chaque relance ;
- **ateliers de Codex** rejoués avec le jeu branché, en vérification seule : toutes les assertions passent, avec les mêmes nombres. Les 60 images sont identiques au pixel près à ses maquettes rejouées sur la v0.322, numéro de version masqué ;
- **paquet** : 1 050 cas sans erreur, 1 232 contrôles de sources. Sur 1 049 captures comparées à la v0.322 :
  - 67 sont identiques et 532 ne diffèrent que par le numéro de version ;
  - 410 changent dans les menus de campagne (blason, légende, bouton Talents) ;
  - 34 changent dans les bilans, la progression et l'éclaireur (cadres de l'XP, blason vu derrière) ;
  - 5 changent par une image d'animation d'un attaquant ;
- **régression visuelle** sur l'export, bureau caché : 8 menus de campagne changés, regardés, références mises à jour ; dernier passage à 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs, tailles et la fenêtre de 0,40 s sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
- Le signe « À venir » de la légende ne reprend que la marque du nœud, sans son contour ; aucune mission n'est « À venir » dans la campagne actuelle.
