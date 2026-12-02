# Prototype v0.293 — Repères de plateau

Dessins de Codex, acceptés par le porteur.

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

Fiche : `design/Reperes_plateau_v0293.md`.

## Contrôles

- Régression complète : 177 suites sur 177, 723 151 contrôles Godot, 17 tests Python. Nouveau test `test_board_markers_v293.gd` (41 924 contrôles) : flèches, cartouches et pastilles sur les 200 missions, places des touches avec quatre armées, jauge et bulle mesurées sur les données, barres selon le profil, place de la bulle comparée aux sept places possibles. 55 défauts introduits exprès, tous détectés. Neuf anciens tests et la vérification du paquet suivent les nouveaux repères.
- **Combat inchangé** : 134 parties (1 290 vagues, Normal et Héroïque, deux factions) rejouées avec les mêmes graines dans la v0.292 et la v0.293 donnent exactement le même journal, le même or, les mêmes PV et le même rapport.
- Paquet Windows vérifié : 1 050 cas et 835 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, les panneaux sont identiques à la v0.292 (numéro de version à part) et le plateau change sur 521. Six captures du paquet regardées.
- Comparaison visuelle sur le jeu exporté : 239 captures changées sur 251 ; les changements sont limités aux entrées, à la forteresse et aux barres de vie. Renouvelées, puis 251 sur 251 au recontrôle.
- Affichage aussi rapide qu'en v0.292 : dessin de l'écran en 0,60 ms en combat (0,57 avant), 0,36 en préparation (0,35 avant).
- 40 écrans rendus à taille de jeu (missions 2, 77, 122, 123, 124 et 145, deux factions), comparés aux captures de Codex.
- Aucun essai en jeu par le porteur à ce stade.
