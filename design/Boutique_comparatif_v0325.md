# Comparatif de la boutique : écarts chiffrés, lignes d'effets, pied d'état, navigation, renfort choisi, jauges et cibles (v0.325)

**Statut.** Dix-neuf maquettes de Codex (branche `art/codex`) sont branchées dans cette version. Le porteur les a toutes acceptées provisoirement pour le prototype le 13 décembre 2026 :
- **lignes d'effets** : écarts chiffrés `2819948b`, vétérans `037f20fc`, trajet `5c089aa0`, profils d'ennemis `40caea29`, cible blessée `7f2e3255`, aura `7c7c451b`, butin `96f1b674`, marque `33fb98b3`, ralentissement `8407d943`, dégâts sur la durée `76cbbc7d`, explosion à la mort `fdb3c29f` ;
- **comparatif** : pied d'état et déblocage `e3f6eea0`, navigation `3212e59b`, comparaison au renfort choisi `efb656e1` ;
- **jauges** : portée `70a7baf2`, cadence `73dcb7cb`, prix `46a0a650`, dégâts directs `7092ca61`, silhouettes des cibles `18c47560`.

Les fiches de Codex portent les mêmes noms (`Visuels_Ecarts_Boutique_v0322.md` … `Visuels_Cibles_Comparatif_v0323.md`).

Ce sont les deux derniers lots de la boutique, annoncés en v0.324 : le comparatif et ses lignes d'effets. Ils sont réunis ici, parce que Codex a dessiné chaque maquette du comparatif par-dessus les lignes d'effets. Son atelier « cibles-comparatif-323 » les cumule toutes ; brancher l'un sans l'autre n'aurait reproduit aucune maquette acceptée. Restent hors de cette version :
- avec l'accord provisoire du porteur du 13 décembre : « Rayon et rebonds » `93839c34`, « Dégâts secondaires » `4bbac051` et « Dégâts sur la durée » du comparatif `6e81cacb` ;
- en attente de son avis : « Trajet de la cible » et « Aperçu de l'amélioration héroïque ».

**Aucune règle ni valeur de jeu ne change.** Le comparatif lit le catalogue, le modèle de combat et le profil sans les modifier. Il ne fait aucun achat ni aucun choix. Seul un texte du catalogue change, à la demande de la fiche du trajet : les quatre recrues du trajet disaient « premier tiers » et « dernier tiers », alors que le multiplicateur change à 35 % et 65 % du chemin. Elles disent maintenant « en début de trajet » et « en fin de trajet ». Libellés, couleurs et tailles sont ceux des ateliers de Codex : ce sont des réglages et habillages de prototype à confirmer.

![Comparatif en v0.324 et en v0.325 : Horde, Baliste de guerre](essais/boutique_v0325/Comparatif_entier.png)

## Écarts chiffrés et jauges

![Jauges et silhouettes des cibles](essais/boutique_v0325/Jauges_et_cibles.png)

- **Écarts** : la pastille + ou − de 18 × 16 px laisse la place à un cadre de 98 × 26 px en x = 806, qui donne l'écart signé (« +55 or », « −1,5 s », « +2 »). Le cadre est vert si la recrue y gagne, rouge sinon. Son infobulle reste « Avantage » ou « Contrepartie de l'unité de boutique ». Il n'y a pas de cadre quand les valeurs sont égales.
- **Prix** : la ligne devient « Recrutement en or de combat ». Chaque colonne porte une barre de 105 × 7 px (`534d37`/`eab961`), à raison d'un pixel par pièce. 105 or est le prix le plus haut des recrues et unités de base comparables.
- **Dégâts directs** : barre corail (`563e3b`/`ff9574`) sur une échelle de 0 à 80. C'est celle que la fiche des dégâts de Codex demande, en commun avec les dégâts secondaires à venir.
- **Cadence** : « Tirs sur 6 s » montre un trait doré par tir théorique, dès le départ puis à chaque intervalle (le Mousquetaire tire à 0 et 4 s, la Fronde sept fois). L'infobulle rappelle l'hypothèse d'une cible à portée dès le départ.
- **Portée** : la ligne devient « Portée en cases ». Sept segments de 16 × 7 px représentent chacun une case (`3b554e`/`97d8d4`).
- **Cibles** : une silhouette par ennemi supplémentaire possible, sans la cible principale, et « N max. » au lieu de « N maximum ». La réaction en chaîne garde « Tous dans le rayon », sans silhouette.

