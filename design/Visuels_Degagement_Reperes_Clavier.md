# Dégagement des repères de case

Affinage de la maquette des touches acceptée le 2 décembre, accepté pour le prototype par le porteur le 4 décembre 2026, à brancher. Un cartouche déjà dégagé garde sa place. Si son numéro empiète encore sur un défenseur, un socle voisin ou la forteresse, on cherche une place autour du même losange. Le trait reste court et relié à la case d’origine.

![Comparaison des repères à taille de jeu](essais/touches_degagement_v0294/Touches_degagement_comparatif.png)

[Voir la mission 145 en plein écran](essais/touches_degagement_v0294/Mission_145_taille_jeu.png)

## Pour l’intégration

- Prendre la maquette validée dans [Repères de case au clavier](Visuels_Numeros_Clavier.md#dégagement-des-cartouches-sur-la-v0294) comme point de départ. Après avoir posé les six cartouches, parcourir les cases dans le même ordre. Ne chercher un remplacement que lorsqu’un rectangle, avec sa marge de 1 px, touche un défenseur, un autre losange ou la zone de protection de la forteresse. Pour cette mesure, la zone de protection s’étend de −40 à +45 px horizontalement et de −65 à +22 px verticalement autour du centre de la forteresse.
- Essayer d’abord les cinq places déjà prévues, puis `(35, 18)`, `(−35, 18)`, `(45, 12)`, `(−45, 12)`, `(43, −9)`, `(−43, −9)`, par rapport au centre de la case. Garder la première place dégagée qui respecte la zone de carte et les autres cartouches. Si aucune place ne convient, conserver le placement précédent.
- Pour les nouvelles places, le trait suit l’axe entre le centre du losange et celui du cartouche. Il commence au bord du losange de demi-axes 26 et 13 px. Il se termine au bord du cartouche de demi-axes 9 et 8 px. Écarter une place si le trait traverse un encombrement de défenseur, la zone de protection de la forteresse, un losange voisin, un autre cartouche ou son trait.
- Garder le style de la touche sélectionnée, la durée de 2,5 s et l’effacement. Cette maquette déplace uniquement les cartouches temporaires de l’interface et leurs traits. L’ordre de profondeur du plateau reste celui du jeu.

## Contrôles et limites

200 missions, deux factions et quatre peuplements pour 9 600 placements. Les défenseurs sont mesurés avec leur rectangle de repos, dans leurs deux orientations. La forteresse est mesurée par sa zone de protection, donc un contact compté peut être invisible dans la capture. Les ennemis en mouvement ne font pas partie du relevé.

| Contact mesuré | Rendu actuel | Maquette validée | Affinage |
| --- | ---: | ---: | ---: |
| Encombrement fixe d’un défenseur | 612 | 308 | 169 |
| Losange voisin | 290 | 4 | 0 |
| Zone de protection de la forteresse | 342 | 338 | 36 |
| Autre cartouche | 0 | 0 | 0 |
| Hors zone de carte | 0 | 0 | 0 |

439 cartouches déplacés par rapport à la première maquette. Seize captures Godot sur quatre configurations et trois missions, avec déclenchement au clavier et vérification que le rendu hors du plateau ne change pas. Les 41 924 contrôles de référence des repères passent sur la v0.294. La maquette et le relevé ne modifient aucun fichier du jeu. [Mesures](essais/touches_degagement_v0294/Mesures.json)
