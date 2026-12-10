# Écran des talents : pictogrammes, en-tête, paliers, prérequis et réinitialisation (v0.301)

**Statut.** Cinq maquettes de Codex, acceptées pour le prototype par le porteur les 3 et 4 décembre 2026. Branchement demandé par le porteur le 5 décembre 2026 : « Oui, lot 5 ». Première moitié du lot 5 « Boutique et talents » de la revue de lisibilité. La boutique (états des recrues `d44c12ec`, comparatif `1980a4b5`) suit en v0.302. « Aperçu du prochain rang d'un talent » (`261cc9d7`) attend l'avis du porteur et n'est pas branché. Habillage de prototype, à juger par le porteur sur la version publiée.

- **Pictogrammes.** Les nœuds des arbres affichent les motifs du lot 5A en 24 px au lieu des glyphes tracés par le jeu : tour pour les PV de la forteresse, viseur pour la portée, épée pour les dégâts, zigzag pour les rebonds, éclat pour les explosions et motif violet pour les malédictions. Opacité pleine si le talent est investi ou disponible, 64 % sinon, 44 % si la sauvegarde est à vérifier. Les rangs, les pastilles d'état, les étoiles et les coins de sélection ne changent pas.
- **En-tête.** L'emblème de la faction précède le titre. À gauche, un compteur : « N à placer », doré quand des points attendent, puis « N / 51 débloqués ». À droite, le panneau du prochain point : « Prochain point », « Encore N XP » à la teinte de la faction, une jauge sur l'intervalle entre deux points et l'XP cumulée, milliers séparés. Au plafond, « Plafond atteint ». Les infobulles ne changent pas. Si la sauvegarde est à vérifier, seul l'emblème s'ajoute et l'alerte d'origine reste.
- **Prochain palier.** Dans chaque arbre, le chiffre du premier palier fermé devient une capsule « investis/seuil » avec une jauge. Dès que le seuil est atteint, elle passe au palier suivant. Pas de capsule si tous les paliers sont ouverts ou si la sauvegarde est à vérifier ; l'infobulle du seuil reste.
- **Prérequis.** Quand le talent consulté attend son parent direct, la flèche qui les relie s'éclaircit et deux crochets vert pâle encadrent le talent à monter. Le repère suit la sélection et disparaît dès que le parent est terminé.
- **Réinitialisation.** La fenêtre de confirmation montre l'emblème et le nom de la faction, « Gratuit », les points à placer avant et après dans deux cases et les points rendus sous la flèche. Elle rappelle que les PO et l'XP sont gardées et que l'autre faction garde ses talents. L'écran s'assombrit derrière elle, Annuler a le focus, et le bouton de confirmation devient « Réinitialiser les talents ». La vérification de l'aperçu au moment de confirmer ne change pas.

**Aucune règle ni valeur de jeu ne change.** Les nombres affichés viennent des mêmes données qu'avant ; l'affichage ne modifie jamais le profil.

![Pictogrammes des talents, avant et après](essais/talents_v0301/Pictogrammes.png)

![En-tête des talents, avant et après](essais/talents_v0301/Entete.png)

![Prochain palier de chaque arbre, avant et après](essais/talents_v0301/Paliers.png)

![Prérequis du talent consulté, avant et après](essais/talents_v0301/Prerequis.png)

![Confirmation de réinitialisation, avant et après](essais/talents_v0301/Reinitialisation.png)

## Maquettes reprises

| Élément | Lot de Codex | Acceptée par le porteur | Fiche (branche `art/codex`) |
|---|---|---|---|
| Pictogrammes des talents | 89b89949 | 3 décembre 2026 | `Visuels_Icones_Talents.md` |
| En-tête des talents | ddb37627 | 4 décembre 2026 | `Visuels_Entete_Talents.md` |
| Prochain palier | cb24e403 | 4 décembre 2026 | `Visuels_Prochain_Palier_Talents.md` |
| Prérequis visuel | 8f820d37 | 4 décembre 2026 | `Visuels_Prerequis_Talents.md` |
| Confirmation de réinitialisation | 1ed8b98f | 4 décembre 2026 | `Visuels_Confirmation_Talents.md` |

