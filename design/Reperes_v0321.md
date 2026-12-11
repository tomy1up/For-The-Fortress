# Bandeau du boss, compte à rebours de l'annonce, décompte suspendu et partenaires de synergie (v0.321)

**Statut.** Le porteur a accepté pour le prototype, le 4 décembre 2026, quatre maquettes de Codex (branche `art/codex`, essais sur la v0.295) :
- **Bandeau du boss** : commit `d56b1ee3`, fiche `Visuels_Bandeau_Boss.md` ;
- **Compte à rebours de l'annonce de vague** : commit `8e5290e7`, fiche `Visuels_Decompte_Vague.md` ;
- **Décompte suspendu entre deux vagues** : commit `18f6bda1`, fiche `Visuels_Pause_Decompte_Vague.md` ;
- **Portraits des partenaires de synergie** : commit `23b43e68`, fiche `Visuels_Portraits_Synergies.md`.

Ces quatre maquettes avaient échappé aux lots de l'écran de mission (v0.295 et v0.296), qui laissaient le bandeau du boss « à l'ancienne ». Elles sont branchées en v0.321, à la suite de la demande du porteur de continuer (10 décembre 2026).

**Aucune règle ni valeur de jeu ne change.** Les repères lisent la partie sans la modifier :
- PV du boss arrondis (v0.303) et perte de la forteresse à son arrivée ;
- secondes du délai avant la vague suivante ;
- pause de ce délai, dans les fenêtres qui la déclenchaient déjà ;
- liens de synergie du modèle.

Les libellés, couleurs et tailles sont ceux des maquettes : habillage de prototype à confirmer.

## Bandeau du boss (d56b1ee3)

![Bandeau du boss en v0.320 et en v0.321 : arrivée fatale, forteresse qui survit, Héroïque](essais/reperes_v0321/Bandeau_boss.png)

- **PV** : « 124 / 600 PV » au lieu de « PV : 124 / 600 », alignés à droite en x = 448, en 14 px (`e3ebdf`), centrés sur la ligne du nom. Si la valeur dépasse 126 px, la taille baisse d'un pixel à la fois jusqu'à 11 px. Aucune mission ne le demande aujourd'hui : la plus large valeur des 200 missions, dans les deux modes, fait 98 px.
- **Cœur** `pv_16` juste avant les PV (21 px avant leur début), à y = 11.
- **Perte** : tour `forteresse_16` en (51, 49), puis « Forteresse −20 PV si le boss passe » en 13 px en (73, 47) : `f3a899` si l'arrivée est fatale, sinon `e3dfc5`.
- **Défaite** : un badge de 77 × 20 px en (371, 46) (fond `503029`, bord `be7967`, « Défaite » en 12 px `ffd2c5`), seulement si la perte atteint les PV restants de la forteresse. Le fond d'alerte du bandeau (v0.280) reste.
- Portrait, nom, jauge et conditions d'affichage ne changent pas.

## Compte à rebours de l'annonce de vague (8e5290e7)

![Annonce pendant le compte à rebours en v0.320 et en v0.321 : vague 2, vague finale](essais/reperes_v0321/Compte_a_rebours.png)

- **Titre** : « VAGUE 2 / 10 » ou « VAGUE FINALE » au lieu de « VAGUE 2 DANS 3 S » ou « FINALE DANS 3 S ». Il est en (60, 8), centré sur 26 px. Pour la finale, le boss suit 16 px plus loin, arrêté à x = 430.
- **Secondes** : un cartouche de 70 × 34 px en (438, 4), avec fond `3c3020`, bord `b4975c` et coins de 5 px. Il affiche « 3 s » en 20 px `ffe2a3`, centré, arrondi à la seconde supérieure comme avant.
- Le cartouche disparaît au départ de la vague. L'annonce de départ retrouve alors ses places d'avant. Apparition dans les cinq dernières secondes, fondu, pictogramme et pause dans les fenêtres : inchangés.

## Décompte suspendu entre deux vagues (18f6bda1)

