# Progression au choix de faction

Maquette de la v0.294 acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Sous les portraits, la bourse repère les PO permanentes, la tour les PV de départ, et les nœuds violets les talents. Le livre accompagne l’XP cumulée et son prochain seuil. Les valeurs sont propres à chaque faction.

![Progression avec deux factions à des stades différents](essais/progression_faction_v0294/Progression_faction_proposition.png)

[Voir la version avec les libellés d’origine et la présentation des factions acceptée](essais/progression_faction_v0294/Progression_faction_avant.png) · [Voir le profil au plafond](essais/progression_faction_v0294/Progression_faction_plafond.png)

## Pour l’intégration

- Construire le bloc dans chaque colonne du choix de faction à partir de `home_resources.position` et le mettre à jour avec `_refresh_home_progress`. Reprendre `po_24.png`, `forteresse_24.png`, `talent_24.png` et `xp_24.png`.
- À la première ligne, placer les PO à x = 0 et les PV à x = 180. Les talents se placent à y = 36 et l’XP à y = 76. Les libellés démarrent 31 px après le bord gauche de l’icône, à 15 px.
- La barre de 350 × 6 px est à y = 106, avec fond `#0d1d1e` et remplissage `#9ad4f5` pour l’Alliance ou `#edac83` pour la Horde. Sa valeur est l’XP cumulée et son maximum est le prochain seuil renvoyé par `Experience.xp_for_points(points + 1)`. Au plafond, afficher « Plafond de talents atteint » et masquer la barre.
- Garder l’infobulle des PO et les chiffres calculés par le jeu. Quand des points sont disponibles, le bouton « Placer les points » garde le même accès aux talents. Le retour des talents doit rafraîchir la synthèse.
- En l’absence de profil ou si la sauvegarde est bloquée, afficher les messages d’origine sans nouvelle jauge.

## Contrôles

Dix captures dans le jeu sur cinq cas, dont un profil neuf, deux soldes de progression, le plafond, une sauvegarde bloquée et un profil indisponible. Les deux états de sauvegarde sont identiques pixel par pixel à la présentation d’avant. L’ouverture des talents au clavier fonctionne, sans écriture sur le profil d’essai. Les suites ciblées de l’accueil et des seuils d’XP ont passé 335 contrôles. Maquette sans changement du jeu.
