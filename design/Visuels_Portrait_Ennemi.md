# Portrait de l’ennemi inspecté

Maquette du 30 novembre 2026 sur copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (ed5aac92), à brancher.

L’illustration de la prévision de vague est reprise dans la fiche de l’ennemi survolé. Elle permet de reconnaître sa silhouette et sa faction, même dans une file d’ennemis.

![Comparatif à taille de jeu](essais/portrait_ennemi_v0275/Portrait_ennemi_avant_apres.png)

## Placement

Dans le panneau d’inspection, cadre de 55 × 70 px à (241, 84) en coordonnées locales. Fond `#102721`, filet intérieur de 1 px `#425D4F`, rayon de 6 px. Le portrait occupe 47 × 62 px, centré dans le cadre en conservant ses proportions et avec le filtrage linéaire. Réemployer `_forecast_portrait(enemy.type)` pour retrouver le profil de la faction et son cadrage. Le cadre et le portrait ignorent le pointeur.

Le texte de menace et la récompense ont 220 px de large. Le nom, les PV, la barre, l’entrée et le statut gardent leurs positions. Le portrait n’apparaît que lorsque la fiche s’affiche.

## Contrôles

Vingt captures dans les deux factions, avec ennemi ordinaire, ennemi protégé, boss, ennemi arrivé par l’entrée 2 et vague de boss sans survol. En dehors du cadre, les textes et les pixels de la fiche sont identiques dans les comparaisons. Les quatre suites ciblées totalisent 1 205 contrôles réussis. Le branchement reste à faire par Claude Code.
