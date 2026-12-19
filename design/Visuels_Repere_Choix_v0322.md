# Boutique · retrouver la recrue choisie

Maquette du 13 décembre 2026 sur la v0.322. Coche acceptée provisoirement par le porteur le 13 décembre 2026.

![Trois positions de la coche](essais/repere_choix_v0322/Reperes.png)

[Alliance](essais/repere_choix_v0322/Alliance.png) · [Horde](essais/repere_choix_v0322/Horde.png) · [Sans renfort](essais/repere_choix_v0322/Sans_renfort.png)

Le cadre doré désigne la page consultée. La coche désigne la quatrième recrue retenue pour la mission. Les captures réunissent les propositions de navigation, de composition, de statistiques, de conditions et de solde dans un atelier local.

## Intégration proposée

À chaque rafraîchissement, chercher selected_shop_type(faction) dans all_cards. Une seule coche sur le portrait correspondant, y compris si la page affichée change. Masquer le repère sans sélection ou si la progression est indisponible. Une amélioration seule ne sélectionne aucune unité.

Dans la paire, centrer la coche à x 20 ou 57 et y 45. Disque sombre de rayon 9, cercle vert de rayon 7,5 et coche claire de 2 px. Autoriser le débordement sous le bouton et ignorer la souris. Conserver le nom du choix dans le bandeau et signaler la sélection dans l’infobulle de la paire.

## Contrôles

80 positions dans Godot à 1280 × 800, chaque recrue sur sa propre page puis sur une autre. Retrait vérifié pour chaque faction. Dix paires de captures avec et sans repère, différences limitées à la coche, aucune différence sur profil bloqué ou sans choix. Profil inchangé par le rendu. Sur le jeu actuel les suites test_shop_interface, test_shop_pick, test_shop_profile et test_shop_v302 passent avec 7 170 contrôles Godot et 17 tests Python. Intégration dans le jeu à venir.
