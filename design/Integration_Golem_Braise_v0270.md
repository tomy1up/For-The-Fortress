# Silhouettes du Golem de magma et de la Braise (v0.270)

**Statut.** Silhouettes de Codex (lot `419f6446`) validées par le porteur le 28 novembre 2026 (validation `31c1d9cf`, relayée par Codex). Intégration seulement : aucune règle de jeu ne change.

La marche du Golem (`1017fedb`) attend l'avis du porteur et n'est pas intégrée. L'éclatement du Golem, la course et l'élimination de la Braise restent à produire. Fiche de Codex : `design/Visuels_Golem_Braise.md`.

## Ce qui change

| Attaquant | Avant | Maintenant |
| --- | --- | --- |
| Golem de magma (`enemy.neutral.magma_golem`, profil 14) | Silhouette du Colosse de la Horde, teintée en orange | `golem_de_magma_v001.png`, cadre 680 × 466, ancre (344 ; 466), hauteur 38 px avant échelle, sans teinte |
| Braise (`enemy.neutral.ember`, profil 15) | Silhouette du Grouillant, teintée en orange | `braise_v001.png`, cadre 585 × 580, ancre (323 ; 580), hauteur 40 px avant échelle, sans teinte |

- Les réglages sont ceux de la fiche de Codex. Les mêmes images servent aux deux factions.
- Les silhouettes se retournent selon la direction de la route, comme les autres attaquants fixes.
- Les portraits de la prévision de vague et de l'éclaireur perdent aussi leur teinte.

## Technique

- **Rendu** (`enemy_art.gd`) : textures et cadres des deux identifiants ; teintes provisoires retirées de `PLACEHOLDER_TINTS`.
- **Paquet** : les deux PNG et leurs fichiers `.import` sont déclarés dans les trois listes d'export.
- **Test** (`test_biome_attackers.gd`) : les profils 13 à 15 ont une silhouette de Codex sans teinte ; les profils 16 à 18 gardent leur silhouette provisoire teintée.

## Contrôles

- **Tests ciblés** : `test_enemy_art.gd` (267 contrôles), `test_biome_attackers.gd` (974), `test_heroic_recalls.gd` (2 394), `test_eruption_chapter.gd` (3 820).
- **Captures en combat** depuis les sources (bureau caché) : missions 71 et 74, vague 4, Alliance et Horde, de 10 à 24 s. Le Golem se lit nettement sur le plateau sombre et se retourne dans les virages. Les deux Braises nées à sa mort sont visibles, petites et orange vif.

## Limites

- Les deux Braises naissent au même point et se recouvrent au départ. Codex le traitera avec l'animation d'éclatement.
- Le Golem reste une silhouette fixe tant que sa marche n'est pas validée.
