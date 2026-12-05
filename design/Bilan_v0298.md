# Bilan de partie : repères visuels (v0.298)

**Statut.** Maquettes de Codex acceptées par le porteur : chiffres clés, composition des dégâts et PV de la forteresse le 3 décembre 2026 ; vagues jouées par défenseur, frise des pertes, sort du boss et arrivées par entrée le 5 décembre 2026. Pictogramme de la bourse (`po_24`, lot 5B) validé le 2 décembre 2026. Branchement demandé par le porteur le 5 décembre 2026 : « Oui, lot 3 ».

Lot 3 « Bilan » de la revue de lisibilité ; lot 1 « Écran de mission » : v0.295 et v0.296, lot 2 « Bonus » : v0.297 ([fiche](Pictogrammes_bonus_v0297.md)).

- **Essentiel, chiffres clés** : chaque tuile porte un pictogramme dans un cadre de 36 px (forteresse, ennemis, or ; bourse pour les PO) et ses textes se décalent à droite. Sous la forteresse, une jauge de PV : verte pleine, olive entamée, orange avec un cadre rouge à un quart ou moins, vide à zéro. Le versement de PO est vert quand la partie en rapporte, gris sinon.
- **Essentiel, frise des pertes** : une barre par vague, hauteur proportionnelle aux PV perdus au combat ; la plus forte perte est plus claire, un point marque la première vague entamée, un tiret les vagues non jouées. Un clic ouvre l'onglet Vagues sur la vague choisie. Le total remplace l'ancienne phrase et l'ancien bouton.
- **Essentiel, sort du boss** : portrait du boss de la faction adverse, son nom et une pastille d'état (Éliminé, Forteresse atteinte, Encore en chemin, Vague 10 non atteinte, Pas encore apparu, Issue inconnue). Les PV restants s'affichent quand il a atteint la forteresse ou reste en chemin ; le portrait est atténué tant qu'il n'a pas paru.
- **Arrivées par entrée** : pastilles à la couleur de chaque entrée avec le nombre d'ennemis arrivés à la forteresse, dans la tuile des ennemis (toute la partie) et sous le tableau des vagues (« À la forteresse », vague choisie). Rien sur les cartes à une seule entrée.
- **Vagues, PV de la forteresse** : la colonne « PV perdus » devient « PV forteresse », avec un cœur. Chaque vague montre la perte au combat (−N, trait rouge) et, s'il y en a, les PV rendus pendant la vague (+N, trait vert dessous). Toutes les vagues partagent la même échelle ; l'infobulle de l'intitulé donne la valeur d'un trait complet.
- **Défenseurs** : la colonne « Vagues » devient dix cases numérotées (pleine : présent, vide : absent, ocre : défenseur vendu, tiret : vague non relevée). La barre des PV retirés se partage en trois couleurs (dégâts directs, explosions et rebonds, dégâts sur la durée), avec une légende sous le tableau.

**Aucune règle ni valeur ne change.** Les chiffres viennent des mêmes relevés de partie ; le rapport exporté est inchangé.

![Essentiel, avant et après](essais/bilan_v0298/Essentiel.png)

![Vagues, avant et après](essais/bilan_v0298/Vagues.png)

![Défenseurs, avant et après](essais/bilan_v0298/Defenseurs.png)

![Sort du boss, quatre cas](essais/bilan_v0298/Boss.png)

## Maquettes reprises

| Élément | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Chiffres clés de l'Essentiel | 72d04170 | `Visuels_Bilan_Essentiel.md` |
| Composition des dégâts | c4d3ae91 | `Visuels_Bilan_Defenseurs.md` |
| PV de la forteresse par vague | d19edcc8 | `Visuels_Bilan_PV.md` |
| Vagues jouées par défenseur | d2ce8f95 | `Visuels_Presence_Defenseurs_Bilan.md` |
| Frise des pertes | 2b0f26cb | `Visuels_Frise_Pertes_Bilan.md` |
| Sort du boss final | 47de8103 | `Visuels_Boss_Bilan_Essentiel.md` |
| Arrivées par entrée | c9b280ff | `Visuels_Arrivees_Bilan.md` |
| Pictogramme de la bourse (`po_24.png`) | 027a146d | `Visuels_Icones_5B.md` |

Seul `po_24.png` est repris du lot 5B ; le reste du lot attend le lot 4 « Menus et campagne ». **Pas dans ce lot** : « Résultat de chaque vague » (286261e8), en attente d'avis du porteur.

Réglages des maquettes : tuiles, cadre de 36 px à (16, 35), textes à x = 64 avec 80 px de marge, titres réduits de 16 px jusqu'à 12 px s'ils ne tiennent pas (valeurs en 30 px) ; jauge de 8 px à 88 px du haut de la carte, 2 px au minimum dès qu'il reste des PV. PV de la forteresse, zone de 116 × 25 px, traits de 76 px au plus et de 2 px au moins, intitulé décalé de 21 px. Composition, barre de 150 px, parts arrondies en cumulé pour que leur somme tombe juste. Présence, cases de 7 × 10 px au pas de 8,6 px. Frise, boutons de 55 × 72 px au pas de 61 px, barres de 33 px au plus. Arrivées, pastilles de 60 × 19 px au pas de 66 px.