Réglages des maquettes, recopiés des scripts de Codex (`talent_marks.gd`) :
- **Pictogrammes.** Images de 24 px à leur taille native, en (9, 4) dans les nœuds de 42 px, couleur d'origine. Catégorie reprise de `_glyph_for` : PV vers `forteresse`, portée vers `portee`, malédiction vers `malediction`, rebond vers `rebond`, autre effet secondaire vers `explosion`, le reste vers `degats`.
- **En-tête.** Emblème de 38 px à (32, 18), titre à x = 78. Compteur de 384 × 39 px à (32, 62), image de 24 px, « à placer » en 18 px, séparateur à 190 px, « débloqués » en 15 px. Panneau de 324 × 52 px à (924, 52), image de 24 px, titre en 15 px, reste en 13 px aligné à droite, jauge de 306 × 4 px à 43 px, XP cumulée en 12 px. Pavés arrondis à 5 px.
- **Prochain palier.** Capsule de 28 × 22 px à x = 1, 2 px au-dessus du chiffre du seuil, arrondie à 3 px. Ratio en 10 px, police de repli du moteur, ligne de base à 12 px. Jauge de 22 × 2 px en (3, 17).
- **Prérequis.** Trait vert pâle `#acd7c9` de 2 px sur un filet sombre de 5 px, avec sa pointe. Crochets de 6 px, à 4 px à l'extérieur du talent requis et 5 px de ses coins, tracés en 1,5 px.
- **Réinitialisation.** Voile `#030906a6`. Dans la zone intérieure de 610 px : emblème de 38 px, nom en 19 px, « Gratuit » en 15 px à droite, « Points à placer » en 16 px. Cases de 214 × 74 px en (0, 75) et (396, 75), arrondies à 7 px, valeurs en 30 px. Flèche en 28 px, points rendus en 15 px. Deux lignes de conséquences en 15 et 14 px.

## Écarts avec les maquettes

- **Emblème de la fenêtre de réinitialisation.** Le jeu l'affiche en 38 px, comme le réglage et la fiche de Codex. Ses captures le montrent en 48 px : son script pose la taille de l'image avant de l'autoriser à rétrécir, et le moteur garde alors la taille native. Signalé à Codex.
- **Paliers et prérequis.** Ces maquettes datent d'avant les pictogrammes : leurs captures montrent encore les anciens glyphes. La comparaison porte sur les capsules et les repères.
- **Comparaison zone par zone** avec les captures « après » de Codex, dans les mêmes états : 30 écrans dans les deux factions. Les jauges de palier (12 zones) et les repères de prérequis (796 px sur 2 écrans) sont identiques au pixel ; là où la maquette n'en pose pas, le jeu n'en pose pas non plus. L'en-tête (12 écrans), les nœuds (18 zones, dont 4 identiques au pixel) et la fenêtre de réinitialisation (4 écrans) sont identiques hors des images : les bords des pictogrammes et des emblèmes diffèrent d'un à six niveaux de couleur, car le jeu lit les images importées et les scripts de Codex les PNG bruts. Dans la fenêtre s'ajoute l'emblème de 38 px, au lieu de 48 px dans les captures.

## Limites

- La fonction de rendu `paint` n'est pas vérifiée par la régression, qui tourne sans rendu. Elle l'est par les écrans de contrôle, comparés aux captures de Codex et à la v0.300.
- Un défaut volontaire n'a pas d'effet aujourd'hui : reposer la taille des libellés de l'en-tête après leur police. L'en-tête est construit hors de l'arbre de scène, et la taille reste la même. Les libellés sont construits comme dans les scripts de Codex ; le moteur relève leur hauteur à celle de la police par défaut (23 px pour « XP cumulée » au lieu de 17), et le test compare chacun à un témoin construit de la même façon.
- Sans rendu, le moteur réduit la fenêtre de confirmation ; sa taille réelle (650 × 300) est vérifiée sur les écrans de contrôle.
- Neuf icônes du lot 5B restent à poser : `alliance_24`, `horde_24`, `heroique_24`, `possedee_24`, `po_16`, `talent_16`, `xp_16`, `cor_active_24` et `cor_warning_24`. Les états de la boutique (v0.302) emploient une partie d'entre elles.
- Les états de survol ne sont pas comparés aux maquettes. Vérifié en 1280 × 800 seulement ; pas encore essayé en jeu par le porteur.

