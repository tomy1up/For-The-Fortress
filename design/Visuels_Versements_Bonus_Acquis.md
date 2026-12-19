# Versements d’or dans les bonus acquis

Maquette contrôlée sur le Gué en v0.296, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Trésor de guerre et Fortune royale après le versement](essais/versements_acquis_v0296/Versements_bonus_acquis.png)

[Voir l’inventaire complet côté Horde](essais/versements_acquis_v0296/Inventaire_Horde.png)

Après l’achat du bonus, la ligne de versement indique « 100 or versés » pour Trésor de guerre et « 150 or versés » pour Fortune royale. La réduction de 20 % de Fortune royale reste sur sa propre ligne. Les offres continuent d’annoncer le montant à venir.

## Pour l’intégration

- Dans la liste des bonus acquis, utiliser le montant de `bonus_gold_change` pour R-42 et R-59. L’acquisition vaut confirmation du versement. La ligne décrit le montant reçu, qui reste le même après avoir dépensé l’or.
- Adapter uniquement la ligne de versement de la présentation acquise. Garder la remise de Fortune royale et le comportement de la fiche de détail. Vérifier la lisibilité lorsque les pictogrammes du lot bonus seront intégrés.

## Contrôles de l’atelier

20 captures en Alliance et en Horde, avec deux et huit cartes. Quatre essais ont choisi successivement les deux bonus. Le moteur confirme les versements de 100 et 150 or, puis la remise sur l’achat d’un défenseur. Réouvrir ou consulter l’inventaire ne crédite aucun or. Après achat du défenseur, le montant déjà versé reste lisible et identique. Deux suites ciblées réussies, 487 contrôles Godot et 17 tests Python.
