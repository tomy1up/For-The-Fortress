# En-tête des talents

Maquette contrôlée sur la v0.294 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. L’emblème identifie la faction. Le compteur de gauche regroupe les points à placer et les points débloqués. À droite, le livre indique l’XP cumulée et l’XP qui reste avant le prochain point.

![En-tête des talents avec points à placer](essais/entete_talents_v0294/Talents_proposition.png)

[Voir l’écran actuel](essais/entete_talents_v0294/Talents_avant.png) · [Voir le plafond pour la Horde](essais/entete_talents_v0294/Talents_plafond.png) · [Voir la sauvegarde indisponible](essais/entete_talents_v0294/Talents_indisponibles.png)

## Pour l’intégration

- Dans `meta_screen.gd`, utiliser les données déjà calculées par `refresh`. Reprendre `alliance_48.png`, `horde_48.png`, `talent_24.png` et `xp_24.png`. L’emblème occupe une zone de 38 × 38 px à (32, 18). Le nom commence à x = 78.
- Placer le compteur de points à (32, 62) au format 384 × 39 px. Mettre la quantité à placer en évidence quand elle est positive. Conserver l’infobulle sur les points et les PO.
- Placer le panneau du prochain point à (924, 52) au format 324 × 52 px. La barre mesure 306 × 4 px. Elle continue à représenter l’intervalle entre le dernier seuil atteint et le suivant, comme dans l’écran actuel. Au plafond, afficher « Plafond atteint » et l’XP cumulée. Si la progression est indisponible, garder l’alerte et les valeurs masquées.
- Rafraîchir les valeurs après une affectation ou une réinitialisation. Les arbres, positions et interactions restent hors du changement visuel.

## Contrôles

Dix états vérifiés dans les deux factions, 22 captures et 414 contrôles de référence. Cas de profil neuf, point imminent, plafond, sauvegarde indisponible et solde d’XP à dix chiffres. Affectation vérifiée et compteurs recalculés. Les différences de pixels restent dans l’en-tête. Maquette sans modification du jeu.
