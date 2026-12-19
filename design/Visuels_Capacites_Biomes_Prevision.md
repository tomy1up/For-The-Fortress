# Capacités des attaquants de biome dans la prévision

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 5 décembre 2026, à brancher.

![Cinq repères à taille de jeu](essais/capacites_biomes_v0295/Capacites_biomes_avant_apres.png)

[Voir la prévision du Scorpion sur le plateau entier](essais/capacites_biomes_v0295/Scorpion_taille_native.png)

| Attaquant | Repère | Règle déjà jouée |
| --- | --- | --- |
| Bouquetin des crêtes | Charge | Charge une fois sous la moitié de ses PV. |
| Golem de magma | 2 Braises | Libère deux Braises à sa mort. |
| Scorpion des dunes | Vitesse ×2 | Avance deux fois plus vite pendant la Tempête de sable. |
| Taupe des galeries | Sous terre | Échappe au ciblage et aux dégâts de zone sous terre. Une malédiction déjà appliquée peut continuer. |
| Crabe pilleur | Vole 20 or | Vole de l’or lorsqu’il atteint la forteresse. |

## Pour l’intégration

Prolonger les pastilles prévues pour la Gardienne, Gueule-de-Vase et le Revenant. Associer les cinq libellés aux profils `Model.Attackers` et garder la règle complète au survol. Utiliser `si_rapides_16`, `explosion_mort_24`, le pictogramme de la Tempête de sable, `biome_mines_24` et `or_16`. Lire les montants dans le modèle au branchement. Afficher le repère du Scorpion uniquement si `storm_enabled()` est vrai. Il annonce une capacité qui pourra se déclencher durant la vague.

Garder le cadre de 18 px sur la ligne de menace. Quand le texte de défaite prend la place du libellé, ne garder que le pictogramme tant qu’il reste 6 px de séparation. Appliquer le format entier des PV dans toutes les prévisions. Les routes et la chronologie gardent leur place.

## Contrôles

Trente-deux captures dans les deux factions sur les missions 1, 31, 71, 111, 131 et 171. Un cas d’atelier sur la 111 isole le Scorpion sans tempête. Les paires sans capacité signalée sont identiques et les autres diffèrent seulement à l’emplacement des pastilles. Le compteur de PV reste entier dans les deux colonnes du comparatif. Le cas à 1 PV de forteresse garde le mot « Défaite » à côté du pictogramme du Crabe. Les trois suites ciblées totalisent 2 392 contrôles de référence réussis. L’intégration et ses tests restent à faire après validation.
