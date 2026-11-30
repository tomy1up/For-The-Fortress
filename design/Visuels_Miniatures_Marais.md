# Tronçons inondés dans les miniatures des marais

Proposition du 30 novembre 2026, essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (d370a41b), à brancher.

![Avant-après des miniatures à taille de jeu](essais/miniatures_marais_v0275/Miniatures_marais_avant_apres.png)

[Écran complet du Carrefour des Eaux](essais/miniatures_marais_v0275/Mission_58_ecran_complet.png)

## Dessin essayé

Les portions immergées sont bleu-vert et la légende les identifie au bas de la miniature. Au Carrefour des Eaux, les deux branches bleues se rejoignent au croisement et le trajet central reste couleur chaussée de part et d’autre. Les bassins décoratifs gardent leur quadrillage.

- Dans `CampaignScreen.TerrainPreview`, reprendre l’origine et l’échelle de `geometry()`. Pour chacun des intervalles `flooded`, suivre uniquement la route portant cet identifiant. Sur une carte à route unique, utiliser le chemin de la carte.
- Interpoler les deux bornes le long du tracé avec `Routes.position_at()`. Ajouter les sommets du chemin strictement compris dans l’intervalle, puis appliquer la projection de la miniature. Dessiner la chaussée, les tronçons inondés, puis les emplacements, les entrées et la forteresse. Le fond bleu-vert #225E65 fait 5 px, le trait intérieur #83C7C6 fait 2,8 px. Les passages communs aux branches peuvent partager une seule polyligne.
- Ajouter à la légende actuelle un trait cyan de 10 px suivi de « Zones inondées » en corps 12 (#B7D5D0). Centrer la ligne complète. Sur les cartes sans intervalle inondé, conserver la légende habituelle.

## Contrôles

Vingt captures couvrent les missions 50, 51, 55, 58 et 60 dans les deux factions. La mission 50 sert de témoin sans tronçon inondé. Les pixels de son écran concordent avant et après. Les changements des quatre autres cartes restent dans la miniature. Le terrain sélectionné, le profil isolé et les états de progression concordent entre les deux versions.

Les 22 intervalles des missions 51 à 60 ont été contrôlés, notamment leur longueur et leurs virages dans la miniature. La vérification géométrique couvre aussi les dix cartes sèches du chapitre précédent (64 contrôles temporaires). Les suites existantes de l’aperçu de campagne, de la navigation et du chapitre du marais passent avec 6 216 contrôles ciblés réussis.
