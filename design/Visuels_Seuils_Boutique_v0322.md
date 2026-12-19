# Boutique · conditions de déblocage

Maquette du 12 décembre 2026 sur la v0.322. Jauges acceptées provisoirement par le porteur le 12 décembre 2026.

![Comparaison à taille de jeu](essais/seuils_boutique_v0322/Comparaison.png)

[Voir deux cartes de la Horde](essais/seuils_boutique_v0322/Horde.png)

Pour une unité encore à acheter, montrer ensemble les conditions non remplies. La jauge bleue indique les missions réussies avec cette faction sur le seuil demandé. La jauge dorée mesure le solde de la faction sur le prix et son libellé donne les PO manquantes. Le bouton garde le prix total. Chaque jauge disparaît dès que la condition correspondante est remplie.

## Branchement proposé

Dans la zone du statut de chaque carte, conserver la priorité au profil bloqué et laisser les recrues acquises et leurs améliorations inchangées. Lire campaign_status(faction).completed et unlock_missions (zéro par défaut), bank.resource et card.po. Calculer les deux écarts séparément, sans changer shop_error ni la décision d’achat. Masquer les jauges obsolètes à chaque actualisation.

Origines x de 24 puis 308 dans la carte. Si une seule condition reste, utiliser la première place. Pictogrammes de 16 px à y 390, cadenas de ShopMarks ou po_16. Libellé à x + 24 et y 386 en 15 px. Jauges de 260 × 4 px à y 413, fond 345247, remplissage b4d7d1 ou f6ce83. Limiter le remplissage à 259 px tant que le seuil n’est pas atteint. Garder les infobulles et la navigation clavier.

## Contrôles

320 cas dans Godot sur les 40 cartes, dont achat au seuil exact, manque de 1 PO, double condition, seule progression requise, profil bloqué et unités déjà achetées. Comparaison des conditions au bouton du jeu pour les recrues non acquises sur profil disponible. Profil et focus conservés. Seize paires de captures à 1280 × 800, écarts limités aux statuts concernés. Les suites test_shop_interface, test_shop_profile et test_shop_v302 du jeu actuel passent avec 7 140 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
