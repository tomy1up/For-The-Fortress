# Prototype v0.324 — Page de la boutique : statistiques, conditions, solde après achat, pages, quatrième recrue et coche du choix

- **Statistiques** : chaque recrue montre trois cadres, recrutement, dégâts par tir et délai entre deux tirs. Les effets particuliers gardent une ligne en dessous, avec leur pictogramme.
- **Conditions de déblocage** : une recrue encore à acheter montre en jauges les missions réussies sur le seuil demandé et les PO manquantes. Chaque jauge disparaît dès que sa condition est remplie.
- **Solde après achat** : au survol ou au focus d'un achat possible, le solde montre la recrue, le solde actuel et ce qui resterait après l'achat ou l'amélioration.
- **Pages** : dix boutons à deux portraits ouvrent directement chaque page ; la page affichée se soulève avec un filet doré. Les boutons voisins raccourcissent (« Sans renfort », « ◀ », « ▶ », « Retour · Échap »).
- **Recrue choisie** : une coche verte la retrouve dans la barre des pages, et un bandeau sous le titre montre les trois unités habituelles et la quatrième recrue, avec les signes de la campagne.

**Aucune règle ni valeur de jeu ne change.** Les règles d'achat sont inchangées, et les textes d'avant restent les noms accessibles.

Maquettes de Codex acceptées provisoirement pour le prototype par le porteur les 12 et 13 décembre 2026 : `7f03353b`, `2d6379e6`, `5a660c50`, `9983bb49`, `4594c35c`, `867bd4aa`. C'est le premier des trois lots de la boutique. Fiche : `design/Boutique_page_v0324.md`.

## Contrôles

- **Régression complète** : 209 suites sur 209, 2 166 236 contrôles Godot, 17 tests Python. Le nouveau `test_shop_page_v324.gd` compte 17 899 contrôles ;
- **défauts introduits exprès** : 64, dont 63 détectés après l'ajout de quatre contrôles (libellés écrits en dur, jauge à 599 PO sur 600, recrue acquise sans missions ni PO, survol sous le comparatif). Le dernier retire la garde du profil bloqué dans l'aperçu du solde : il ne peut pas jouer, puisque les boutons d'achat sont alors inactifs ;
- **ateliers de Codex** rejoués avec le jeu branché, en vérification seule : toutes les assertions passent, avec les mêmes nombres. Les 94 images sont identiques au pixel près à ses maquettes rejouées sur la v0.323 ;
- **paquet** : 1 050 cas sans erreur, 1 232 contrôles de sources. Sur 1 049 captures comparées à la v0.323 :
  - 479 sont identiques et 559 ne diffèrent que par le numéro de version ;
  - 8 changent dans la boutique et ses comparatifs, la page restant visible sous le voile du comparatif ;
  - 3 changent par une image d'animation ;
- **régression visuelle** sur l'export, bureau caché : les 2 boutiques ont changé ; je les ai regardées, puis j'ai mis à jour leurs références. Passage final : 251 captures sans écart.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Libellés, couleurs et tailles sont ceux des maquettes ; ils restent des réglages et habillages de prototype à confirmer.
