# Intégration des visuels validés (v0.272)

**Statut.** Branchement par Claude Code de lots de Codex notés validés par le porteur les 28 et 29 novembre 2026 dans sa boîte aux lettres ; intégration demandée par le porteur le 29 novembre 2026 (« Oui, intègre-les »). Aucune règle de combat ne change. Le rendu en jeu attend l'avis du porteur.

| Lot | Validation notée par Codex | Fiche |
| --- | --- | --- |
| Golem de magma : marche, éclatement | `9c4ae96e`, `f70b7100` | `Visuels_Golem_Braise.md` |
| Braise : course, extinction | `78fb84a8`, `67de7243` | `Visuels_Golem_Braise.md` |
| Scorpion des dunes : pose, course, élimination | `270afb28`, `5c40a3ae`, `acac6997` | `Visuels_Scorpion_Dunes.md` |
| Taupe des galeries : pose, marche, passage sous terre, élimination | `786499f8`, `98444613`, `720f1976`, `2e73e8ce` | `Visuels_Taupe_Galeries.md` |
| Crabe pilleur : pose, marche avec entrée de face | `5c5be361`, `2fefd428` | `Visuels_Crabe_Pilleur.md` |
| Paladin du Rempart : pose, garde, éclat de lumière | `8930b81a`, `74f5a44e`, `97edcd02` | `Visuels_Paladin_du_Rempart.md` |
| Seigneur de guerre : pose, garde | `8cb9733c`, `5534c567` | `Visuels_Seigneur_de_guerre.md` |

**Restent sur `art/codex` :**
- en attente de l'avis du porteur : l'élimination du Crabe, le laurier des chapitres héroïques, les Courants ascendants ;
- pas prêts d'après Codex : la frappe au sol et le cri du Seigneur de guerre (raccords à la garde et dessins intermédiaires à finaliser).

Les fichiers validés ont été repris un par un depuis `art/codex` (pas de fusion). Les icônes et l'aura des champions, ainsi que le Bouquetin, étaient déjà intégrés (v0.265).

## Attaquants

- **Poses et teintes.** Le Scorpion, la Taupe et le Crabe ont leur dessin. Il ne reste aucune silhouette provisoire teintée.
- **Marches.** Foulée liée à la distance parcourue ; la pente est dessinée dans les planches. Le Crabe a quatre vues sans miroir : la pièce reste dans la même pince.
- **Éclatement du Golem.**
  - La planche joue au sol, sous les unités, à la place du disque et de l'anneau. Le Golem s'efface en 0,10 s.
  - Les deux Braises s'écartent de 7 à 13 px en sens opposés, puis rejoignent leur position de combat en 0,38 s. Leurs jauges reviennent à 0,25 s.
  - **Choix de branchement.** L'éclatement et la naissance des Braises s'affichent à l'arrivée du projectile, comme les autres coups (retour du porteur du 16 novembre 2026). Jusque-là, le Golem reste intact et les Braises sont cachées ; l'avance qu'elles ont prise dans le modèle est rattrapée en 0,38 s.
- **Éliminations.** La Braise, le Scorpion et la Taupe s'effacent sur place (0,07, 0,13 et 0,18 s) et une planche au sol remplace les particules. Les éliminations proches partagent un effet, agrandi de 14 % par ennemi jusqu'à trois. Les fiches ne précisent cet agrandissement que pour la Braise : il est étendu aux deux autres par cohérence.
- **Passage sous terre de la Taupe.** Entrée sur 0,20 case, monticule qui roule, sortie sur 0,21 case, y compris la remontée anticipée avant la dernière case. La pose de marche s'enfonce et se rogne au ras du sol. Une Taupe achevée sous terre par une malédiction ne montre que l'effet au sol.

## Unités héroïques

- **Paladin.** Trois vues de frappe selon la hauteur de la cible. L'éclat part de la tête du marteau à 0,46 s et arrive à 0,63 s, sur la position prévue de la cible vivante. Les PV, l'élimination et le début du ralentissement s'affichent à cet instant.
- **Seigneur de guerre.** Garde animée seulement. En attendant sa frappe, un bref élan du dessin marque chaque coup (réglage de prototype). Il n'a donc plus la frappe provisoire empruntée au Chef de guerre vétéran.

## Format des planches

Champ facultatif `columns` : planche en grille, lue de gauche à droite puis de haut en bas, 120 images au plus (demande de Codex). Sans ce champ, la bande horizontale de 64 images au plus ne change pas. Aucune planche livrée ne l'utilise encore.

## Technique

- **Modèle** : une Braise née d'un Golem porte `birth` (Golem, rang, distance de naissance), lu par le rendu seulement.
- **Rendu** (`valley_view.gd`) : `ember_birth`, `ember_offset`, `_draw_golem_bursts`, `ELIMINATION_SHEETS`, `burrow_entry`, `burrow_exit`, `sunk_pose`, `paladin_variant`, `paladin_aim`, `projectile_flight`.
- **Test** : `test_visuals_v272.gd` (134 contrôles), dont l'absence des lots non validés. Assertions de teinte, d'ancrage et de planche adaptées comme le prévoyaient les fiches.

## Contrôles

- **Combat identique** : 112 études de 30 parties comparées ligne à ligne à la v0.271 (14 missions, deux factions, Normal et Héroïque), aucune différence.
- **Planches de contrôle** rendues sur un bureau caché et regardées : marches des quatre attaquants, éclatement avec et sans projectile, extinction, éliminations, passage sous terre sur deux routes, frappe du Paladin, garde du Seigneur.

- **Régression** : 160 suites sur 160, 267 791 contrôles Godot, 17 tests Python. Paquet Windows : 1 050 cas et 752 contrôles de sources.
- **Régression visuelle.** Les images de référence datent du 17 novembre 2026 et sont périmées : 215 écarts sur 227 captures, les mêmes nombres en v0.271 et en v0.272. Les 267 captures des deux versions ont donc été comparées entre elles : aucun écart au-delà des tolérances. Les références restent à renouveler, après les avoir regardées.

## Limites

- Les deux Braises se recouvrent encore une fois côte à côte sur la route, comme le note la fiche de Codex.
- Les poussières du Scorpion et de la Taupe sont discrètes, aux échelles des fiches.
- Aucun essai en jeu par le porteur ; lecture à vitesse ×2 non regardée.
