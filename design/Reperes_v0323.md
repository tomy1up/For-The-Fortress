# Bouton Talents, Cor d'alarme, arrivées rapprochées, XP du bilan, repères de campagne et Sceau en 32 px (v0.323)

**Statut.** Six maquettes de Codex (branche `art/codex`) sont branchées dans cette version. Le porteur les a acceptées pour le prototype, comme l'indiquent les fiches de Codex :
- **Points à placer sur le bouton Talents** : commit `da8826b0`, accepté le 11 décembre 2026, fiche `Visuels_Bouton_Talents_Campagne_v0321.md` ;
- **Pictogrammes du Cor d'alarme dans le bandeau** : commit `7098806a`, accepté le 11 décembre 2026, fiche `Visuels_Cor_Pictogrammes_Bandeau_v0321.md` ;
- **Bulle des arrivées rapprochées** : commit `aff6faf6`, accepté le 11 décembre 2026, fiche `Visuels_Passages_Rapproches_v0321.md` ;
- **XP gagnée dans le bilan de campagne** : commit `3bdc1463`, accord provisoire du 12 décembre 2026, fiche `Visuels_Experience_Bilan_v0322.md` ;
- **Blason de faction et légende du chapitre** : commit `3e5f4d7a`, accord provisoire du 12 décembre 2026, fiche `Visuels_Reperes_Campagne_v0322.md` ;
- **`degats_32` dans la fiche du Sceau** : commit `8128dd95`, accord provisoire du 12 décembre 2026, fiche `Visuels_Sceau_32_v0322.md`.

