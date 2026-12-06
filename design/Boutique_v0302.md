# Boutique : états des recrues, avantages et compromis (v0.302)

**Statut.** Deux maquettes de Codex, acceptées pour le prototype par le porteur le 3 décembre 2026. Branchement demandé par le porteur le 6 décembre 2026 : « Oui, v0.302 ». Seconde moitié du lot 5 « Boutique et talents » de la revue de lisibilité ; la première moitié est la [v0.301](Talents_v0301.md). « Aperçu du prochain rang d'un talent » (`261cc9d7`) attend l'avis du porteur et n'est pas branché. Habillage de prototype, à juger par le porteur sur la version publiée.

- **États des recrues.** Un motif devant le statut de la carte dit pourquoi l'achat attend. Un cadenas fermé et « Dès N missions réussies » marquent le seuil de missions. Une bourse et « PO insuffisantes » signalent le manque de PO, le prix exact restant sur le bouton. Une unité acquise montre le cadenas ouvert et « Débloquée définitivement ». Son bouton devient « Améliorer · N PO », avec une bourse, ou un cadenas fermé tant que l'Héroïque n'est pas ouvert. Une unité améliorée montre la médaille et « +30 % de dégâts · Héroïque et Mythique », et son bouton devient « Amélioration acquise ». L'option choisie porte une coche dans son bouton et un libellé vert clair. Si la sauvegarde est à vérifier, un cadenas fermé précède « Progression indisponible » et les autres motifs attendent. Les boutons gardent leurs règles, leurs infobulles, leur place et leurs raccourcis.
- **Avantages et compromis.** Dans le comparatif, chaque ligne commence par son pictogramme : pièces, épée, chronomètre, viseur, puis explosion ou rebond, cibles, rayon et brûlure ou malédiction. Les libellés raccourcissent : « Recrutement », « Dégâts directs », « Intervalle de tir », « Portée ». La pile de pièces remplace « or » après les prix. Une pastille suit la valeur de l'unité de boutique. Un + vert marque un gain : prix ou intervalle plus bas, le reste plus haut. Un − rouge marque une contrepartie. Les flèches de la v0.292 disparaissent et le sens de la pastille s'affiche au survol. Une bourse précède « Déblocage définitif : N PO » ; la phrase sur les talents partagés reste. Le focus revient au bouton qui a ouvert le comparatif.

**Aucune règle ni valeur de jeu ne change.** Les états viennent des contrôles d'achat existants ; l'affichage ne modifie jamais le profil.

![États des recrues, avant et après](essais/boutique_v0302/Etats.png)

![Comparatif du Rôdeur elfe et du Grenadier gobelin, avant et après](essais/boutique_v0302/Comparatif.png)

![Comparatif des unités à explosion et à brûlure, avant et après](essais/boutique_v0302/Comparatif_effets.png)

## Maquettes reprises

| Élément | Lot de Codex | Acceptée par le porteur | Fiche (branche `art/codex`) |
|---|---|---|---|
| États des recrues | d44c12ec | 3 décembre 2026 | `Visuels_Etats_Boutique.md` |
| Avantages et compromis | 1980a4b5 | 3 décembre 2026 | `Visuels_Comparatif_Boutique.md` |
| Icônes `po_16` et `possedee_24` | 027a146d (lot 5B) | 2 décembre 2026 | `Visuels_Icones_5B.md` |

Réglages des maquettes, recopiés des scripts de Codex (`shop_marks.gd`) :
- **États des recrues.** Le statut cède 32 px à gauche. Son motif est centré dans une case de 24 × 28 px au début de la ligne : 16 px pour le cadenas fermé, la bourse et la médaille, 24 px pour le cadenas ouvert. Cadenas fermé tracé par le jeu en `#E2BE86` : anse en arc de 3,2 px de rayon, montants et corps de 1,5 et 1,4 px, trou de 0,8 px. Bourse ou cadenas du bouton d'achat en (16, 13), 16 px. Coche de 24 px en (14, 9) dans le bouton de choix, libellé inactif en `#C4E0C3`. Priorité : sauvegarde à vérifier, amélioration acquise, unité acquise, seuil de missions, PO.
- **Avantages et compromis.** Pictogrammes de 16 px en (24, ligne + 7), libellés en retrait de 24 px. Pastille de 18 × 16 px à x = 754, y = ligne + 7, arrondie à 4 px, filet de 1 px, signe tracé en 1,8 px. Gain en `#244338`, `#83BDA5` et `#DAF4CB` ; contrepartie en `#4A312E`, `#D69988` et `#FFCAB8`. Pastille seulement si les deux valeurs diffèrent et sont comparables ; les effets au déclenchement différent n'en ont pas. Bourse de 16 px 3 px sous le haut de la note, note en retrait de 24 px.

