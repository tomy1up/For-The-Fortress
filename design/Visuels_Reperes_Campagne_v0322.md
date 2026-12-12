# Campagne · faction et légende du chapitre

Maquette du 12 décembre 2026 sur la v0.322. Blasons et légende acceptés provisoirement par le porteur le 12 décembre 2026.

![Extraits du titre et du chapitre à taille native](essais/reperes_campagne_v0322/Comparaison.png)

[Mission 4 en plein écran](essais/reperes_campagne_v0322/Mission_4.png)

Le blason accompagne le nom de la faction. Sous le titre du chapitre, la légende reprend les signes effectivement visibles sur les dix missions. Dans un chapitre neuf, la coche apparaît dès la première victoire.

## Intégration proposée

Dans campaign_screen.gd, afficher alliance_24 ou horde_24 à sa taille native en (32, 28). Conserver le titre à 28 px en (66, 20) sur 380 px de large. Actualiser le blason au changement de faction.

Après chaque actualisation des missions, réutiliser les dessins de MissionNode centrés à y = 179, rayon 8, premier centre à x = 300. Libellés à 13 px en bdd0c2, à 5 px du bord droit du signe. Espacer les groupes de 19 px. Ne garder que les états présents dans l’ordre Réussie, Verrouillée, Progression indisponible, À venir. La mission disponible sans marque reste sans entrée. Conserver les infobulles et ignorer la souris sur ces éléments.

## Contrôle

Douze paires à 1280 × 800 en atelier Godot. Pour chaque faction, parcours neuf, trois victoires, campagne normale achevée, onglets Héroïque et Mythique verrouillés, profil absent. Les écarts de pixels restent dans les deux zones prévues. Titre sur une ligne, focus clavier et données de profil inchangés. État futur prévu mais absent des cas observés. Les suites test_campaign_navigation et test_campaign_states sur le jeu actuel passent avec 1 070 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
