# Courants ascendants · Îles flottantes

Proposition du 28 novembre 2026 sur la v0.263. Les filets de vent annoncent l’impulsion sur les routes. Un remous jaillit au point de départ, soulève l’ennemi et l’accompagne au-dessus du chemin. Au retour au sol, l’écart entre la silhouette et son ombre se referme, puis un dernier remous s’efface. Les virages suivent la distance le long de la route. Les deux factions utilisent les mêmes planches d’effet.

- [GIF du Ponton des Nuées à taille de jeu et en agrandi](essais/courants_v0263/Courants_ascendants_en_combat.gif)
- [Comparatif et rappel en Héroïque sur la côte](essais/courants_v0263/Courants_ascendants_comparatif.jpg)

## Planches et branchement proposé

`prototype/assets/animations/effect.updraft/` contient quatre planches transparentes, cadre 112 × 88, ancre (56 ; 62), hauteur affichée 88 px à l’échelle 1.

| État | Planche | Utilisation essayée |
| --- | --- | --- |
| `warning` | 28 images en progression | Trois remous à 19, 47 et 76 % de chaque route pendant l’annonce. Dédupliquer les positions à moins de 53 px. |
| `spawn` | 18 images sur 0,30 s | Remous ascendant au point de départ. |
| `hurt` | 16 images sur 0,34 s | Filets de vent sous les pieds, orientés selon la tangente locale de la route. |
| `death` | 14 images sur 0,24 s | Remous au point d’arrivée de l’impulsion, lancé à 0,30 s. |

Pour l’essai, renseigner l’identifiant de l’ennemi, sa distance avant l’impulsion et celle gagnée dans l’événement `updraft`. Calculer l’appui visuel entre la distance de départ et la position courante du modèle avec un raccord progressif de 0,34 s en temps de combat. L’ombre reste sur la route. La silhouette et ses jauges sont relevées par une parabole jusqu’à 20 px pour un bond d’une case, avec 47 % de cette hauteur pour l’Aigle des cimes. La phase de marche est tenue au décollage et rejoint celle du trajet entre 0,24 et 0,34 s. Les ennemis sous terre conservent leur rendu actuel. Conserver les conditions de ciblage et le bond immédiat côté simulation. Le rendu provisoire peut servir de repli si les planches manquent.

## Contrôles

153 captures sur une copie v0.263. Missions 141, 148, 151 et 160 en Normal dans les deux factions, puis mission 166 Horde en Héroïque. Sur le Ponton des Nuées, sept ennemis bondissent à l’impulsion. Deux cycles contrôlés dans chaque essai. Le rappel en Héroïque se déclenche à 9 s et 24 s sur la mission 166, avec cinq ennemis à la première impulsion. Vérifié dans les journaux que le bond du moteur reste d’au plus une case et que le dessin rejoint la distance du modèle après le bond. Validateur à zéro problème sur 71 dossiers. 235 contrôles de bibliothèque d’animations et 1 193 d’affixes réussis. Le branchement a été essayé en copie isolée et attend l’avis du porteur avant intégration par Claude Code.
