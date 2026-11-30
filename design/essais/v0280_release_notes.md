# Prototype v0.280 — Repères et panneaux de combat

Dessins de Codex validés par le porteur le 30 novembre 2026.

| Lot | Validé (commit de Codex) | Ce que le joueur voit | Fiche |
| --- | --- | --- | --- |
| Ennemi survolé | b14765dc | Chevron doré sur la barre de l'ennemi inspecté | `Visuels_Ennemi_Survole.md` |
| Tortue gardienne | 4e1aa720 | Petit bouclier bleu à côté de la barre de celle qui protège l'ennemi inspecté | `Visuels_Gardienne_Survol.md` |
| Emplacements | c1b12a47 | Pointes dorées sur l'emplacement choisi ; numéro centré, en cartouche sous le défenseur | `Visuels_Reperes_Emplacements.md` |
| Portée sur la route | 6d290cb7, 262a6447 | Trait à filet sombre, découpé par l'anneau ; suit la Tempête de sable | `Visuels_Portee_Tir.md`, `Visuels_Portee_Tir_Tempete.md` |
| Liens de synergie | 67d1aaf2 | Filet sombre, losange au milieu, disque cerclé ; tirets pour une prévision | `Visuels_Liens_Synergies.md` |
| Perte de PV | 269307c9 | Cartouche à l'écu fendu au-dessus de la forteresse, plus rouge si l'arrivée est fatale | `Visuels_Signal_Breche.md` |
| Annonces de vague | 91a179c5 | Sablier, chevrons, crâne de la finale | `Visuels_Annonces_Vague.md` |
| Prévision de vague | 4a177bca | Repères d'entrée colorés ; cinquième groupe affiché | `Visuels_Previsions_Entrees.md` |
| Panneau du boss | eeae4992 | Portrait du boss ; fond rouge sombre si son arrivée est fatale | `Visuels_Panneau_Boss.md` |
| Vétérans | 24d517d2 | Encart « Vagues tenues » : gain de dégâts et six traits | `Visuels_Fiche_Veterans.md` |
| Bilan de partie | ab74d253 | Couronne, écu fendu ou chevrons à côté du titre | `Visuels_Bilan_Resultat.md` |
| Bouton de vitesse | 6231d875 | Chevron, double chevron ou éclair | `Visuels_Repere_Vitesse.md` |
| Bandeaux d'affixe | d8a3fe7f (lot commun) | Neuf pictogrammes ; le Cor d'alarme garde son cor animé | `Visuels_Bandeaux_Affixes.md` |

- **Défaut corrigé avec la prévision** : le panneau n'avait que quatre lignes, alors que certaines vagues comptent cinq groupes (mission 11 de la Horde, vague 9 ; mission 197 de la Horde en Héroïque, vague 7). Le groupe manquant était compté dans le total mais pas montré.
- **Courants ascendants rappelés en Héroïque** : l'annonce écrit « bond 1 case » (forme courte) ; l'ancienne coupait « case » à droite. L'annonce du biome ne change pas.
- **Aucune règle ni valeur ne change** : le fichier des règles (`valley_model.gd`) n'est pas modifié, les rapports gardent leur résultat.

Fiche : `design/Integration_visuels_v0280.md`.

## Contrôles

- Régression complète : 167 suites sur 167, 301 371 contrôles Godot, 17 tests Python. Nouveau test `test_combat_marks_v280.gd` (23 320 contrôles) : tracé de la portée sur toutes les routes des 200 missions (six portées, tous les emplacements), panneaux, pictogrammes, Vétérans vague par vague, prévision de quatre missions dans les deux factions, bilan.
- Aucun fichier de règles n'est modifié : `valley_view.gd` et `main.gd` seulement dans les scripts.
- Les 26 images sont celles des lots validés (dernier commit comparé une à une) ; les fiches n'ont changé depuis que par leur statut.
- Paquet Windows vérifié : 1 050 cas et 826 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures, 239 changées (numéros d'emplacement et bouton de vitesse visibles dans toutes les captures de combat), 12 identiques (menus). Neuf des 239 ont été regardées, plus des captures faites pour chaque repère dans les deux factions ; références renouvelées, puis recontrôlées 251 sur 251 sans nouvel essai.
- Aucun essai en jeu par le porteur à ce stade.
