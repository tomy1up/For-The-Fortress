# Pictogrammes des bonus : offres et bonus acquis (v0.297)

**Statut.** Lot 5C de Codex (13 effets en 24 et 32 px, 26 pastilles de 16 px) validé pour le prototype par le porteur le 2 décembre 2026 ; maquettes de branchement des offres et des bonus acquis acceptées le 3 décembre 2026. Branchement demandé par le porteur le 5 décembre 2026 : « Oui, lot 2 ».

Lot 2 « Bonus » de la revue de lisibilité ; le lot 1 « Écran de mission » est la v0.295 et la v0.296 ([fiche](Ecran_mission_v0296.md)).

- **Offres de bonus** : une rangée de pictogrammes entre le nom et les chiffres. Le pictogramme principal repère l'effet (dégâts, cadence, portée, or, prix des recrues…), une pastille dans le coin de la case précise la condition (défenseurs de niveau 3 ou 4, ennemis lourds, par vague…), une flèche rouge vers le bas marque la statistique réduite d'une contrepartie (Tir tendu : la flèche est sur l'épée). Les chiffres descendent de 12 px (y = 230) et gardent 74 px.
- **Bonus acquis** : les mêmes motifs, en colonne de 24 px à gauche des chiffres, une ligne par effet. Les chiffres et la portée se décalent de 40 px (59 px pour Pluie de feu, dont les cibles et le rayon sont côte à côte). Titres, portraits des bénéficiaires et boutons gardent leur place.
- **Détail d'un bonus** : la bande disparaît avec la carte, comme dans la maquette.

**Aucune règle ni valeur ne change.** Les textes des cartes sont les mêmes ; seuils et règles propres à chaque faction restent écrits.

![Offres, avant et après](essais/bonus_v0297/Offres.png)

![Bonus acquis, quatre cartes](essais/bonus_v0297/Bonus_acquis.png)

![Bonus acquis en Héroïque, sept cartes](essais/bonus_v0297/Bonus_acquis_heroique.png)

## Maquettes reprises

| Élément | Lot de Codex | Fiche (branche `art/codex`) |
|---|---|---|
| Icônes de bonus 5C (52 PNG) | 8abc277e | `Visuels_Icones_5C.md` |
| Pictogrammes dans les offres | 59d35040 | `Visuels_Offres_Bonus.md` |
| Pictogrammes dans les bonus acquis | 0b82e30d | `Visuels_Bonus_Acquis.md` |

Associations : manifeste `design/icones_interface.json` (75 bonus, deux factions). Le dossier `design/` n'étant pas exporté, elles sont recopiées dans `bonus_icons.gd` ; le test vérifie qu'elles restent identiques au manifeste. Quatre bonus changent de motif côté Horde (rebond au lieu d'explosion, malédiction au lieu de brûlure).

Réglages des maquettes : offre, bande à 18 px du bord et 59 px du haut de la carte, cases de 32 px au pas de 45 px, or natif de 24 px centré dans sa case, pastille à (20, 20) dans la case qualifiée (4 px de débord) ; bonus acquis, motifs de 24 px au pas de 28 px, pastille à (13, 13). La pastille de condition accompagne le premier effet ; chaque contrepartie porte la flèche ; Pacte de sang (H-12) n'a que la flèche sur la tour, son déclenchement par vague étant écrit sur la ligne de perte de PV. Police des chiffres : 25 px dans une offre, réduite jusqu'à 22 px pour les plus longs ; 19 px (17 dans les cartes étroites) dans les bonus acquis, réduite si besoin ; portée des bonus acquis réduite si elle ne tient pas au-dessus des portraits (jamais nécessaire dans les présentations essayées).

## Écarts avec les maquettes

- Aucun dans les cartes : mes écrans de contrôle, dans les mêmes états que les 18 captures de Codex, sont identiques au pixel près dans la bande, les chiffres et la portée. Les seules différences sont les portraits des bénéficiaires (portraits cadrés depuis la v0.295, silhouettes dans la maquette sur la v0.294) et le focus des boutons.
- Tailles de police des chiffres identiques aux mesures de Codex : offres 156 à 25 px, 4 à 24, 4 à 23, 4 à 22 (168 présentations) ; bonus acquis 484 à 19 px, 412 à 17, 28 à 16, 30 à 15, 18 à 14, 16 à 13 (988 présentations).
- Une précision technique sans effet visible : la limite de la portée d'un bonus acquis sans bénéficiaire est le bouton du détail (la maquette lisait la position d'un portrait caché).

## Limites

- Pictogrammes sans infobulle (comme dans la maquette) : la lecture fine reste dans le texte de la carte et dans son détail.
- La fiche de chapitre héroïque, qui reprend ces pictogrammes, attend le lot 4 « Menus et campagne ». Les maquettes du 5 décembre sur les bonus acquis (état du Dernier souffle, protections de la forteresse ; versements d'or encore en attente d'avis) ne font pas partie de ce lot.
- Vérifié en 1280 × 800 seulement ; pas encore essayé en jeu par le porteur.

## Code

- `bonus_icons.gd` (nouveau, déclaré dans les trois listes d'export avec les 52 PNG) : associations par code et par faction, `layout` (images et rectangles des deux maquettes), `extent`, `text_inset`, classe `Strip` (bande dessinée, ne capte pas la souris, rien à refaire sans changement).
- `main.gd` : une `Strip` par carte, enfant de la carte ; `_update_bonus_panel` place la bande, décale les chiffres et la portée des bonus acquis, et ajuste leurs hauteurs.

## Contrôles

- Régression complète : 181 suites sur 181, 1 010 952 contrôles Godot, 17 tests Python. Nouveau test `test_bonus_icons_v297.gd` (18 903 contrôles) : associations identiques au manifeste de Codex pour les 75 bonus et les deux factions ; règles de pose des deux maquettes (pas des cases et de la colonne, pastilles, flèches, or centré, Pluie de feu) et présence de chaque image à sa taille ; les 75 offres par trois dans les deux factions (168 présentations) et de trois à huit bonus acquis (988 présentations), avec les mêmes tailles de police des chiffres que les mesures de Codex ; ouverture du détail et retour (bande cachée, focus rendu) ; passage des bonus acquis aux offres et d'une faction à l'autre ; déclarations dans les trois listes d'export. Aucune ancienne suite à adapter.
- **Défauts introduits exprès** : 44, dont 41 détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Les trois autres : images jamais dessinées (le test tourne sans rendu ; le dessin est vérifié par les écrans de contrôle et les captures du paquet) et deux hauteurs de chiffres (78 px dans les offres ; anciennes hauteurs dans les bonus acquis) qui donnent les mêmes tailles de police sur tout le catalogue.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.296 et en v0.297.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 164 contrôles de sources (105 de plus : le script et les 52 images avec leurs fichiers d'import), sur un bureau caché (aucune fenêtre sur l'écran du porteur). Sur 1 049 captures, 505 changent : 492 seulement par le numéro de version affiché, 9 dans les cartes de bonus (offres, bonus acquis, comparaisons des deux factions), 4 par une variation d'animation sans lien avec ce lot (fondu d'un ennemi, drapeau de la forteresse ; de 3 à 43 px).
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 identiques aux références (elles montrent les défenseurs en combat, pas le panneau des bonus) ; aucune référence renouvelée.
- Écrans rendus à taille de jeu et regardés, dans les deux factions et dans les mêmes états que les 18 captures de Codex (trois groupes d'offres, de trois à huit bonus acquis) : identiques au pixel près dans la bande, les chiffres et la portée ; seuls les portraits des bénéficiaires et le focus des boutons diffèrent. Captures du paquet regardées (offres de la Horde, bonus acquis). Planches avant/après dans `design/essais/bonus_v0297/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
