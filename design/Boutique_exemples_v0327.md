# Comparatif de la boutique : exemples chiffrés, rôles et déblocage (v0.327)

**Statut.** Quatorze maquettes de Codex (branche `art/codex`) sont branchées dans cette version. Le porteur les a acceptées provisoirement pour le prototype le 14 décembre 2026 (« Accord provisoire du porteur le 14 décembre 2026. Tu peux intégrer »), et a demandé la suite du branchement le 17 décembre 2026. Codex les a dessinées l'une sur l'autre, de l'atelier « trajet-comparatif-323 » à « choixfixe-comparatif-324 », au-dessus du comparatif de la v0.326.

**Correction.** La v0.326 affirmait que toutes les maquettes acceptées de la boutique étaient branchées, et que « Trajet de la cible » attendait l'avis du porteur : c'était faux. Le porteur avait donné son accord le 14 décembre. Restent à brancher après cette version :
- trois maquettes de l'amélioration héroïque, avec l'accord du porteur : `77960339`, `fb90b233`, `95b85672` ;
- « Statuts cumulés » dans la fiche des attaquants `a2018d08`, acceptée le 11 décembre ;
- dix entrées marquées « Accord de principe pour intégration » par Codex, sans mention du porteur : à faire confirmer par lui avant tout branchement.

**Aucune règle ni valeur de jeu ne change.** Le comparatif lit le catalogue et le modèle de combat sans les modifier. Libellés, couleurs et tailles sont ceux des ateliers de Codex : ce sont des réglages et habillages de prototype à confirmer.

## Exemples des effets

- **Trajet de la cible** (`f36b3373`) : la ligne du ralentissement devient « Trajet de la cible en 3 s », avec « Vitesse normale » et « Vitesse −40 % ». Chaque colonne montre la distance parcourue en 3 s, la cible ralentie à 60 % de la normale (`Model.SLOW_FACTOR`).
- **Marque** (`186ac461`) et **aura** (`d99a4b99`) : un exemple chiffré du tir direct d'un allié, l'Archer pour l'Alliance et la Hache pour la Horde, avec son portrait, sa valeur et sa barre. La colonne de droite montre la part gagnée (`df98fb` pour la marque, `70e5ac` pour l'aura). L'aura rappelle que le porteur ne reçoit pas sa propre aura.
- **Butin** (`51496917`) : « Or de combat · exemple » pour une élimination de 5 or. Une pièce par or, 11 pièces sous pillage (+120 %), les pièces gagnées séparées par un trait.
- **Cible blessée** (`0918c7b8`) : deux pastilles de PV, « 100 % » et « < 100 % », et la part du bonus sur la barre des dégâts.
- **Profils** (`37822742`) : les lignes « Lourds », « Petits » ou « Rapides » montrent les portraits des ennemis concernés, et l'écart en pourcentage (« +80 % », « −50 % ») remplace le multiplicateur.
- **Route** (`85dace8d`) : un loup avance sur trois segments jusqu'à la forteresse ; les bornes du trajet (35 % et 65 %) s'affichent au survol.
- **Vétérans** (`e406cd1f`) : sept paliers de hauteur croissante, de l'achat à six vagues, allumés jusqu'au nombre de vagues comparé ; la valeur de chaque palier apparaît au survol.
- **Délai des explosions** (`c271cf61`) : « Si la cible meurt sous 4 s », un pictogramme par déclenchement et un segment par seconde de délai.

## Comparaison au renfort choisi

- **Rôles** (`cd4fc758`) : un bandeau par unité, avec le pictogramme du rôle et un titre court. Au survol : le compromis par rapport à l'unité de base de la famille.
- **Talents communs** (`bd90bea7`) : quand les deux unités partagent leur famille, un seul portrait centré, relié aux deux colonnes, sous « Talents en commun ».
- **Déblocage du renfort comparé** (`c94b8d83`) : un bandeau en bas de la fiche avec le portrait et le nom de la recrue, son prix, puis ses conditions (missions réussies, PO manquantes) ou le solde après achat. Une recrue déjà débloquée l'indique, avec son amélioration éventuelle.

## Navigation et pied

- **Recrues voisines** (`00907c6e`) : chaque flèche porte la pastille de statut de la voisine (choisie, débloquée, verrouillée, PO manquantes). Le survol donne son nom et son statut.
- **Coche du renfort choisi** (`e2f96346`) : elle passe du pied de la fiche à côté du portrait de la recrue.
- La coche détachée d'un profil sans renfort choisi est libérée avec la boutique (signalement de Codex du 14 décembre 2026).

## Code

- **`shop_comparison.gd`** : `_slow` et la classe `Travel` ; `_ally_example` pour la marque et l'aura ; `_loot` ; pastilles de `_wound` ; portraits de `_profiles` ; `_path` ; paliers de `_veterans` ; pictogrammes et segments de `_trigger` ; `_role_chip` ; famille commune dans `_pair_view` ; `_offer` ; `_neighbour`.
- **`shop_screen.gd`** : `_notification` libère la coche détachée.
- **Test** : `test_shop_comparison_v325.gd` gagne les contrôles des quatorze maquettes et un passage sur un profil de 80 missions et 1 000 PO, pour les recrues encore verrouillées. Les exemples sont recalculés par le combat : tir allié marqué ou dans l'aura (à 4,19 et 4,21 cases), gain d'une élimination sous pillage, distance parcourue sous ralentissement, multiplicateurs par type d'ennemi et par position sur la route.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les exemples supposent un tir direct sans talent ; les synergies et les talents changent les valeurs en combat.

## Contrôles

- **régression complète** : 210 suites sur 210, 2 184 789 contrôles Godot, 17 tests Python. `test_shop_comparison_v325.gd` passe à 18 093 contrôles ;
- **défauts introduits exprès** : 30 sur le nouveau code, tous détectés, et le témoin sans défaut reste propre ;
- **ateliers de Codex** rejoués avec le jeu branché : « voisins-comparatif-324 » 90 images et « choixfixe-comparatif-324 » 48 images, identiques au pixel près à ses maquettes rejouées sur la v0.324 ;
- **paquet** : 1 050 cas sans erreur, 1 233 contrôles de sources ; seuls les deux comparatifs capturés changent (statut de la voisine), en plus de 5 images d'animation ;
- **régression visuelle** sur l'export : 251 captures sans écart.