Le 13 décembre 2026, le porteur a choisi de brancher ces six maquettes avant celles de la boutique (« Hors boutique d'abord »).

**Aucune règle ni valeur de jeu ne change.** Les repères lisent la partie et le profil sans les modifier. Libellés, couleurs, tailles et fenêtre de regroupement de 0,40 s sont ceux des ateliers de Codex : réglages et habillages de prototype à confirmer.

Six pictogrammes du lot 5B entrent dans le jeu, copiés depuis `art/codex` : `talent_16`, `xp_16`, `alliance_24`, `horde_24`, `cor_warning_24` et `cor_active_24`. Ils sont déclarés dans les trois listes d'export. Il reste à poser `heroique_24`.

## Bouton Talents (da8826b0)

![Bouton Talents en v0.322 et en v0.323 : 8 et 51 points à placer, tous placés, sauvegarde à vérifier](essais/reperes_v0323/Bouton_talents.png)

Sur l'écran de campagne, le bouton qui ouvre les arbres de talents montre trois éléments centrés ensemble :
- le pictogramme `talent_16` ;
- le libellé « Talents » s'il reste des points à placer, sinon le texte d'avant (« Préparer les talents », « Consulter les talents ») ;
- une pastille ambrée avec le nombre de points à placer, 10 px après le libellé.

Le pictogramme est suivi du libellé à 8 px. La pastille fait 22 px de haut et au moins 24 px de large ; fond `453922`, bord `aa8c54`, nombre en 13 px `f7dea0`. Le libellé est en `e4e6d9`, ou `a6afa4` si le bouton est inactif (pictogramme teinté de même).

Le texte complet du bouton (« Talents · 8 points à placer ») reste son texte, rendu transparent : le nom accessible, le clavier, le focus et l'ordre de navigation ne changent pas. Quand des points restent à placer, l'en-tête n'écrit plus que « 8/51 points débloqués », puisque la pastille porte le nombre. Sans point à placer, l'en-tête garde « · 0 à placer ».

## Pictogrammes du Cor d'alarme (7098806a)

![Bandeau du Cor d'alarme en v0.322 et en v0.323 : annonce, impulsion, rappel de l'Héroïque](essais/reperes_v0323/Cor_alarme.png)

Dans le bandeau de combat, le Cor d'alarme prend ses deux pictogrammes du lot 5B, comme les autres affixes : `cor_warning_24` à l'annonce, `cor_active_24` à l'impulsion. Ils s'affichent en 24 × 24 px au même emplacement, y compris pour un rappel de l'Héroïque. Le cor animé reste sur le plateau, et le cor dessiné reste dans les cadres d'affixe hors combat.

## Arrivées rapprochées (aff6faf6)

![Bulle de la forteresse en v0.322 et en v0.323 : missions 194 et 198 en Héroïque](essais/reperes_v0323/Arrivees_rapprochees.png)

Jusqu'ici, une nouvelle perte remplaçait la précédente dès l'image suivante. Désormais, la bulle additionne les pertes des arrivées qui suivent la première de moins de 0,40 s de temps de combat. Elle affiche aussi le nombre d'arrivées, avec la présentation de la v0.320 (« −2 PV ×2 »).
- La première perte s'affiche aussitôt, puis la bulle se met à jour pendant la fenêtre.
- Une arrivée plus tardive ouvre un nouveau groupe. Une nouvelle vague efface la bulle.
- Les temps sont ceux du journal du moteur : la règle est la même à ×1 et à ×2.
- Chaque perte prolonge l'affichage de 2,5 s.
- Seules les pertes effectives comptent, comme depuis la v0.307 : une arrivée bloquée par la Herse ou la Muraille vivante n'ouvre ni ne complète un groupe, et les réparations comme le Pacte de sang ne sont pas comptés comme des pertes. Dans une image qui mêle des arrivées bloquées et des pertes, toutes les arrivées de l'image sont comptées, comme en v0.320.

La bulle, sa pointe et sa place autour de la forteresse ne changent pas.

## XP gagnée dans le bilan (3bdc1463)

![Bilan d'une mission de campagne en v0.322 et en v0.323 : première victoire, point débloqué, mission rejouée, plafond](essais/reperes_v0323/XP_bilan.png)

Dans l'onglet Essentiel du bilan d'une mission de campagne, dès que le résultat est enregistré, des cadres de 22 px remplacent la note :

| Cadre | Quand | Encre |
| --- | --- | --- |
| `xp_16` « +100 XP » | gain de la mission | `afe0f1` |
| `xp_16` « 0 XP gagné » | défaite ou mission rejouée | `b8c5bd` |
| « Mission déjà réussie » | mission rejouée | `c7d0c0` |
| « 296 XP au total » | toujours | `c7d8d1` |
| « 97 XP avant le prochain point » | aucun point à placer | `c7d0c0` |
| « 51/51 points débloqués » | plafond atteint | `c7d0c0` |

Les cadres sont séparés de 8 px. Leur fond est `182c26`, leur bord `3d584b`, leur texte en 13 px. Ils gardent l'infobulle de la note (solde, points débloqués, investis, à placer). Quand des points restent à placer, aucun cadre ne l'annonce : le bouton « Placer mon point de talent » le fait déjà.

Tant que l'enregistrement est en attente, la note d'avant garde sa place. Le parcours hors campagne et le bilan provisoire n'ont pas de cadres.

## Repères de campagne (3e5f4d7a)

![En-tête de la campagne en v0.322 et en v0.323 : trois missions réussies, progression indisponible](essais/reperes_v0323/Reperes_campagne.png)

- **Blason** : `alliance_24` ou `horde_24` à sa taille native en (32, 28), avant le titre « Campagne · Alliance ». Le titre passe à x = 66, sur 380 px, toujours en 28 px. Le blason suit la faction ouverte.
- **Légende** : sous le titre du chapitre, « ✓ Réussie · Cadenas : verrouillée » laisse la place aux marques réellement visibles sur les dix missions. Elles sont présentées dans l'ordre Réussie, Verrouillée, Progression indisponible, À venir.
  - Chaque marque reprend le dessin du nœud (rayon 8, centre à y = 179, premier centre à x = 300). Son libellé est en 13 px `bdd0c2`, à 5 px du bord du signe ; les groupes sont espacés de 19 px.
  - Une mission disponible, sans marque, n'a pas d'entrée.
  - La légende suit le chapitre et la difficulté affichés, et ignore la souris. Les infobulles des missions ne changent pas.

## Sceau des anciens en 32 px (8128dd95)

![Cadre « Vos défenseurs » de l'offre H-04 en v0.322 et en v0.323](essais/reperes_v0323/Sceau_32.png)

Dans la fiche du Sceau (v0.322), le cadre « Vos défenseurs » prend `degats_32`, dessiné à 32 px, au lieu de `degats_24` agrandi. Codex l'a préféré en réponse à la question de la v0.322. Les autres usages à 24 px gardent leur fichier.

## Code

- **`campaign_screen.gd`** :
  - bouton Talents : calque `TalentsFace` et `_dress_talents` ;
  - blason : `faction_badge` ;
  - légende : `_refresh_legend`, classe `LegendMark` ; la marque d'un nœud est dessinée par `MissionNode.draw_badge`, partagée avec la légende.
- **`main.gd`** :
  - arrivées rapprochées : `BREACH_MERGE_SECONDS`, `breach_batch_at` et `_first_arrival_time` dans `_process` ;
  - cadres de l'XP : `_show_xp_tags`.
- **`valley_view.gd`** : `alarm` dans `AFFIX_ICONS`.
- **`offer_seal.gd`** : `DEFENDERS_ICON` vaut `degats_32`.
- **Tests** :
  - nouveau `test_mock_ups_v323.gd` ;
  - `test_combat_marks_v280.gd`, `test_pictures_v292.gd` et `test_mock_ups_v322.gd` attendent le Cor dans la table et `degats_32`.

## Écarts avec les maquettes et limites

- **Signe « À venir » de la légende** : l'atelier reprenait tout le dessin du nœud à venir, contour pointillé de 20 px compris. La légende n'en garde que la marque, comme pour les trois autres états. Aucune mission n'est « À venir » dans la campagne actuelle : ce cas n'apparaît pas à l'écran.
- **Fenêtre de 0,40 s** : essayée par Codex sur 120 vagues héroïques des missions 181 à 200. Elle n'a pas encore été jugée en partie par le porteur.
- **Cor animé** : la fonction qui l'animait dans le bandeau reste en repli, sans usage.
- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.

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