## Lignes d'effets

![Cible blessée, profils d'ennemis, trajet](essais/boutique_v0325/Lignes_effets_1.png)
![Vétérans, explosion à la mort, dégâts sur la durée et ralentissement](essais/boutique_v0325/Lignes_effets_2.png)
![Marque, butin, aura](essais/boutique_v0325/Lignes_effets_3.png)

- **Cible blessée** (Archer double, Lanceur double troll) : la ligne des dégâts devient « Dégâts · cible intacte » ; un bandeau ajoute les dégâts sur une cible déjà blessée (12,35 et 11,47), avec le bonus (+90 %, +85 %).
- **Profils d'ennemis** (Arbalète lourde, Fronde elfe, Lanceur de masse orc, Sarbacane gobeline) : deux bandeaux donnent les dégâts contre le profil favorable et le profil défavorable, avec le multiplicateur. Il n'y a pas de cadre d'écart quand les dégâts égalent ceux de l'unité de base.
- **Trajet** (Piégeur nain, Balliste royale, Poseur de mines, Baliste de guerre) : trois bandeaux remplacent la ligne des dégâts : entrée, milieu, fin du trajet. Un segment doré épaissi montre l'étape. Les multiplicateurs sont lus dans le modèle : avant 35 % du chemin, de 35 % à 65 % inclus, puis après 65 %.
- **Vétérans** (Vétéran royal, Chef de guerre vétéran) : trois bandeaux remplacent la ligne des dégâts : à l'achat, après une vague (+16 % / vague), après six vagues (+90 % max.). Six segments comptent les vagues.
- **Explosion à la mort** (Alchimiste, Gobelin des braises) : un bandeau « Déclenchement » oppose « À l'impact » à « Si la cible meurt dans les 4 s ». Les trois lignes de l'explosion suivent au pas de 35 px.
- **Dégâts sur la durée** : la ligne devient « Dégâts sur la durée · Après un tir isolé ». Elle montre le nom (brûlure ou malédiction) et les dégâts à 1 s et à 2 s.
- **Ralentissement, marque, butin, aura** : un bandeau au-dessus du pied, avec son pictogramme de 24 px, oppose l'unité de base (« Inchangée », « Aucune marque », « Gain normal », « Aucun bonus ») à l'effet de la recrue : « −40 % pendant 3 s », « +55 % pendant 4 s », « +120 % », « +40 % » dans un rayon de 4,2 cases. Ce rayon est lu dans le catalogue du combat (`aura_radius`).

Le panneau s'agrandit de la place de chaque bandeau et reste centré dans la fenêtre.

## Pied d'état (e3f6eea0)

La note « Déblocage définitif : … PO » laisse la place à trois emplacements, en x = 24, 324 et 624 :
- recrue à acheter : prix du déblocage ; jauge des missions réussies si le seuil n'est pas atteint ; jauge des PO manquantes. Quand l'achat est possible : « Achat possible » et « Après achat · N PO » ;
- recrue acquise : « Débloquée définitivement », puis « Renfort choisi » et « Amélioration acquise » le cas échéant ;
- profil bloqué : seulement « Progression indisponible ».

Les jauges reprennent celles de la page (260 × 4 px, remplissage arrêté à 259 px avant le seuil). La phrase sur les talents partagés reste en dessous. Le texte d'avant reste celui de la note, cachée.

## Navigation (3212e59b)

Deux boutons de 108 × 76 px sur le voile, en (46, 362) et (1126, 362), montrent le portrait de la recrue voisine. Leur infobulle donne son nom, et leur nom accessible la direction. Le clic ou les flèches gauche et droite du clavier changent de fiche, y compris d'une page à l'autre. Le bouton d'une direction indisponible est masqué et inactif. Le rang dans la faction (« 12 / 20 ») s'affiche en haut à droite. Échap ou Retour referme le comparatif sur la page de la dernière fiche consultée, et rend le focus à son bouton Comparer.

## Comparaison au renfort choisi (efb656e1)

Le comparatif s'ouvre toujours sur la fiche détaillée (recrue face à son unité de base). Si une autre recrue est choisie pour les missions de la faction, « Comparer à mon renfort » apparaît à côté du retour, avec le portrait du renfort. La vue des renforts :
- compare prix, dégâts directs de base, intervalle et portée au niveau 1, avec leurs écarts et leurs jauges ;
- montre le rôle et la famille de talents de chaque colonne, puis le pied d'état de la recrue consultée ;
- n'affiche ni effets, ni silhouettes, ni la note sur les talents communs.

« Voir la fiche détaillée » revient à la fiche habituelle. La vue choisie suit la navigation. Elle disparaît sur la fiche du renfort lui-même, sur un profil bloqué ou sans choix, et à la réouverture par un bouton Comparer.

## Code

- **`shop_comparison.gd`** (nouveau, déclaré dans les trois listes d'export) : habillage reconstruit à chaque fiche, dans un calque du panneau.
  - `decorate`, `clear` ;
  - écarts : `_delta_boxes` ;
  - lignes d'effets : `_trigger`, `_timeline`, `_slow`, `_mark`, `_loot`, `_aura`, `_wound`, `_profiles`, `_path`, `_veterans` ;
  - pied : `_footer` ;
  - renfort : `_pair_view`, `reference_for` ;
  - jauges et cibles : `_reach`, `_rhythm`, `_cost`, `_power`, `_crowds`.
  - Ses valeurs se lisent dans `Model.ROSTER` et les règles d'achat dans le profil. `path_multipliers`, `pivot_after` et `shot_times` sont comparés au modèle dans le test.
- **`shop_screen.gd`** :
  - `_show_comparison` remplit le tableau et garde son contenu logique dans `comparison_table` ;
  - `_step_comparison` et `_input` gèrent la navigation ; `_toggle_comparison` bascule vers le renfort.
  - L'habillage se retire aussitôt, mais n'est libéré qu'en fin d'image. Le bouton de bascule qui le reconstruit en fait partie : le libérer pendant son propre signal provoquait une erreur de Godot, relevée en rejouant l'atelier de Codex.
- **`shop_catalogue.gd`** :
  - descriptions des quatre recrues du trajet ;
  - rayon d'aura du Prêtre guerrier et de l'Ancien des tribus passé de 3,6 à 4,2 dans les statistiques de la carte. Codex avait relevé l'écart : le combat applique 4,2 depuis la v0.222 et la description le disait déjà. Aucun code ne lisait cette valeur. Le test compare désormais chaque statistique du catalogue au combat.
- **Tests** :
  - nouveau `test_shop_comparison_v325.gd` ;
  - `test_shop_v302.gd`, `test_shop_area_v279.gd` et `test_shop_burn_v278.gd` lisent le contenu du tableau dans `comparison_table`, et contrôlent la place des lignes et des pastilles telle que l'habillage la fixe.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les flèches du clavier et les clics sont vérifiés par événements et signaux, pas par un vrai clavier ni une vraie souris.
- L'échelle des dégâts (80) anticipe les dégâts secondaires, pas encore branchés.

## Contrôles

- **Régression complète** : 210 suites sur 210, 2 182 617 contrôles Godot, 17 tests Python. Le nouveau `test_shop_comparison_v325.gd` compte 15 921 contrôles. Il compare aussi chaque statistique du catalogue à celle du combat ;
- **défauts introduits exprès** : 86, tous détectés. Deux ont d'abord échappé au test : les flèches consommées hors du comparatif, et le retour de « tiers » dans les descriptions. Deux contrôles ont été ajoutés pour eux : de vrais événements clavier envoyés au jeu, et la lecture des descriptions du trajet ;
- **atelier de Codex** « cibles-comparatif-323 », rejoué avec le jeu branché en vérification seule : toutes ses assertions passent (760 couples de renforts, 844 fiches). Les 44 images sont identiques au pixel près à sa maquette rejouée sur la v0.324, avec l'échelle des dégâts à 80. Ce rejeu a révélé la libération du bouton de bascule pendant son propre signal, corrigée ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. La vérification attend désormais « N max. » dans le comparatif. Sur 1 049 captures comparées à la v0.324 :
  - 483 sont identiques et 558 ne diffèrent que par le numéro de version ;
  - 4 changent dans les comparatifs de la boutique ;
  - 4 changent par une image d'animation (gobelin de la prévision, souveraine blessée) ;
- **régression visuelle** sur l'export, bureau caché : 251 captures sans écart.
