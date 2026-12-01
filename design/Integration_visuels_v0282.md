# Intégration des lots validés du 29 novembre et de la nuit suivante (v0.282)

**Statut.** Dessins et réglages validés par le porteur pour le prototype, notés par Codex dans ses fiches (29 novembre au 1er décembre 2026) ; intégration demandée par le porteur le 1er décembre 2026 (« Oui, intègre-les »). Le code suit les essais de Codex (copies `courants-v0274`, `onglets-v0274`, `inspection-v0279`, `armes-fines-v0279`).

| Lot | Validé (commit de Codex) | Ce que le joueur voit | Fiche |
| --- | --- | --- | --- |
| Courants ascendants au sol | 29 novembre, regroupement compris | Filets de vent à l'annonce ; remous, saut et retour au sol des ennemis, ombre sur la route | `Visuels_Courants_Ascendants.md` |
| Élimination du Crabe | f8c20aff | Il s'affaisse sur place dans une gerbe de sable | `Visuels_Crabe_Pilleur.md` |
| Boucliers du Cor d'alarme | 66592895 | Dans les groupes serrés, petit écu doré et réserve courte au lieu de l'enveloppe | `Visuels_Cor_Alarme.md` |
| Lame du Seigneur de guerre | 16b15e4d | Plus de lame dédoublée pendant l'armé (sept poses) | `Visuels_Seigneur_de_guerre.md`, `Visuels_Departs_Heros.md` |
| Seigneur, cible qui dépasse la lame | cd44387f | Lueur au sol au lieu d'une étincelle à contresens | `Visuels_Heros_Deux_Sens.md` |
| Emblèmes de difficulté | 60f79dff | Écartés de 4 px du libellé | `Visuels_Onglets_Difficulte.md` |
| Portrait de l'ennemi inspecté | ed5aac92 | Portrait dans la fiche de survol | `Visuels_Portrait_Ennemi.md` |
| Entrée de l'ennemi inspecté | 6a99724e | Son étiquette d'entrée se remplit, un anneau marque le départ de sa route | `Visuels_Entree_Ennemi.md` |
| Filtrage des planches | af3256ff, 6e2f72f2, f9806529, 012c9b2c, c8769315, 742e1950, c5b9e46e, cf0a1911, b599f3c7, 0f885115, 32e8f630, bedf98bc | Contours plus doux en mouvement pour 22 unités de boutique et de base (63 planches) | `Visuels_Armes_Fines.md`, `Visuels_Filtrage_*.md`, `Visuels_Foudre_Givre.md`, `Visuels_Totem_Ancien.md`, `Visuels_Silhouettes_Siege.md` |

## Remarques

- **Règles** : `valley_model.gd` gagne seulement une information d'affichage sur le bond (ennemi, distance de départ, longueur). Le bond reste immédiat dans le combat ; 140 parties complètes sont identiques à la v0.281, dont 36 sur des missions à bonds, en Normal et en Héroïque.
- **L'Arbalète lourde garde son rendu** : son filtrage a été essayé par Codex et n'est pas retenu dans le lot validé.
- **Non repris** : le badge de butin du Marchand différé à l'impact, proposé par Codex (question au porteur).
- **Fichiers** : repris un par un depuis `art/codex`, sans fusion. Les 63 réglages d'import ne changent que `mipmaps/generate`. La planche du Seigneur est celle du lot validé (même empreinte que l'essai).
- **Courants** : un ennemi sous terre garde son rendu ; le repère provisoire reste en secours si les planches manquent.
- **À regarder** : sur les cartes où deux emplacements se touchent (mission 121, E2 et E4), le losange du second recouvre en partie le cartouche du premier, depuis les repères de la v0.280. Réglé en v0.286 : les étiquettes sont retirées (`Plateau_sans_etiquettes_v0286.md`).

## Contrôles

- Régression complète : 169 suites sur 169, 316 614 contrôles Godot, 17 tests Python. Nouveau test `test_visuals_v282.gd` (404 contrôles) : 63 planches importées avec leurs réductions, bonds image par image sur quatre missions, remous partagés, Crabe, boucliers selon la distance, entrée et portrait de l'ennemi inspecté, emblèmes.
- Deux passages précédents ont trouvé deux défauts de tests, corrigés : un ancien test exigeait l'absence de l'élimination du Crabe (`test_visuals_v272.gd`) ; celui des Vétérans tirait ses bonus au hasard et échouait quand le bonus 54 faisait monter l'unité de niveau (`test_veterans_v275.gd`, tirage fixé).
- **Combat inchangé** : 140 parties complètes identiques à la v0.281 (28 missions et boutique ; 36 parties sur neuf missions couvrant les bonds, en Normal et en Héroïque).
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Comparaison visuelle sur le jeu exporté : 251 captures ; 69 changent au-delà du numéro de version (emblèmes des menus, unités filtrées, boucliers), références renouvelées, puis 251 sur 251 au recontrôle. L'écart le plus grand porte sur 44 pixels à l'échelle de la référence.
- Regardés en situation : annonce et saut des Courants ascendants, élimination de deux Crabes, boucliers serrés et espacés, portrait et entrée de l'ennemi inspecté dans les deux factions, Seigneur dont la cible a dépassé la lame, onglets de difficulté.
- Aucun essai en jeu par le porteur à ce stade.
