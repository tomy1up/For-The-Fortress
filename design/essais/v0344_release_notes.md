# Prototype v0.344 — L'arbre du chaman tient toute la campagne

**Horde : la Voie des maléfices est renforcée**
- Cet arbre de talents perdait la plupart des missions à partir du chapitre 4. Il gagne maintenant 88 % des parties d'essai au lieu de 38 %.
- Exemples : Rituels passe de +3,4 à +6 % par rang, Choc initial de +9,2 à +16 %, Usure de +17,2 à +30 %, Voix des ancêtres de +12 et +16 à +14,4 et +19,2 %.
- Les points déjà placés sont conservés : ils valent simplement plus.

**Horde : la difficulté est recalée pour compenser**
- PV ennemis relevés en Normal sur 19 missions : 4, 13, 24, 25, 26, 32, 57, 62, 86, 97, 109, 112, 115, 118, 119, 149, 161, 165 et 198.
- PV ennemis relevés de 2 à 5 % en Héroïque sur 5 missions : 27, 34, 37, 92 et 191.
- Des sangliers sauvages (les « sprinters » des fiches) arrivent en plus aux vagues 3, 5 et 7 dans cinq missions, en Normal comme en Héroïque : 56 (11 par vague), 95 (17), 101 (11), 128 (5) et 142 (14). En Héroïque, les PV ennemis baissent aux missions 56, 95 et 142 pour qu'elles restent faisables.

**L'Alliance ne change pas.** La progression et les anciens rapports de partie restent valables.

Demandes du porteur des 25 et 26 décembre 2026. Les valeurs sont des réglages de prototype à confirmer en jeu. Fiche : `design/Arbres_Horde_campagne_v0343.md`.

## Contrôles

- **Force des trois arbres** (20 missions, 100 = la mission est gagnée tout juste) : Fureur de guerre 107, Voie des maléfices 112 (98 avant), Démolition 115.
- **Difficulté mesurée sur 30 tirages par mission** : en Normal (80 missions), la meilleure armée finit avec 69 % des PV de forteresse, contre 66 % avant ; en Héroïque (58 missions), 59 % contre 53 %.
- **Exactitude** : 120 résultats rejoués avec les valeurs du jeu, tous identiques aux essais. L'écran « Rencontres » annonce les bons effectifs dans les cinq missions à sangliers.
- **Défauts volontaires** : 12 sur 12 détectés. Le premier passage en laissait passer un (trop de sangliers à la mission 95) ; un contrôle a été ajouté.
- **Régression complète** : 217 suites sur 217, 2 201 912 contrôles Godot, 22 tests Python.
- **Paquet** : 1 050 cas réussis sur 1 050 ; 1 247 sources conformes au projet. Un cas a été relancé, car Windows avait interrompu le jeu avant son démarrage. Face à la v0.343, 45 captures sur 1 049 changent : 40 pour les PV et les talents modifiés, 5 de quelques pixels d'animation.
- **Régression visuelle** : 255 écrans comparés. Un seul change, comme prévu : les PV du boss de la mission 165 de la Horde (1 986 au lieu de 1 896).

## Limites

- Sur le PC d'essai, environ un démarrage du jeu sur mille échoue aussitôt depuis le 26 décembre, y compris avec le moteur seul. La cause n'est pas trouvée ; relancer le jeu suffit.
- Ce sont des parties simulées, avec trois défenseurs de base et la première carte de bonus proposée. Aucune partie humaine n'a servi à régler ces valeurs.
- Seize missions de la Horde restent trop faciles en Normal : 8, 9, 10, 16, 19, 30, 36, 37, 62, 72, 85, 91, 92, 151, 155 et 192. Trois le restent en Héroïque : 37, 92 et 155.
- À la mission 135, l'arbre du chaman ne gagne toujours pas.
- L'effet du renfort n'est pas mesuré avec six défenseurs, ni sur le Brûleur de cendres et le Chaman des marais de la boutique, qui en profitent aussi.
