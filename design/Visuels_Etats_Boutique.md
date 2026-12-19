# Les états d’une recrue en boutique

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Le joueur voit pourquoi un achat est indisponible et reconnaît l’option qu’il a choisie. Les règles d’achat et de sélection suivent celles de la boutique actuelle.

![Les états de la boutique avant et après](essais/etats_boutique_v0294/Boutique_avant_apres.png)

| État | Indication proposée |
| --- | --- |
| Missions requises | Cadenas fermé et seuil total sur la carte, par exemple « Dès 10 missions réussies ». |
| PO insuffisantes pour débloquer la recrue | Bourse et « PO insuffisantes » sur la carte. Le prix exact reste sur le bouton. |
| Recrue acquise | Cadenas ouvert devant le statut. Le bouton d’amélioration garde son prix. S’il dépend de l’ouverture de l’Héroïque, il affiche un cadenas fermé et conserve l’infobulle explicative. |
| Option choisie | Coche dans le bouton de choix et libellé vert clair. Le bouton conserve son état inactif. |
| Amélioration acquise | Médaille et effet chiffré sur la carte. Le bouton d’amélioration confirme l’acquisition. |
| Profil bloqué | Cadenas fermé devant l’état existant. Les conditions propres aux recrues reviennent quand le profil est disponible. |

[Progression indisponible et amélioration disponible](essais/etats_boutique_v0294/Boutique_autres_etats.png)

Dans `shop_screen.gd`, utiliser le résultat des contrôles existants. L’indisponibilité du profil prime sur le seuil de missions, puis sur le budget. Les valeurs d’achat et d’amélioration, les infobulles et les raccourcis existants restent accessibles. Dans la maquette, les pictogrammes sont décoratifs et ignorent le pointeur. Le statut de carte réserve 32 px à gauche. La bourse et la médaille utilisent les motifs 5B de 16 px. Le cadenas ouvert et la coche utilisent les motifs 5B de 24 px. Le cadenas fermé est un trait de 16 px en #E2BE86. Les prix en or de combat dans la fiche suivent l’affichage actuel.

Contrôle sur les cartes réelles de Godot v0.294 et des profils en mémoire. Douze scénarios dans les deux factions, 24 captures à 1280 × 800 et 132 vérifications de place, d’état des boutons et d’intégrité du profil. Les écarts d’image restent dans les statuts et leurs boutons. [Mesures](essais/etats_boutique_v0294/Mesures.json)

Les suites existantes d’amélioration héroïque et de comparaison passent sur la v0.294 de référence, avec 48 et 224 contrôles.
