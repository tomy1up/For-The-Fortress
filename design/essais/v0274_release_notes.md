# Prototype v0.274 — Seigneur de guerre animé et Héroïque habillé

Intégration de neuf lots de Codex validés par le porteur. **Aucune règle de combat ne change.**

## Ce qui change

- **Seigneur de guerre** : frappe au sol avec une étincelle qui file vers la cible, et cri de guerre à sa première vague, avec un signal sur les alliés qu'il renforce vraiment.
- **Paladin du Rempart** : repère doré sous lui, repère bleu sous les alliés renforcés, rayon de soutien quand il est sélectionné.
- **Braises** : les deux partent de chaque côté du Golem, même dans un virage.
- **Crabe pilleur** : une pastille « −20 or » s'affiche à côté de la forteresse, avec une pièce.
- **Héroïque** : laurier dessiné, onglets de difficulté avec emblèmes, cadenas et sablier, encart et fiche habillés, cadre ambre des cartes de bonus héroïques.

## Corrections

- En Héroïque, « Voir les ennemis » n'est plus recouvert par l'encart.
- Sur les cartes de bonus, un effet long ne recouvre plus les bénéficiaires.
- Un ennemi tué par le Seigneur marche jusqu'à l'impact au lieu de se figer.

## Pas encore intégrés

L'élimination du Crabe et les Courants ascendants attendent l'avis du porteur.

Fiche : `design/Integration_visuels_v0274.md`.

## Contrôles

- Régression complète : 161 suites sur 161, 273 159 contrôles Godot, 17 tests Python. Nouveau test `test_visuals_v274.gd` (5 249 contrôles).
- **Combat identique à la v0.273** : 28 parties complètes (sept missions, deux factions, Normal et Héroïque, unité héroïque posée en Héroïque), mêmes journaux, mêmes tirages, même or, mêmes PV.
- Régression visuelle : 251 captures comparées ; les 11 écarts sont les changements voulus (onglets sur 8 menus, repère du Paladin, pose du Seigneur). Regardées, références remplacées, puis retrouvées identiques.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures du jeu exporté regardées : cri du Seigneur, Paladin, onglet Héroïque dans les deux factions.
- Planches de contrôle regardées : cri, frappe à ×1 et ×2 (à gauche et à droite, coup qui blesse et coup qui tue), aura, Braises au virage et en ligne droite, vol d'or (un et deux Crabes, trésor de 7 or, Herse), écrans de l'Héroïque et cartes de bonus.
- Aucun essai en jeu par le porteur à ce stade.