## Code

- `talent_marks.gd` (nouveau, déclaré dans les trois listes d'export ; les images des lots 5A et 5B l'étaient déjà) : `paint`, `caption`, `tile`, `readable_number`, `EFFECT_ICONS` et `icon_strength`, `Header`, `TierChip` et `TierCaption`, `Prerequisite`, `ResetSheet`, `dialog_text`.
- `meta_screen.gd` : `TalentButton.plan` (dessin du nœud en liste, rendu par `TalentMarks.paint`), `_dress_header`, `_place_tier_chip`, repère de prérequis dans `_inspect`, fiche et voile de la confirmation (`_ready`, `_request_reset`). Les libellés d'origine (`balance`, `xp_label`, `xp_bar`, texte de la fenêtre) gardent leur texte, transparents.

## Contrôles

- Régression complète : 185 suites sur 185, 1 501 523 contrôles Godot, 17 tests Python. Nouveau test `test_talents_v301.gd` (21 155 contrôles) : réglages des maquettes (tailles, positions, teintes, polices, opacités) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. Pictogrammes : dessin des 63 nœuds comparé à la maquette dans cinq profils par faction (neuf, talents investis, plafond, sauvegarde à vérifier avec et sans talents) et trois sélections. En-tête : chaque nombre de points de 0 à 51, au seuil et juste avant le suivant, dans les deux factions, puis un point placé, une réinitialisation, un milliard d'XP et une sauvegarde à vérifier ; chaque libellé est comparé à un témoin construit comme dans les scripts de Codex. Paliers : les 192 répartitions et 3 456 seuils de la maquette, la Horde avancée, la sauvegarde à vérifier et le seuil franchi au clavier (4/5 puis 5/10). Prérequis : les 756 fiches et 72 repères de la maquette, au focus, au changement de talent et après les points du parent. Réinitialisation : les quatre ateliers de Codex au clavier (annuler par Entrée ou Espace, confirmer par Espace, aperçu devenu obsolète), le singulier, la fermeture de l'écran et l'arbre vide. Redessin quand l'état change, profil jamais modifié, déclarations dans les trois listes d'export.
- Deux tests adaptés : `test_respec_preview.gd` (bouton « Réinitialiser les talents », fiche et focus sur Annuler) et `test_talent_readability.gd` (infobulle des points et des PO portée par le compteur).
- **Défauts introduits exprès** : 68, dont 67 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Le dernier n'a pas d'effet aujourd'hui (voir « Limites »).
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.300 et en v0.301.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 201 contrôles de sources (un de plus qu'en v0.300 : le script des repères), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 526 changent : 491 seulement par le numéro de version affiché, 30 dans l'écran des talents (15 par faction), 5 par une variation d'animation sans lien avec ce lot (11 à 15 px).
- Comparaison visuelle sur le jeu exporté : 249 captures sur 251 identiques aux références. Les 2 autres sont les écrans des talents de l'Alliance et de la Horde, changés par ce lot. Regardées puis renouvelées, elles repassent.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : jauges de palier et repères de prérequis identiques au pixel, en-tête, nœuds et fenêtre identiques hors des images importées. Le dessin des nœuds en liste garde les pastilles, les étoiles et les coins de sélection identiques au pixel à la v0.300 ; seuls les pictogrammes changent. Captures du paquet regardées (réinitialisation de la Horde, sauvegarde à vérifier). Planches avant/après dans `design/essais/talents_v0301/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
