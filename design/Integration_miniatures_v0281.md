# Intégration des miniatures de campagne (v0.281)

**Statut.** Dessins validés par le porteur pour le prototype, notés par Codex dans ses fiches (30 novembre 2026) ; intégration demandée par le porteur le 30 novembre 2026 (« Oui, intègre-les »). Guide commun de Codex : `Visuels_Miniatures_Campagne.md`.

| Missions | Ce que montre la miniature | Lot validé | Fiche |
| --- | --- | --- | --- |
| Toutes | Entrées numérotées, aux couleurs de la prévision (cartes à plusieurs entrées) | 23a9e06b | `Visuels_Entrees_Miniatures.md` |
| Toutes | Forteresse de la faction jouée, reliée à la fin du trajet | cf3b540c | `Visuels_Forteresses_Miniatures.md` |
| 1 | Rivière et pont de la Vallée du Gué | 7d089fe2 | `Visuels_Miniature_Gue.md` |
| 1 à 20 | Quatre pièces : pins, rochers, végétaux | 7b2af900 | `Visuels_Miniatures_Decors_Gue.md` |
| 21 à 40 | Une à trois pièces : pins et rochers | f5e7b7a9 | `Visuels_Miniatures_Ardoises.md` |
| 41 à 60 | Bassins du plateau, roseaux, saules, ruines | 5f183bd2 | `Visuels_Miniatures_Decors_Marais.md` |
| 51 à 60 | Tronçons inondés en cyan, avec leur légende | d370a41b | `Visuels_Miniatures_Marais.md` |
| 61 à 80 | Cendres et trois pièces | 7d1b55d6 | `Visuels_Miniatures_Volcan.md` |
| 81 à 100 | Trois pièces du camp adverse | f61811e7 | `Visuels_Miniatures_Citadelles.md` |
| 101 à 120 | Sable et trois pièces (sphinx, pyramide) | 3c6a8f88 | `Visuels_Miniatures_Desert.md` |
| 121 à 140 | Strates et trois pièces | 4cd35b24 | `Visuels_Miniatures_Mines.md` |
| 141 à 160 | Falaises suspendues et nuages | 2e72cdaf | `Visuels_Miniatures_Iles.md` |
| 161 à 180 | Mer, falaises et écume | f052440c | `Visuels_Miniatures_Littoral.md` |
| 181 à 200 | Trois pièces | 2a360986 | `Visuels_Miniatures_Necropole.md` |

## Remarques

- **Aucune image nouvelle** : la miniature réduit les calques et les pièces déjà employés en combat, la forteresse et la citadelle comprises.
- **Code** : la miniature sort de `campaign_screen.gd` pour un script à elle, `scripts/campaign_miniature.gd` (déclaré dans les trois listes d'export). Les textures réduites sont partagées entre les miniatures (clé : source, taille, miroir ou recadrage).
- **Fidélité à l'essai** : les 400 miniatures (200 missions, deux factions) ont été rendues côte à côte avec la copie d'essai de Codex. Écart le plus grand : un niveau de couleur sur 255, sur 22 pixels au plus ; il vient de la position à l'écran.
- Les tracés, les emplacements et les règles ne changent pas. Seules les missions 51 à 60 ajoutent une mention à la légende (« Zones inondées »).

## Contrôles

- Régression complète : 168 suites sur 168, 316 208 contrôles Godot, 17 tests Python. Nouveau test `test_campaign_miniature_v281.gd` (14 837 contrôles) : sur les 200 missions et dans les deux factions, aucune pièce ne recouvre la route, une entrée, un emplacement, la forteresse ou une autre pièce ; nombre de pièces par décor, 22 tronçons inondés, 277 entrées numérotées, citadelle du camp adverse.
- Aucun fichier de règles n'est modifié : `campaign_screen.gd` et le nouveau `campaign_miniature.gd` seulement dans les scripts.
- Les 400 miniatures rendues à côté de l'essai de Codex : un niveau de couleur sur 255 d'écart au plus, sur 22 pixels au plus.
- Paquet Windows vérifié : 1 050 cas et 827 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 159 captures, 151 identiques ; les 8 autres sont des écrans de campagne dont seule la miniature change ; références renouvelées puis recontrôlées 8 sur 8. Écran de campagne regardé sur six missions et dix-huit miniatures à taille native.
- Aucun essai en jeu par le porteur à ce stade.
