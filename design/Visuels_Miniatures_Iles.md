# Îles flottantes dans les miniatures de campagne

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (2e72cdaf), à brancher.

![Avant-après des îles à taille de jeu](essais/miniatures_iles_v0275/Miniatures_iles_avant_apres.png)

[Écran complet des Trois Aires](essais/miniatures_iles_v0275/Mission_154_ecran_complet.png)

## Dessin essayé

Pour les cartes dont le décor est `sky`, dessiner l’habillage sous la surface du plateau dans `CampaignScreen.TerrainPreview`. Les nuages et les falaises donnent aux miniatures des chapitres 15 et 16 le même aspect suspendu que les plateaux en jeu.

- **Falaises.** Suivre les deux arêtes avant du losange de `geometry().board`. Sur l’arête gauche, placer des raccords à 33 % et 70 % entre le sommet gauche et le sommet bas, avec des déports inférieurs de (8, 7) et (8, 9) px. Sous le sommet bas, placer la pointe à (1, 11) px. Sur l’arête droite, prendre les points à 38 % et 73 % du sommet bas vers le sommet droit et leurs déports (−7, 8) et (−7, 6) px. Remplir les six pans de gauche à droite avec #536772, #485E6B, #394F5D, #354653, #344B5A et #405662.
- **Nuages.** Dessiner derrière le plateau quatre petits groupes de formes arrondies. Les deux de gauche se placent à (−17, 21) et (8, 30) px du sommet gauche, avec des largeurs de référence de 31 et 17 px et les couleurs #294149 et #233B44. Ceux de droite se placent à (16, 12) et (3, 26) px du sommet droit, avec des largeurs de 29 et 18 px et les couleurs #2D4954 et #223A44.

Dessiner ensuite la surface, les routes et tous les repères de la miniature dans l’ordre habituel. Aucun fichier image d’exécution supplémentaire.

## Contrôles

Vingt captures couvrent les missions 141, 149, 154 et 160 dans les deux factions, avec la mission 58 en témoin. Les paires de la 58 sont identiques pixel par pixel. Les différences sur les quatre îles se limitent à la miniature, au-dessus de sa légende. Les emplacements, les routes, les entrées et la progression concordent. Le placement des falaises et des nuages a aussi été vérifié sur les vingt cartes du biome.

Les trois suites ciblées totalisent 45 627 contrôles réussis (aperçu de campagne, décor et chapitre 15).
