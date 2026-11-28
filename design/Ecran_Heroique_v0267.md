# Encart et fiche de l'Héroïque (v0.267)

**Statut.** Choix du porteur du 28 novembre 2026. Parmi trois propositions (encart seul, fiche seule, encart et fiche), il a retenu **l'encart et la fiche**. La mise en page et l'habillage sont des réglages de prototype à confirmer ; Codex pourra les habiller.

## Pourquoi

Jusqu'ici, l'écran de campagne ne montrait pas ce qui attend le joueur dans un chapitre héroïque :
- les traits possibles des champions n'apparaissaient qu'au survol du détail de la mission ;
- les bonus héroïques débloqués n'étaient visibles nulle part avant la partie.

## L'encart

Dans l'onglet **Héroïque** seulement, à droite du chemin des missions, un encart « Héroïque · chapitre N » montre :
- les **pictogrammes des traits possibles** des champions, avec le nom et l'effet de chaque trait au survol ;
- le nombre de **bonus héroïques débloqués** (« 12 sur 15 ») ;
- les **nouveautés du chapitre**, en doré :
  - nouveau trait ;
  - nouveau bonus ;
  - premiers rappels au chapitre 3 ;
  - deux rappels et troisième choix héroïque au chapitre 11 ;
  - champions à deux traits au chapitre 16 ;
- un bouton **« Voir le détail »**.

## La fiche

Le bouton ouvre une fiche plein écran, comme l'aperçu des ennemis. Échap ou « Retour au parcours » la referment.

- **Rappel des règles** : un champion par vague à partir de la vague 3 (+50 % de PV, or doublé), et vagues des choix héroïques du chapitre (4 et 8, ou 2, 4 et 8 à partir du chapitre 11).
- **Champions** : chaque trait possible, avec son pictogramme, son nom dans sa couleur et son effet. La nouveauté du chapitre est marquée « NOUVEAU ».
- **Bonus héroïques** : chaque bonus débloqué, avec son nom, son effet court et sa portée (description complète au survol). La nouveauté est marquée.
- Le nombre de bonus héroïques encore à découvrir.

## Technique

- **Fiche** : `prototype/scripts/heroic_overview.gd` (nouveau, déclaré dans les trois listes d'export).
  - Fonctions `new_traits(chapitre)`, `new_bonuses(chapitre)`, `chapter_news(chapitre)`, `trait_icon(id)` (planche de Codex `assets/effects/champions/traits.png`) et `listing()`.
- **Encart** : `prototype/scripts/campaign_screen.gd` (`heroic_box`, `_refresh_heroic_box`, `_heroic_detail`). La fiche bloque l'écran derrière elle comme l'aperçu des ennemis.
- **Capture de contrôle** : `--capture-heroic-overview` (`main.gd`) ouvre la fiche du chapitre affiché.
- **Test** : `test_heroic_overview.gd` couvre :
  - les nouveautés annoncées une seule fois ;
  - les pictogrammes ;
  - l'encart absent de l'onglet Normal ;
  - le contenu, l'ouverture et la fermeture de la fiche, dans les deux factions.

## Limites

- Habillage provisoire, dessiné avec les styles existants de l'écran de campagne.
- Les effets courts des bonus sont ceux des cartes ; les plus longs sont abrégés, et la description complète reste au survol.