## Écarts avec les maquettes

- **Deux maquettes se recouvrent dans la tuile des ennemis** : la ligne compacte de 72d04170 (« Entrée 1 · 0 / … ») et les pastilles de c9b280ff, plus récentes. Les pastilles l'emportent ; la ligne reste là, transparente, pour garder son infobulle (le texte complet), et disparaît sur les cartes à une seule entrée.
- Comparaison zone par zone avec les captures « après » de Codex, dans les mêmes états : 82 zones sur 100 identiques au pixel. Les 18 autres : la tuile à trois entrées (les pastilles au lieu de la ligne compacte, voir ci-dessus) ; 13 à 18 px sur les bords des pictogrammes des tuiles et 9 px sur le cœur de la colonne PV, d'un niveau de couleur (un pixel de 10 niveaux sur `ennemis_24`) : le jeu lit les images importées, les scripts de Codex les PNG bruts. Invisible à taille de jeu.

## Limites

- Après « Exporter le rapport », la ligne d'état s'affiche à environ 2 px sous la légende des dégâts : pas de chevauchement, mais serré. À juger en jeu ; signalé à Codex.
- « Résultat de chaque vague » (286261e8) n'est pas branché : la colonne Résultat garde son texte.
- Vérifié en 1280 × 800 seulement ; pas encore essayé en jeu par le porteur.

## Code

- `summary_marks.gd` (nouveau, déclaré dans les trois listes d'export avec `po_24.png`) : réglages des maquettes et contrôles dessinés (`TileMark`, `HealthTrack`, `FortressMarks`, `Composition`, `Timeline`, `WaveBar`, `RouteBadges`), qui ne captent pas la souris et ne se redessinent que si leur valeur change.
- `main.gd` : construction dans `_build_run_summary`, remplissage dans `_populate_run_summary`, `_populate_performance` et `_populate_essential_summary` ; nouvelles fonctions `_fit_summary_tiles` (mise en page des tuiles, gardée en cache car le bilan se rafraîchit à chaque image), `_fill_summary_loss_chart`, `_open_summary_loss_wave`, `_fill_summary_boss`, `_show_route_badges`. Les anciennes barres de pertes de l'onglet Vagues disparaissent.

## Contrôles

- Régression complète : 182 suites sur 182, 1 015 820 contrôles Godot, 17 tests Python. Nouveau test `test_summary_marks_v298.gd` (2 231 contrôles) : réglages des maquettes (pictogrammes, teintes, libellés, pas et tailles) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue ; scénarios de Codex rejoués dans les deux factions et comparés à ses relevés (PV et cadres des tuiles, largeurs des trois parts de dégâts, pertes, soins et échelle de chaque vague) ; jauge et versement de PO dans cinq états ; frise des pertes (égalité, défaite, partie sans perte, sans relevé, victoire) et ouverture de la vague au clic ; vagues jouées (partie complète avec vente et rachat, partie courte, aucun défenseur) ; six états du boss et arrondi de ses PV ; arrivées sur des cartes à une, deux et trois entrées ; bilan rafraîchi à chaque image sans refaire la mise en page ; l'affichage ne change ni le rapport ni le profil ; déclarations dans les trois listes d'export. `test_pictures_v292.gd` adapté : les barres de pertes de l'onglet Vagues laissent la place à la colonne « PV forteresse ».
- **Défauts introduits exprès** : 57, dont 55 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les deux autres : police minimale de 10 px au lieu de 12 (aucun titre de tuile ne descend sous 14 px dans les cas essayés) et image de tuile jamais dessinée (le test tourne sans rendu ; le dessin est vérifié par les écrans de contrôle et les captures du paquet).
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.297 et en v0.298.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 167 contrôles de sources (3 de plus : le script, l'image de la bourse et son fichier d'import), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 545 changent : 494 seulement par le numéro de version affiché, 49 dans le bilan (Essentiel, Vagues, Défenseurs, rapports et progression, dans les deux factions), 2 par une variation d'animation sans lien avec ce lot (fondu d'un ennemi, 43 px ; un pixel isolé).
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 identiques aux références (elles montrent les défenseurs en combat, pas le bilan) ; aucune référence renouvelée.
- Écrans de contrôle rendus à taille de jeu dans les mêmes états que les captures « après » de Codex, dans les deux factions : 82 zones sur 100 identiques au pixel, écarts expliqués plus haut. Captures du paquet regardées (Essentiel en victoire, en défaite, sauvegarde en attente et sans PO ; Vagues avec soins et à trois entrées ; Défenseurs après l'export du rapport). Planches avant/après dans `design/essais/bilan_v0298/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
