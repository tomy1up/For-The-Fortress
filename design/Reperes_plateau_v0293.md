# Neuf repères de plateau (v0.293)

**Statut.** Dessins de Codex, acceptés par le porteur pour le prototype le 1er décembre 2026 (d'après la boîte aux lettres de Codex). Branchement demandé par le porteur le même jour : « Oui, branche-les ».

**Entrées**

- **Une entrée** : une flèche dorée au départ de la route remplace « ENTRÉE ».
- **Plusieurs entrées** : un cartouche avec le numéro et l'effectif (« 2 │ ×3 ») remplace « ENTRÉE 2 / 3 ennemis » ; en combat, le numéro seul. Le filet plus épais marque l'entrée la plus chargée, au lieu de « PRINCIPALE ». Une flèche de la même couleur marque chaque départ. Le cartouche se remplit au survol, ou quand l'ennemi inspecté vient de cette entrée.

**Forteresse**

- **Jauge** à ses pieds dès le premier PV perdu, au lieu de « FORTERESSE », « ENDOMMAGÉE » ou « EN DANGER ». Elle change de couleur à 50 % et à 25 %.
- **Bulle de perte** plus courte : « −1 PV », et « −3 PV · 2 passés » quand plusieurs ennemis sont passés. Elle se décale à son apparition pour ne pas couvrir la barre d'un ennemi, puis ne bouge plus.

**Cases**

- **Synergie** : un liseré cyan entoure la case compatible, visible même derrière un défenseur.
- **Touches 1 à 6** : un cartouche en forme de touche, relié à la case ; il se place à côté si un défenseur occupe sa place.
- **Pastille de niveau** : dégagée de la forteresse en mission 122, seul endroit où elle la cachait.

**Ennemis**

- **Barre de vie** atténuée tant qu'un ennemi ordinaire est indemne ; vive dès qu'il est blessé.

**Aucune règle ni valeur ne change.**

![Entrées et forteresse, avant et après](essais/reperes_plateau_v0293/Entrees_et_forteresse.png)

![Cases et barres, avant et après](essais/reperes_plateau_v0293/Cases_et_barres.png)

## Dessins repris

| Repère | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Liseré de la case de synergie | 3d0ff098 | `Visuels_Liens_Synergies.md` |
| Pastille de niveau en mission 122 | 6ef37219 | `Visuels_Profondeur_Plateau.md` |
| Touches des cases | 1fe19d92 | `Visuels_Numeros_Clavier.md` |
| Flèche d'entrée unique | 17714000 | `Visuels_Fleche_Entree_Unique.md` |
| Cartouches d'entrées multiples | 99264595 | `Visuels_Reperes_Entrees_Multiples.md` |
| Jauge de la forteresse | 151a309b | `Visuels_Jauge_Forteresse.md` |
| Bulle courte | d0a23898 | `Visuels_Perte_PV_Compacte.md` |
| Décalage de la bulle | 86ab4ed6 | `Visuels_Perte_PV_Compacte.md` |
| Barres des ennemis indemnes | 96a0b974 | `Visuels_Jauges_Ennemis.md` |

Formes, tailles et couleurs suivent ces fiches. Aucun fichier d'image : tout est dessiné par le code.

## Écarts avec les maquettes

- **Touches** : deux cartouches ne peuvent plus se recouvrir. Avec la seule règle de la maquette, quatre cas sur les armées essayées. Chaque case prend maintenant la première place libre de défenseurs et de cartouches déjà posés.
- **Pastille** : la nouvelle place ne sert que si les trois anciennes sont cachées par la forteresse. Avec une règle plus large, quatre autres missions (58, 65, 175 et 192) changeaient sans raison.

## Limites

- **Touches** : sur 9 600 cas (200 missions, deux factions, quatre armées), 612 (6 %) n'ont aucune place libre ; le cartouche passe alors sur un défenseur. Pour 26 cases, il passe sur la case voisine : le trait indique à laquelle il appartient.
- **Flèches** : sous les unités, comme le chemin. Un ennemi qui entre la recouvre un instant ; « ENTRÉE » restait au-dessus (v0.288).
- **Barres atténuées** : profils 0 à 5 seulement. Champions, ennemis à bouclier et attaquants propres aux biomes gardent la barre vive, comme dans la maquette.

## Doublons

Deux informations sont maintenant à deux endroits :

- **PV de la forteresse** : jauge sous le bâtiment, et nombre avec barre dans le panneau de gauche.
- **Effectif par entrée** : cartouche sur la carte (« 2 │ ×3 »), et « Entrée 2 · 3 » dans la prévision. Le panneau reste utile quand la vague compte plusieurs groupes ; avec un seul groupe, il répétait la carte : étiquettes retirées dans ce cas en v0.294, décision du porteur (« Oui, allège-la », `Prevision_un_groupe_v0294.md`).

## Code

- `valley_view.gd` : `entrance_arrow`, `entry_label_layouts` et `entry_label_filled`, `fortress_gauge_area`, `fortress_gauge_fill` et `fortress_gauge_visible`, `breach_text` et `breach_shift`, `enemy_bar_color`, `keycap_places`, `level_badge_spot`. `fortress_caption` est supprimée.
- `main.gd` : les instantanés de contrôle lisent le numéro, l'effectif et l'entrée principale, et la largeur de la jauge.

## Contrôles

- Régression complète : 177 suites sur 177, 723 151 contrôles Godot, 17 tests Python. Nouveau test `test_board_markers_v293.gd` (41 924 contrôles) : flèches, cartouches et pastilles sur les 200 missions, places des touches avec quatre armées, jauge et bulle mesurées sur les données, barres selon le profil, place de la bulle comparée aux sept places possibles. 55 défauts introduits exprès, tous détectés. Neuf anciens tests et la vérification du paquet suivent les nouveaux repères.
- **Combat inchangé** : 134 parties (1 290 vagues, Normal et Héroïque, deux factions) rejouées avec les mêmes graines dans la v0.292 et la v0.293 donnent exactement le même journal, le même or, les mêmes PV et le même rapport.
- Paquet Windows vérifié : 1 050 cas et 835 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, les panneaux sont identiques à la v0.292 (numéro de version à part) et le plateau change sur 521. Six captures du paquet regardées.
- Comparaison visuelle sur le jeu exporté : 239 captures changées sur 251 ; les changements sont limités aux entrées, à la forteresse et aux barres de vie. Renouvelées, puis 251 sur 251 au recontrôle.
- Affichage aussi rapide qu'en v0.292 : dessin de l'écran en 0,60 ms en combat (0,57 avant), 0,36 en préparation (0,35 avant).
- 40 écrans rendus à taille de jeu (missions 2, 77, 122, 123, 124 et 145, deux factions), comparés aux captures de Codex.
- Aucun essai en jeu par le porteur à ce stade.