## Écarts avec les maquettes

- **Sauvegarde à vérifier avec des unités acquises.** Ce cas n'est pas dans les captures de Codex. Le jeu y montre les nouveaux libellés (« Améliorer », « Amélioration acquise »), le cadenas fermé devant le statut, et aucun motif dans les boutons ni coche.
- **Cadenas du bouton d'amélioration.** Le script de Codex le pose quand l'infobulle cite « 100 missions ». Le jeu teste directement l'ouverture de l'Héroïque, la condition qui produit cette infobulle. Le résultat est le même dans les 2 × 8 profils du test.
- **Effet de l'amélioration.** Le jeu calcule les « +30 % » à partir de la valeur de l'amélioration (`HEROIC_UPGRADE_BONUS`).
- **Flèches de la v0.292.** Elles restent dans le code pour calculer le sens de l'écart, mais elles ne sont plus dessinées.

## Contrôles

- Régression complète : 186 suites sur 186, 1 509 145 contrôles Godot, 17 tests Python. Nouveau test `test_shop_v302.gd` (6 945 contrôles) : réglages des maquettes (positions, tailles, teintes, textes, dessin du cadenas et des pastilles) écrits tels quels dans le test, pour qu'une constante modifiée par erreur soit vue. États des recrues : les douze scénarios de Codex comparés à son relevé (unité, motif du statut, motif du bouton, option choisie, boutons inactifs, statut). Puis toutes les pages des deux factions dans huit profils : les six de Codex, une amélioration ouverte sans PO, une sauvegarde à vérifier après des achats. Sur chaque carte : statut, retrait et motif, règles, infobulles, place, focus et raccourcis des boutons, coche et teinte de l'option choisie, place des libellés. Comparatif : les 40 fiches et 235 lignes du relevé de Codex, pictogramme de chaque ligne choisi comme dans son script, pastille seulement si les deux valeurs diffèrent, avec son sens, sa place et son infobulle, valeur à distance de la pastille, note et bourse, retour du focus. Redessin quand l'état change, profil jamais modifié, déclarations dans les trois listes d'export.
- Trois tests adaptés aux nouveaux libellés : `test_shop_comparison.gd` (prix sans « or », note du déblocage), `test_heroic_upgrades.gd` (« Améliorer » avec cadenas, « Amélioration acquise » et médaille) et `test_readability_v291.gd` (« PO insuffisantes » permis sur la carte, le prix reste sur le bouton).
- **Défauts introduits exprès** : 57, tous détectés ; un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.301 et en v0.302.
- Paquet Windows vérifié : 1 050 cas, tous terminés sans erreur, et 1 206 contrôles de sources (cinq de plus qu'en v0.301 : le script des repères et les deux icônes avec leur import), sur un bureau caché (aucune fenêtre sur l'écran du porteur). La première vérification s'est arrêtée sur une attente périmée de `verify_windows_export.py` (prix du comparatif suivis de « or ») ; corrigée, tests Python relancés, la seconde est passée en entier. Sur 1 049 captures, 504 changent : 493 seulement par le numéro de version affiché, 8 dans la boutique (catalogue, unités acquises et deux comparatifs par faction), 3 par une variation d'animation sans lien avec ce lot (22 à 43 px, comme dans les versions précédentes).
- Comparaison visuelle sur le jeu exporté : 249 captures sur 251 identiques aux références. Les 2 autres sont les boutiques de l'Alliance et de la Horde, où seules les bourses des boutons « Débloquer » s'ajoutent. Regardées puis renouvelées, elles repassent.
- Écrans de contrôle : 17 écrans rendus par le jeu dans les mêmes états que tes captures « après », dans les deux factions. Les 12 écrans des états des recrues ne s'écartent de tes captures que sur 0 à 8 pixels, aux bords des images importées (11 niveaux de couleur au plus). Les 5 comparatifs ne s'en écartent que sur les bords des pictogrammes, les bourses des boutons d'achat et les états des cartes visibles sous le voile (10 niveaux au plus), plus les portraits, redessinés depuis la v0.294 et déjà différents en v0.301. La v0.301 est identique au pixel à tes captures « avant » des états. Captures du paquet regardées (unités acquises de l'Alliance, comparatif du Grenadier gobelin). Planches avant/après dans `design/essais/boutique_v0302/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.

## Limites

- La comparaison avec les captures de Codex vaut pour une fenêtre de 1280 × 800 ; aucun essai en jeu par le porteur à ce stade.
- Les portraits du comparatif ont été redessinés après la v0.294, la version des maquettes. Ils diffèrent donc des captures de Codex, déjà en v0.301.
- Icônes 5B pas encore posées : `alliance_24`, `horde_24`, `heroique_24`, `talent_16`, `xp_16`, `cor_active_24`, `cor_warning_24`.
