# Prototype v0.275 — Le bonus des Vétérans fonctionne

## Ce qui change

- **Vétéran royal et Chef de guerre vétéran** : leur bonus de +16 % de dégâts par vague survivée (90 % au plus) s'applique enfin. Depuis la v0.196, il était effacé à chaque vague et valait toujours 0. Aucune valeur ne change : c'est la règle validée qui fonctionne.
- La fiche du défenseur montre les dégâts renforcés, vague après vague.
- Les anciens rapports gardent leur résultat.
- **Rien d'autre ne change** : une partie sans Vétéran est identique.

## Ce que donne la mesure

Sur 30 tirages de bonus et quatre missions de fin de campagne, l'armée avec Vétéran passe de 10 à 26 % de PV restants (Alliance) et de 44 à 58 % (Horde). Les Vétérans restent dans la moitié faible de la boutique.

La mesure montre aussi que les unités de boutique sont très inégales (Pyromancien 100 %, Lance-épieu 98 %, Sentinelle 4 %). Rien n'est changé à ce sujet.

Fiche : `design/Bonus_Veterans_v0275.md`.

## Contrôles

- Régression complète : 162 suites sur 162, 273 628 contrôles Godot, 17 tests Python. Nouveau test `test_veterans_v275.gd` (470 contrôles, les dix vagues enchaînées) : 90 échouent si on remet l'ancienne ligne.
- **Sans Vétéran, rien ne change** : 28 parties complètes identiques à la v0.274 (sept missions, deux factions, Normal et Héroïque).
- Rapports : ceux marqués v0.274 se rejouent sans le bonus, ceux de la v0.275 avec, dans les deux factions.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures de contrôle (menus, unités 40 à 45) : 24 sur 24 identiques aux références.
- Aucun essai en jeu par le porteur à ce stade.