![Décompte suspendu en v0.320 et en v0.321 : spécialisation, bonus en deux rangées, détail d'un bonus](essais/reperes_v0321/Decompte_suspendu.png)

Tant que le délai avant la vague suivante est en pause, un repère s'affiche dans la fenêtre ouverte. C'est le cas dans la fenêtre de spécialisation et dans la liste ou le détail des bonus acquis (`_countdown_paused`).

| Fenêtre | Place | Condition de reprise |
| --- | --- | --- |
| Spécialisation | 174 × 58 px en (207, 12) | « Reprise à la fermeture » |
| Bonus (liste ou détail) | 200 × 58 px en (852, 20) ; 12 px à gauche de « Fermer » quand ce bouton occupe l'en-tête | « Reprise en fermant les bonus » |

- **Contenu** : deux traits de pause (`bed9ca`), puis « Vague 3 en pause » en 14 px. En dessous, « 15 s restantes » et la condition de reprise, en 11 px.
- **Habillage** : fond `22382f`, bord `628378`, coins de 5 px.
- Le repère ne capte pas la souris.
- Il ne s'affiche ni pour le choix obligatoire d'un bonus ni avant la première vague, où aucun délai ne court.

## Partenaires de synergie (23b43e68)

![Ligne sous le plateau en v0.320 et en v0.321 : un partenaire et un autre à recruter, proximité et spécialisation, pendant la vague](essais/reperes_v0321/Partenaires_synergie.png)

Quand le défenseur sélectionné est lié à d'autres défenseurs, la ligne sous le plateau montre « Synergies », puis un portrait par défenseur lié. Elle remplace « Synergies actives : N · Survolez pour les détails ».
- **Cadres** de 30 × 28 px, à partir de 74 px puis tous les 36 px, avec le portrait en 26 × 26 px.
- **Bordure du cadre** : dorée (`e1bb70`) pour un lien de proximité, bleue (`8cbde0`) pour un lien de spécialisation. Avec les deux liens, le cadre est doré avec un filet bleu en bas.
- **Exemplaires** : deux exemplaires du même type occupent deux cadres.
- **Partenaire à recruter** : « Partenaire à recruter · … » reste écrit 6 px après les portraits.
- **Survol** : la ligne garde son infobulle des synergies.
- **Quand la ligne garde son texte d'avant** : sans lien actif, pendant un aperçu d'amélioration, dans les fenêtres, et après la victoire ou la défaite (les totaux de la mission de la v0.312 s'y affichent).

## Code

- **`mission_marks.gd`** porte les quatre repères :
  - `boss_marks`, `boss_value_size`, `show_boss` ;
  - `countdown_badge`, `place_notice_text`, `show_countdown` ;
  - `pause_badge`, `pause_position`, `show_pause` ;
  - `synergy_partners`, `synergy_row`.

  Leurs valeurs sont reprises telles quelles des maquettes. `panel()` accepte un rayon de coins, et `icon()` pose un pictogramme de 16 px.
- **`main.gd`** les raccorde :
  - `_update_boss_status` ;
  - la branche du compte à rebours de `_update_wave_notice` ;
  - `_set_notice_text`, qui place le titre selon le moment ;
  - `_update_pause_badges` et `_refresh_synergy_row`, appelés par `_update_interface`.

  La ligne de perte du boss est construite à sa nouvelle place. L'instantané de capture `COUNTDOWN_NOTICE_SNAPSHOT` ajoute les secondes du cartouche.
- Aucun nouveau fichier d'exécution.
- **Tests** :
  - nouveau `test_mission_cues_v321.gd` ;
  - `test_boss_status.gd`, `test_hp_v303.gd`, `test_countdown_notice.gd`, `test_readability_v291.gd`, `test_mission_marks_v312.gd`, `test_synergy_slots_v290.gd` et `test_synergy_feedback.gd` attendent le nouveau comportement ;
  - `verify_windows_export.py` attend « VAGUE 2 / 10 » ou « VAGUE FINALE » et « 4 s » ;
  - `visual_regression.py` se relance sur un bureau Windows caché, sauf avec `--visible`.

## Écarts avec les maquettes et limites

- **« 1 s restante »** : la maquette n'a que des cas au pluriel. Le repère de pause met « restante » au singulier pour la dernière seconde.
- **Pictogrammes du bandeau du boss** : le jeu dessine le cœur et la tour avec ses icônes importées. L'atelier de Codex les chargeait depuis le PNG. Sur quelques pixels de bord, les couleurs diffèrent d'un niveau, sans effet visible. Avec les icônes de l'atelier, les images du jeu sont identiques au pixel aux maquettes.
- **Libellés** : ils sont construits comme dans les maquettes (taille posée avant la police, donc au moins 23 px de haut), pour que les textes centrés tombent au même pixel.
- **Survol** : « Survolez pour les détails » disparaît de la ligne quand les portraits s'affichent. L'infobulle reste, mais rien ne l'annonce plus.
- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.

## Contrôles

- Régression complète : 206 suites sur 206, 2 091 859 contrôles Godot, 17 tests Python.
- **Nouveau test `test_mission_cues_v321.gd`** (18 260 contrôles) : il reprend telles quelles les valeurs des quatre maquettes, dans les deux factions.
  - **Bandeau du boss** : les 200 missions en Normal et en Héroïque (valeur la plus large : 98 px). Cinq missions (1, 26, 71, 145, 197) avec plusieurs PV restants et plusieurs états de la forteresse, arrivée fatale ou non. Valeurs géantes construites pour la réduction jusqu'à 11 px.
  - **Compte à rebours** : missions 1 et 197, vitesses 1 et 10, vagues 2 à 10, six temps restants, puis l'annonce au départ.
  - **Décompte suspendu** : spécialisation, liste des bonus, « Fermer » dans l'en-tête, détail d'un bonus, dernière seconde, choix obligatoire et avant la première vague.
  - **Synergies** : les cas de la maquette, puis 72 tirages au hasard sur six missions.
- **Suites adaptées** : `test_boss_status.gd` (172), `test_hp_v303.gd` (4 521), `test_countdown_notice.gd` (66), `test_readability_v291.gd` (289 575), `test_mission_marks_v312.gd` (10 051), `test_synergy_slots_v290.gd` (7 934), `test_synergy_feedback.gd` (123). `verify_windows_export.py` attend le nouveau titre et le cartouche.
- **Défauts introduits exprès** : 90. Le premier passage en a détecté 85. Le centrage de « Défaite » n'était pas contrôlé : il l'est maintenant, et ce défaut est détecté. Les quatre autres ne peuvent rien changer en partie :
  - la pause du délai découle déjà des fenêtres ouvertes ;
  - pendant le choix obligatoire, le délai ne court pas ;
  - le délai n'est jamais négatif entre deux vagues d'une mission lancée ;
  - rien n'est ajouté aux fenêtres après le repère, qui reste au premier plan.
- **Comparaison aux maquettes** : les quatre ateliers de Codex, rejoués avec le jeu branché dans les deux factions, donnent 55 images sur 60 identiques au pixel près à ses maquettes rejouées sur la v0.320.
  - Les quatre images « avant » du bandeau du boss diffèrent d'un niveau de couleur sur 2 à 12 pixels de bord du cœur et de la tour, à cause des icônes importées. Avec les icônes de l'atelier, elles sont identiques.
  - La vague lancée de la mission 197 ne diffère que dans le bandeau du boss, qui suit maintenant sa maquette.
- **Paquet Windows** : 1 050 cas sans erreur, 1 219 contrôles de sources. Sur 1 049 captures comparées à la v0.320 :
  - 469 sont identiques ;
  - 523 ne changent que par le numéro de version ;
  - 47 montrent les portraits des partenaires sous le plateau, dont 2 avec le nouveau bandeau du boss ;
  - 4 autres montrent le nouveau bandeau du boss ;
  - 4 montrent le cartouche des secondes ;
  - 2 ne diffèrent que par une image d'animation d'un ennemi ou du souverain. C'est aussi le cas de 2 des 47 captures des synergies. Ces quatre captures variaient déjà entre la v0.319 et la v0.320.
- **Régression visuelle du combat sur le jeu exporté** : 251 captures. 99 changent, sans rien ailleurs que les nouveaux repères : 71 par les portraits des partenaires, 10 par le bandeau du boss, 18 par les deux. Leurs références (119 images, 47 scénarios) sont mises à jour, puis confirmées par une nouvelle passe complète : 251 captures, aucun écart. Les trois premières passes ont ouvert des fenêtres du jeu sur l'écran du porteur, faute d'avoir été lancées sur le bureau caché. Depuis cette version, `visual_regression.py` s'y relance seule (`--visible` pour l'écran). La passe finale n'a ouvert aucune fenêtre.
