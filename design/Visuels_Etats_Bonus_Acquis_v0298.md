# États des bonus acquis avec les pictogrammes intégrés

Maquette contrôlée sur le Gué en v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Protections et Dernier souffle dans les cartes avec pictogrammes](essais/bonus_etats_v0298/Etats_bonus_acquis.png)

[Voir l’inventaire complet avec le Trésor de guerre et la Fortune royale](essais/bonus_etats_v0298/Inventaire_Horde.png)

Les cartes montrent déjà un pictogramme à côté de l’effet. Dans le repère d’état, les losanges de la Herse et de la Muraille vivante et les libellés « Disponible » ou « Utilisé » du Dernier souffle suffisent. Le repère reprend l’alignement du bouton de détail. Les lignes d’or versé tiennent avec la colonne de pictogrammes intégrée.

## Pour l’intégration

- Dans la liste, garder le pictogramme d’effet en place et retirer l’icône répétée de la pastille d’état. Dans les fiches détaillées, conserver l’icône prévue par les maquettes précédentes puisque la colonne d’effets y disparaît.
- Réserver un cadre de 22 px de haut à 5 px au-dessus du bouton. Diamants de 10 px au pas de 13 px. Pour ces cartes, réserver la place à partir de la hauteur réellement utilisée par le texte de portée. Les zones de clic des boutons restent celles du jeu.
- Garder le texte « versés » dans la ligne de versement des bonus acquis et la réduction de Fortune royale sur sa propre ligne. Vérifier les offres et les fiches détaillées au branchement.

## Contrôles de l’atelier

16 captures sur la v0.298, trois et huit cartes dans les deux factions. L’atelier peuple l’inventaire pour éprouver son encombrement. Le jeu consomme les deux protections puis déclenche le Dernier souffle en combat. Les comparaisons portent sur l’inventaire de bonus acquis. Deux suites ciblées réussies, 20 269 contrôles Godot.
