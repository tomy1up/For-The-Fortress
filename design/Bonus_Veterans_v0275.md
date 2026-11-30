# Bonus des Vétérans (v0.275)

**Statut.** Correction d'une règle validée (MAJ-42), décidée par le porteur le 29 novembre 2026 : « Oui, corrige-le » (O-030). Aucune valeur ne change : +16 % de dégâts par vague survivée depuis l'achat, 90 % au plus ; le compteur repart à zéro si l'unité est revendue puis rachetée.

## Le bogue

Le Vétéran royal (type 40) et le Chef de guerre vétéran (type 45) retiennent la vague de leur achat dans `bought_waves`. Depuis la v0.196, `prepare_next_wave()` vidait cette mémoire à chaque vague : **en partie réelle, le bonus valait toujours 0**. Les tests changeaient le numéro de vague à la main et ne passaient pas par cette fonction.

## La correction

- La mémoire n'est plus vidée d'une vague à l'autre. Elle l'est toujours au début d'une partie.
- `rules_v275` : les rapports d'avant la v0.275 se rejouent sans le bonus, comme ils ont été joués (`Replay.rules_v275_for`).
- La fiche du défenseur affiche les dégâts renforcés, et l'aperçu d'amélioration garde le bonus : ces affichages existaient déjà et suivent maintenant la règle.
- Aucune autre unité n'utilise cette mémoire pour ses dégâts. Le cri du Seigneur de guerre (affichage, v0.274) la lit et ne se joue toujours qu'une fois.

## Ce que valent les Vétérans

Mesure en Normal, première carte proposée (référence de MAJ-79), talents réels de la mission, 30 graines, missions 183, 188, 193 et 198 (les Vétérans se débloquent à 180 missions). PV de forteresse restants de la meilleure composition qui contient au moins un Vétéran, intervalle à 95 % par rééchantillonnage des graines.

| | Armée sans boutique | Vétéran avant | Vétéran après | Écart après − avant |
| --- | --- | --- | --- | --- |
| Alliance, Vétéran royal | 61,6 % [53,9 ; 69,0] | 9,9 % [5,8 ; 14,6] | 26,0 % [18,3 ; 34,3] | +16,0 [11,4 ; 21,1] |
| Horde, Chef de guerre vétéran | 63,9 % [56,4 ; 71,1] | 43,6 % [36,3 ; 51,1] | 58,1 % [52,0 ; 64,0] | +14,5 [11,6 ; 17,5] |

Tirages qu'aucune composition avec Vétéran ne gagne, sur 120 : 74 → 39 (Alliance), 22 → 10 (Horde).

**Ils restent dans la moitié faible de la boutique** : sur les missions 188 et 198, 12 unités de boutique sur 19 font mieux que le Vétéran royal corrigé, et 16 sur 19 mieux que le Chef de guerre vétéran. La crainte que la correction les rende trop forts n'est pas confirmée.

## Constaté en passant : la boutique est très inégale (O-031)

La même mesure, sur toutes les unités de boutique débloquées (missions 188 et 198 en Normal) :

| | Les plus fortes | Sans boutique | Les plus faibles |
| --- | --- | --- | --- |
| Alliance | Pyromancien humain 100 % [100 ; 100], Piquier humain 83 %, Fronde elfe 66 % | 61 % | Sentinelle elfe 4 %, Mage de la foudre 8 %, Bombardier nain 10 %, Mage de givre 10 % |
| Horde | Lance-épieu orc 98 % [97 ; 100], Grenadier gobelin 94 %, Poseur de mines 90 %, Catapulte gobeline 89 % | 67 % | Veilleur des cendres 25 %, Brûleur de cendres 28 %, Pillard gobelin 47 % |

- Avec le Pyromancien, la meilleure composition finit **sans perdre un seul PV dans les 60 parties** mesurées ; avec le Lance-épieu, presque.
- La force ne suit pas le prix : le Pyromancien coûte 600 PO (débloqué à 60 missions), la Sentinelle 300, le Vétéran 1 300.
- Côté Horde, 13 unités sur 19 font mieux que l'armée sans boutique ; côté Alliance, 3 sur 19.
- La parité annoncée en novembre (rapports de 0,84 à 1,10) comparait des dégâts par carte, pas des missions jouées.
- **Rien n'est changé.** Rééquilibrer la boutique, ou non, est une décision du porteur.

## Contrôles

- Régression complète : 162 suites sur 162, 273 628 contrôles Godot, 17 tests Python. Nouveau test `test_veterans_v275.gd` (470 contrôles, les dix vagues enchaînées) : 90 échouent si on remet l'ancienne ligne.
- **Sans Vétéran, rien ne change** : 28 parties complètes identiques à la v0.274 (sept missions, deux factions, Normal et Héroïque).
- Rapports : ceux marqués v0.274 se rejouent sans le bonus, ceux de la v0.275 avec, dans les deux factions.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures de contrôle (menus, unités 40 à 45) : 24 sur 24 identiques aux références.
- Aucun essai en jeu par le porteur à ce stade.

## Limites

- Mesure à trois défenseurs, politique d'achat fixe, en Normal, sur deux à quatre missions de fin de campagne. Les chapitres où chaque unité se débloque n'ont pas été mesurés. L'ordre de grandeur des écarts est net, le rang exact d'unités voisines ne l'est pas.
- Une composition « avec boutique » contient au moins une unité de boutique : un joueur peut n'en poser qu'une et garder son armée habituelle, ce que la mesure couvre, mais avec trois défenseurs seulement.
- La difficulté ressentie reste à juger en jeu.

Scripts et données : `design/essais/equilibre_bonus/v275/` (`mesure_veterans.py`, `analyse_veterans.py`, journaux).
