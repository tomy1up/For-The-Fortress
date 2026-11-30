# Emblèmes du bilan de partie

Proposition du 30 novembre 2026 essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (ab74d253), à brancher.

![Comparaison à taille de jeu](essais/bilan_resultat_v0275/Bilan_avant_apres.png)

[Vue du bilan complet, défaite de la Horde](essais/bilan_resultat_v0275/Bilan_defaite_Horde.png)

## Ressources et affichage

Les trois PNG transparents de 32 × 32 px sont dans `prototype/assets/ui/combat/summary/`.

| Titre existant | Image | Condition |
| --- | --- | --- |
| Victoire | `victory.png`, couronne dorée | Phase `victory` et `_run_finished()` |
| Défaite | `defeat.png`, écu fendu corail | Phase `defeat` |
| Carte terminée | `continue.png`, deux chevrons bleu-gris | Phase `victory`, parcours encore en cours |

Dans `_build_run_summary()`, placer l’emblème en (24, 20) par rapport au panneau. Décaler le début du titre de x = 24 à x = 67 en gardant y = 18 et son bord droit à x = 400. Choisir l’image avec le titre dans `_populate_run_summary()`. L’emblème est commun aux onglets et ignore la souris.

## Contrôles

Douze captures à taille native couvrent les trois situations dans les deux factions, avec l’onglet Essentiel en victoire, Vagues en défaite et Défenseurs après une carte intermédiaire. Le titre, la phase, le numéro de vague, les PV et l’or concordent avant et après. La différence d’image se limite à la zone du titre. Les quatre suites ciblées du bilan et du rapport de partie totalisent 703 contrôles réussis. L’affichage a été essayé sur une copie locale.
