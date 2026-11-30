# Repère de la Tortue gardienne pendant le survol

Maquette du 30 novembre 2026 sur copie de la v0.275. Validé pour le prototype le 30 novembre 2026 (4e1aa720), à brancher.

Au survol d’un ennemi dont la Tortue gardienne absorbe une partie des dégâts, un petit bouclier bleu apparaît à côté de la barre de vie de la tortue. Le chevron doré reste sur la cible inspectée. Si le joueur survole la tortue elle-même, le chevron suffit à l’identifier.

![Avant-après à taille de jeu](essais/gardienne_survol_v0275/Gardienne_survol_avant_apres.png)

[Écran complet côté Horde](essais/gardienne_survol_v0275/Gardienne_Horde_ecran_complet.png)

## Dessin

Parmi les liens de `inspected_protection_links()`, prendre celui dont `enemy_id` correspond à `inspected_enemy_id`. Dessiner le bouclier après les acteurs, uniquement si la barre de la gardienne est visible. Depuis le milieu du bord supérieur de cette barre, prendre le point à `(+20, +14)` et appliquer les décalages `(-5,-15)`, `(0,-17)`, `(5,-15)`, `(4,-10)`, `(0,-6)` et `(-4,-10)` en pixels logiques. Fond `#BDE4E9`, contour `#172B33` sur 2 px, trait vertical de `(0,-14)` à `(0,-9)` en `#467482` sur 1,5 px. Dessiner le chevron d’inspection au-dessus en cas de superposition.

## Vérifications

Vingt captures de combat sur les deux factions, avec la gardienne proche ou en retrait, la gardienne directement inspectée, un ennemi sans protection et une vague sans survol. Le bouclier apparaît seulement dans les cas de transfert. Les PV, les liens et le contenu de la fiche sont identiques avant et après. Les 36 contrôles de la suite d’inspection de la gardienne réussissent sur la copie. Le branchement reste à faire.
