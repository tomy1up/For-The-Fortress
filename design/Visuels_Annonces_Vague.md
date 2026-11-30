# Annonces de vague · pictogrammes

Validé pour le prototype par le porteur le 30 novembre 2026 (91a179c5). Le sablier accompagne le compte à rebours ordinaire, les chevrons signalent le départ, et un crâne corail marque l’annonce et le départ de la finale.

[Avant-après à taille de jeu](essais/annonces_vague_v0275/Annonces_vague_avant_apres.png) · [Annonce finale avec le panneau du boss approuvé](essais/annonces_vague_v0275/Annonce_et_panneau_boss.png)

## Branchement proposé

Dans le panneau existant de 520 × 54 px en (350, 24), placer le cadre de 36 × 36 px en (12, 9) et le PNG de 24 × 24 px au centre. Décaler les deux lignes de texte à x = 60, avec une largeur de 446 px. Garder les tailles et positions verticales. Les trois PNG transparentes `vague_compte_24.png`, `vague_depart_24.png` et `vague_finale_24.png` sont dans le dossier d’essai.

Pour les annonces ordinaires, le cadre prend le fond `#243427` et le contour `#806b44`. Pour la finale, utiliser `#342524` et `#935d52`. Choisir d’après la vague annoncée, 10 pendant le départ final et 9 pendant son compte à rebours. Le cadre et l’image laissent passer la souris. Le fondu, le compte à rebours et la priorité sur les bandeaux d’affixe suivent la v0.275.

## Vérification

Seize captures sur copie v0.275, par paires avant-après pour les quatre situations dans les deux factions. Les différences de pixels restent à l’intérieur du bandeau. Le texte, la durée et la visibilité du boss concordent entre les essais. Les suites des annonces de vague, du panneau du boss et des bandeaux d’affixe passent (5 525 contrôles), avec la durée d’annonce vérifiée à ×1, ×2 et ×10 par la suite des annonces.
