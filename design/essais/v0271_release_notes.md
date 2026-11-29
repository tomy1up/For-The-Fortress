# Prototype v0.271 — Quatorze bonus de la Horde renforcés

## Ce qui change

Quatorze cartes de bonus ont une version propre à la Horde (validées par le porteur le 28 novembre 2026 ; valeurs : réglages de prototype à confirmer). **L'Alliance garde ses cartes, et les PV des ennemis ne changent pas.**

| Carte | Version Horde |
| --- | --- |
| Éclats meurtriers | rebonds et explosions +30 %, impacts des haches et du sapeur +10 % |
| Vétérans | +20 % dès le niveau 2 |
| Maçonnerie renforcée | +4 PV, puis +1 PV par vague gagnée |
| Ateliers efficaces | améliorations −30 % |
| Tir de barrage | +1 cible secondaire, rayon et rebond +0,2 |
| Sortilèges durables | malédictions +35 %, et +8 % à tous les dégâts de l'armée |
| Vue dégagée | longue portée +20 %, autres défenseurs +10 % |
| Forteresse blindée | +8 PV, puis +2 PV par vague gagnée, dégâts −5 % |
| Élite sacrifiée | +30 % dès le niveau 2, −5 % au niveau 1 |
| Embuscade | +25 % sur la première moitié de la route |
| Premier sang | +40 % à tous les dégâts contre un ennemi intact |
| Écho des ricochets (rare) | +2 cibles, secondaires +50 %, rayon +0,2 |
| Dernier souffle (épique) | évite une défaite : soin complet et +6 PV maximum |
| Forteresse imprenable (épique) | +12 PV maximum, soin complet, puis +3 PV par vague gagnée |

Sortilèges durables et Vue dégagée servent maintenant à toute l'armée : le filtre des offres utiles les propose même sans chaman.

## Effet mesuré

30 graines, 20 missions, marge de la meilleure composition ; intervalle à 95 %.

- **Première carte** : Horde +11,9 points en Normal [6,6 ; 17,6] et +5,8 en Héroïque [2,7 ; 9,0]. Son retard sur l'Alliance passe de 12 points à zéro en Normal, et de 12 à 6 en Héroïque.
- **Joueur avisé en Héroïque** : aucun effet établi. L'écart entre la première carte et le choix avisé ne se réduit pas de façon établie.
- **Cible de 40 à 70 % en Normal** : 14 missions sur 20 pour la Horde (19 avant), six au-dessus. L'Alliance en a 13, sept au-dessus. Le porteur a choisi de ne pas relever les PV (29 novembre 2026).

## Correction des mesures précédentes

Les mesures de la v0.270 reposaient sur trois graines. Une même graine donne presque les mêmes offres de bonus dans toutes les missions : elles valaient environ trois observations. Refait sur 30 graines, l'écart entre choix avisé et première carte en Héroïque est de **18,5 points pour la Horde** (31 annoncés) et de **9,4 pour l'Alliance** (environ 2 annoncés). De plus, 24 des « 30 compositions » sont réellement jouées : les six autres sont trop chères à l'ouverture.

Fiche : `design/Bonus_Horde_v0271.md`.

## Contrôles

- Régression complète : 159 suites sur 159, 267 645 contrôles Godot, 17 tests Python. Nouveau test `test_bonus_horde_v271.gd` (71 contrôles). Plusieurs suites ont des valeurs attendues adaptées par faction, ou des références historiques fixées sur les anciennes règles.
- Alliance : 180 études identiques ligne à ligne à la v0.270.
- Paquet Windows vérifié : 1 050 cas et 706 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures inspectées depuis le jeu exporté : les 14 cartes de la Horde, et six cartes de l'Alliance, inchangées.
- Aucun essai en jeu par le porteur à ce stade.
