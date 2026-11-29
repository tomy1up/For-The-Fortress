# Bonus faibles de la Horde revus (v0.271)

**Statut.** Les 14 versions Horde sont validées par le porteur (« Tout valider », 28 novembre 2026) ; valeurs : réglages de prototype à confirmer en partie réelle. L'Alliance garde ses cartes. **PV ennemis inchangés** : publication sans relèvement décidée par le porteur le 29 novembre 2026 (« Oui, publie »), au vu de la mesure à 30 graines. La première validation s'appuyait sur des mesures à trois graines, corrigées ci-dessous.

## Pourquoi les premières mesures étaient fragiles

- **La graine est l'observation.** Une même graine donne presque les mêmes offres de bonus dans toutes les missions. 200 missions sur trois graines valent environ trois observations. Exemple : l'effet des 14 cartes en Normal aux graines 7, 8 et 9 est de 0, +44 et +2 points.
- **Le gain annoncé sur l'écart « première carte / choix avisé » (17,7 → 12,4)** venait d'une simulation des notes, pas de parties jouées. Elle supposait en plus un chaman posé au premier choix : sur 300 parties tracées, il n'y en a jamais. Simulation refaite sans lui : 21 à 26 % de premières cartes faibles pour la Horde, 10 % pour l'Alliance (27 et 12 % annoncés).
- **6 des 30 compositions** (deux chamans ou deux mages) sont refusées à l'ouverture faute d'or : 24 sont réellement jouées, dans toutes les mesures depuis la v0.232.
- Les calibrages des v0.255, v0.262, v0.264 et v0.266 (trois à six graines) et la cible MAJ-79 (graines 7, 8 et 9) ont la même faiblesse.

## Les 14 versions Horde

Notes : armée de référence, bonus imposé au premier choix, 40 missions, graines 7 à 9 (trois observations : ordres de grandeur seulement). Salves rapprochées (R-13) et Soutien efficace (R-19) ne sont jamais proposées aux armées de base de la Horde et restent inchangées.

