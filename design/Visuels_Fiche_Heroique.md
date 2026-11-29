# Habillage de la fiche Héroïque

Habillage validé par le porteur pour le prototype le 29 novembre 2026 (lot 86143952). La fiche « Voir le détail » reprend la bordure ambre de l’encart. Les deux colonnes séparent les traits des champions et les bonus héroïques. Des rangées alternées permettent de suivre une description jusqu’à la bonne entrée. Les nouveautés conservent leur libellé « NOUVEAU » et gagnent un fond plus chaud. Le compteur « N/15 débloqués » se lit en tête de la colonne des bonus.

[Chapitre 11 avec nouveautés](essais/fiche_heroique_v0272/Fiche_heroique_chapitre_11.png) · [Chapitre 20 complet](essais/fiche_heroique_v0272/Fiche_heroique_chapitre_20.png)

## Repères pour le branchement

- Conserver le panneau de 1180 × 720 px en (50, 40), fond #132820, bord #78613d, trait haut de 2 px et angles de 8 px. Titre « Héroïque · chapitre N » en #f8cb88. Garder le rappel des règles sous le titre.
- Positions relatives au panneau. Fond des traits (16, 113, 540, 541), #0e221b, trait haut #526b53. Fond des bonus (572, 113, 592, 541), #17261d, trait haut #a87742. Titres des colonnes en (30, 120) et (586, 120). Séparateurs horizontaux à y = 101 et 658, couleur #574d34.
- Début des entrées à y = 150. Les traits gardent leur pas de 42 px au maximum, leur icône de 22 px en x = 30 et leurs textes en x = 64. Le pas des bonus est la plus petite valeur entre 42 px et 502 px divisés par le nombre d’entrées. Texte en x = 588, titre de 14 px à y + 1, effet de 12 px à y + 16.
- Fonds alternés des traits #162d24 et #10281f, nouveauté #2b3022. Fonds alternés des bonus #1b2c20 et #19291d, nouveauté #302a1b. Conserver les intitulés, règles, infobulles et retours au parcours existants.

## Vérifications

Six captures comparées en v0.272 sur les chapitres 3, 11 et 20. Les changements de pixels restent dans le panneau. Les 40 combinaisons de chapitre et de faction affichent toutes les entrées, dont les 15 bonus du chapitre 20. Les descriptions courtes tiennent dans les colonnes et les bonus gardent leur infobulle. Les suites ciblées de la fiche et de navigation passent (943 contrôles).
