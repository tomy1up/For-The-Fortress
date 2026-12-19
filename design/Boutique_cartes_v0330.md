# Cartes et aperçus de la boutique (v0.330)

**Statut.** Dix maquettes de Codex du 14 décembre 2026, notées « Accord de principe pour intégration ». Le porteur a confirmé son accord et demandé leur branchement le 19 décembre 2026.

**Aucune règle ni valeur de jeu ne change.** La boutique lit le profil et le catalogue. Couleurs et tailles viennent des maquettes de Codex : ce sont des réglages et habillages de prototype à confirmer.

## Ce que montrent les cartes

![Deux recrues améliorées de la Horde](essais/boutique_cartes_v0330/Ameliorees.png)

- **Rôle** : le pictogramme du comparatif précède le rôle de la recrue.
- **Famille de talents** : portrait et nom de l'unité de base, après « Talents partagés avec ».
- **Dégâts secondaires** : « Dégâts par rebond », « Dégâts par voisin », « Brûlure » ou « Malédiction », valeur de base puis nombre de cibles ou échéances. Les colonnes restent les mêmes avant et après l'amélioration.
- **Recrue améliorée** (`a82cae22`) : les dégâts du Normal restent, ceux de l'Héroïque et du Mythique s'ajoutent dans une pastille violette.

![Conditions de l'amélioration](essais/boutique_cartes_v0330/Conditions.png)

- **Conditions de l'amélioration** (`b88defd7`) : une recrue acquise montre ce qui manque, missions du Normal à gauche et PO à droite. S'il manque une seule condition, elle passe à droite et « Débloquée définitivement » reste à gauche.

## Aperçus avant le clic

![Renfort envisagé](essais/boutique_cartes_v0330/Renfort_envisage.png)

- **Choisir pour la mission** : au survol ou au clavier, une flèche mène de la quatrième case à la recrue envisagée. La coche reste au choix enregistré jusqu'au clic.
- **Sans renfort** : même bandeau, avec la case libre « + ».
- **Un seul aperçu à la fois** : le solde projeté et le renfort envisagé ne s'affichent jamais ensemble. La dernière action l'emporte.
- **Retour** : en quittant un bouton, celui qui reste survolé ou ciblé au clavier reprend la main. Un changement de page, le comparatif ou un clic annule tout aperçu. Un bouton inactif ne change rien.

![Gains au survol de l'achat](essais/boutique_cartes_v0330/Survol_achat.png)

**Conséquence sur la v0.328** : au survol de l'amélioration, la ligne des dégâts secondaires suit la nouvelle grille, comme le demande la fiche d'alignement de Codex. La valeur de base ne bouge plus et la pastille violette s'ajoute, au lieu de la phrase « avant → après ». Le cadre « Dégâts par tir » garde sa forme de la v0.328.

## Code

- **`shop_screen.gd`** : `_show_identity`, `_show_effect_row`, `gate_conditions` étendu aux recrues acquises, `_show_slot`. Un seul état, `preview_button`, décide de l'aperçu : deux projections ne peuvent pas coexister.
- **Tests** : nouveau `test_shop_cards_v330.gd`, avec de vrais mouvements de souris pour les retours. Les attentes de `test_shop_page_v324.gd`, `test_shop_v302.gd` et `test_shop_heroic_v328.gd` qui décrivaient l'ancienne présentation sont adaptées.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- La pastille des dégâts par tir frôle le bas du libellé « Dégâts par tir », comme sur la maquette.

## Contrôles

- **régression complète** : 213 suites sur 213, 2 198 457 contrôles Godot, 17 tests Python. Des contrôles ont ensuite été ajoutés au nouveau `test_shop_cards_v330.gd`, relancé seul : 7 919 contrôles sans échec ;
- **défauts introduits exprès** : 26 détectés sur 27 après cet ajout. Le dernier (aperçu gardé après « Sans renfort ») n'a aucun effet visible, car le bouton devient inactif au clic ; le témoin sans défaut reste propre ;
- **ateliers de Codex** rejoués avec sa grille finale des dégâts secondaires : 176 images, 156 identiques au pixel près. Pour les 56 images des conditions de l'amélioration, seule la zone du statut et des boutons est comparée. Les 20 autres diffèrent seulement sur la carte survolée, où le jeu montre les gains de la v0.328, absents de l'atelier. L'atelier propre à `a82cae22` n'a pas été rejoué : ses pastilles sont contrôlées dans l'atelier d'alignement, qui les remplace ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources. Sur 1 049 captures comparées à la v0.329, 479 sont identiques, 557 ne diffèrent que par le numéro de version, 8 montrent la boutique et 5 une image d'animation ;
- **régression visuelle** sur l'export, bureau caché : 251 captures, dont 249 sans écart. Les 2 autres sont les pages de la boutique, changées exprès : leurs références ont été regardées puis mises à jour.