| Carte | Version actuelle (inchangée pour l'Alliance) | Version Horde | Note avant → après |
| --- | --- | --- | --- |
| Éclats meurtriers (R-04) | +20 % aux rebonds et explosions | +30 % aux rebonds et explosions, +10 % aux impacts des haches et du sapeur | 14 → 34 |
| Vétérans (R-08) | +12 % aux niveaux 3 et 4 | +20 % dès le niveau 2 | 11 → 29 |
| Maçonnerie renforcée (R-09) | +4 PV | +4 PV, puis +1 PV par vague gagnée | 15 → 33 |
| Ateliers efficaces (R-10) | améliorations −10 % | améliorations −30 % | 14 → 34 |
| Tir de barrage (R-15) | +1 cible secondaire | +1 cible secondaire, +0,2 de rayon et de distance de rebond | 13 → 35 |
| Sortilèges durables (R-16) | malédictions +35 % | malédictions +35 %, +8 % à tous les dégâts de l'armée | 15 → 32 |
| Vue dégagée (R-17) | +20 % aux défenseurs à longue portée | +20 % à longue portée, +10 % aux autres défenseurs | 17 → 34 |
| Forteresse blindée (R-24) | +8 PV, dégâts −5 % | +8 PV, puis +2 PV par vague gagnée, dégâts −5 % | 8 → 30 |
| Élite sacrifiée (R-25) | +30 % aux niveaux 3-4, −5 % aux niveaux 1-2 | +30 % dès le niveau 2, −5 % au niveau 1 | 6 → 27 |
| Embuscade (R-30) | +25 % avant 35 % de la route | +25 % avant 50 % de la route | 17 → 32 |
| Premier sang (R-31) | +25 % au tir direct contre un ennemi intact | +40 % à tous les dégâts contre un ennemi intact | 17 → 32 |
| Écho des ricochets (R-38, rare) | +2 cibles, secondaires +25 % | +2 cibles, secondaires +50 %, rayon +0,2 | 15 → 52 |
| Dernier souffle (R-53, épique) | évite une défaite, puis 11 PV | évite une défaite, +6 PV maximum et soin complet | 13 → 42 |
| Forteresse imprenable (R-57, épique) | +12 PV maximum, soin complet | idem, puis +3 PV par vague gagnée | 19 → 71 |

- **Réglages essayés.** La plupart des cartes ont pris trois tours :
  - Vétérans à +15 % : 25 ;
  - Ateliers à −20 % : 25 ;
  - Forteresse blindée à +12 PV, puis à +10 PV et +1 PV par vague : 12 puis 20 ;
  - Élite sacrifiée à +25 % : 24 ;
  - Premier sang à +25 % puis +50 % : 21 puis 40 ;
  - Forteresse imprenable à +2 PV par vague : 51 ;
  - Dernier souffle en soin complet seul : 36.
- **Dernier souffle reste le plus faible des épiques**, pour les deux factions (31 pour l'Alliance). L'effet ne sert que dans une partie perdue.
- **Offres utiles.** Sortilèges durables et Vue dégagée profitent désormais à toute armée de la Horde : le filtre les propose aussi sans chaman.
- **Effet de bord du filtre.** Avant, Sortilèges durables et Vue dégagée, inutiles sans chaman, étaient remplacées par la carte suivante, Mêlée acharnée, la plus forte des communes de la Horde. Elles servent maintenant à toute l'armée et sont proposées : au premier choix, Mêlée acharnée passe de 17 à 7 % des offres. Ce remplacement est compris dans les mesures ci-dessous.

## Effets mesurés : 30 graines, 20 missions

Missions 5, 15, …, 195 ; graines 1 à 30, identiques partout ; PV de la v0.270 ; marge de la meilleure composition. Différences appariées par graine, intervalle à 95 % par rééchantillonnage des graines. L'intervalle ne couvre pas le choix des 20 missions. Données et scripts : `design/essais/equilibre_bonus/v271/` (`mesure_graines.py`, `analyse_graines.txt`).

| Marge moyenne | v0.270 | 14 cartes | Différence |
| --- | --- | --- | --- |
| Horde, Normal, première carte | 54,8 % | 66,7 % | +11,9 [6,6 ; 17,6] |
| Horde, Héroïque, première carte | 31,4 % | 37,2 % | +5,8 [2,7 ; 9,0] |
| Horde, Héroïque, avisé (notes de la v0.270) | 49,9 % | 49,8 % | −0,1 [−1,4 ; 1,4] |
| Horde, Héroïque, avisé (nouvelles notes) | 49,9 % | 53,4 % | +3,5 [−1,2 ; 9,2] |
| Alliance, Normal, première carte | 67,1 % | inchangée | 180 études identiques ligne à ligne |
| Alliance, Héroïque, première carte / avisé | 43,6 / 53,0 % | inchangée | |

- **Équité.** En première carte, le retard de la Horde sur l'Alliance passe de 12,3 points à 0,4 [−5,0 ; 5,4] en Normal, et de 12,2 à 6,4 [2,1 ; 10,7] en Héroïque.
- **Parties perdues par toutes les compositions**, Horde en première carte : 11,7 → 2,5 % en Normal, 29,7 → 22,7 % en Héroïque.
- **Écart avisé − première en Héroïque : réduction non établie.** 18,5 → 16,2 si le joueur avisé connaît les nouvelles valeurs (−2,3 [−7,8 ; 3,9]) ; 18,5 → 12,6 s'il garde les anciennes notes (−5,9 [−9,7 ; −1,8]), mais ce joueur ignore une partie des cartes.
- **Cible 40-70 % en Normal** (moyenne des 30 graines) : la Horde passe de 19 missions sur 20 dans la cible à 14, six au-dessus (84 % au plus). L'Alliance en a 13 dans la cible et sept au-dessus (78 % au plus).
- **Graines 7 à 9.** Elles ont servi à régler les cartes. Sans elles (27 graines) : Normal +11,3 [6,0 ; 16,7], Héroïque première carte +5,1 [2,0 ; 8,1].

## Essayé, puis abandonné

- **Recalage du Normal** : 65 coefficients cherchés sur les graines 7 à 9 (`recherche_b.json`), non appliqués.
- **Garde de l'armée de référence** (`garde271.py`) : arrêtée avant la fin, sans résultat retenu.
- **Recalage de l'Héroïque** : 16 coefficients cherchés sur les graines 4 à 9 (`heroique_recherche.json`), non appliqués. Sur 30 graines, le joueur avisé est en moyenne dans la cible.
- **Nouvelles notes de référence** (`notes_horde_proposees.patch`) : avec elles, l'armée de référence perdait 14 missions dans les suites, toutes jouées sur la seule graine 7. Sur 30 graines et 200 missions, elles ne changent rien de mesurable (missions gagnées −0,2 point [−1,9 ; 1,5], `analyse_reference.txt`). Les notes de la v0.270 sont gardées. Cette décision a été prise après avoir vu les suites échouer.

## Technique

- **Code** : `ValleyModel.rules_v271`, `_horde_v271()`, constantes `HORDE_*`, `_veterans_bonus`, `_discount_factor`, `_horde_repairs`. Anciens rapports rejoués avec les anciennes versions et leurs textes (`Replay.rules_v271_for`, `BONUS_TEXTS_V270_HORDE`).
- **Textes** : `main.gd` (bonus 1 à 12) et `horde_card` du catalogue.
- **Tests** : `test_bonus_horde_v271.gd` (71 contrôles). Valeurs attendues adaptées par faction dans plusieurs suites ; références historiques et valeurs de la v0.254 fixées sur les anciennes règles. `test_useful_offers.gd` a révélé une erreur du filtre pour Éclats meurtriers, corrigée.
- **Régression** : 159 suites sur 159, 267 645 contrôles Godot, 17 tests Python (PV et notes de la v0.270).
