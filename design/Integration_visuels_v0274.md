# Intégration des visuels validés (v0.274)

**Statut.** Branchement par Claude Code de neuf lots de Codex notés validés par le porteur « pour le prototype » le 29 novembre 2026 dans sa boîte aux lettres ; intégration demandée par le porteur le même jour (« Oui, intègre-les »). Aucune règle de combat ne change. Le rendu en jeu attend l'avis du porteur.

| Lot | Validation notée par Codex | Fiche |
| --- | --- | --- |
| Seigneur de guerre : frappe au sol et étincelle | `729aebcd` | `Visuels_Seigneur_de_guerre.md` |
| Seigneur de guerre : cri de guerre | `24119203` | `Visuels_Seigneur_de_guerre.md` |
| Paladin du Rempart : aura de soutien | `7e9cd365` | `Visuels_Paladin_du_Rempart.md` |
| Braises : apparition au virage | `aeb387ff` | `Visuels_Golem_Braise.md` |
| Crabe pilleur : signal de vol d'or | `e51aa9a6` | `Visuels_Crabe_Pilleur.md` |
| Laurier des chapitres héroïques | `a5b137fc` | `Visuels_Laurier_Heroique.md` |
| Onglets de difficulté | `f408da3d` | `Visuels_Onglets_Difficulte.md` |
| Encart et fiche de l'Héroïque | `66db8930`, `86143952` | `Visuels_Encart_Heroique.md`, `Visuels_Fiche_Heroique.md` |
| Cadre des cartes de bonus héroïques | `fe3b26f3` | `Visuels_Carte_Bonus_Heroique.md` |

**Restent sur `art/codex`, en attente de l'avis du porteur :** l'élimination du Crabe et les Courants ascendants. Les fichiers validés ont été repris un par un (pas de fusion).

## En combat

- **Frappe du Seigneur.** La planche de 120 images remplace l'élan provisoire. La lame touche le sol à 0,748 s, l'étincelle part à 0,808 s et vole 0,20 s vers la position prévue de la cible. À 4 px ou moins devant le point de contact, l'impact se joue au départ. Après le geste (1,32 s), la garde repart de son image zéro.
- **Dégâts affichés à 1,008 s.** Aucune unité n'attendait aussi longtemps ; les fenêtres d'affichage prévoyaient 0,5 s et auraient effacé l'ennemi avant son effet d'élimination. Elles sont portées à 1,01 s pour toutes les unités (`LONGEST_LANDING`).
- **Ajout de Claude Code : l'ennemi condamné marche jusqu'à l'impact.** Sans cela, il se figeait une seconde entière et le suivant lui passait dessus. L'événement d'élimination garde une copie de sa marche (observation seulement, pour le Seigneur uniquement) ; le Golem reste à son point de chute, d'où partent ses Braises.
- **Cri.** Nouvelle animation `cry`, distincte de l'apparition et de la frappe. Elle se joue une fois par Seigneur, 0,20 s après le début de la première vague qui suit son placement, avec priorité à la frappe et à la désactivation. Les deux ondes vont jusqu'au rayon réel de l'aura, et les chevrons ne paraissent que sur les alliés que le modèle renforce.
- **Aura du Paladin.** Repère doré sous lui, repère bleu sous les alliés qu'il renforce, rayon en pointillés quand il est sélectionné. Les autres auras gardent leur repère commun.
- **Braises.** Les deux s'écartent de part et d'autre du sens de marche du Golem, de 11 à 14 px ; au virage, elles partaient parfois du même côté.
- **Vol d'or.** Pastille ambre à côté de la forteresse, au montant réellement retiré ; les vols rapprochés s'additionnent.

## Écrans de l'Héroïque

- Laurier dessiné dans la liste des chapitres et dans l'encart ; emblème, trait, cadenas ou sablier sur les onglets ; encart ajusté à son contenu ; fiche en deux colonnes ; cadre ambre des cartes héroïques.
- **Sans progression lisible**, les onglets n'affichent ni cadenas ni prérequis trompeur.

## Défauts antérieurs corrigés au passage

- **« Voir les ennemis » en Héroïque** : l'encart passait par-dessus la liste des ennemis (depuis la v0.267).
- **Cartes de bonus** : un effet de trois lignes recouvrait les bénéficiaires (« Chasseur de champions »). La police se réduit pour tenir dans la hauteur prévue ; contrôlé pour les 75 bonus, dans les deux factions, au choix et dans la liste des acquis.
- **Fiche de l'Héroïque** : un effet long élargissait son étiquette au-delà de la colonne.

## Constaté, non corrigé : le bonus des Vétérans

Le Vétéran royal (type 40) et le Chef de guerre vétéran (type 45) doivent gagner +16 % de dégâts par vague survivée, 90 % au plus (MAJ-42, règle validée). **En partie réelle, ce bonus vaut toujours 0** : `prepare_next_wave()` vide la mémoire des vagues d'achat (`bought_waves`) depuis la v0.196. Vérifié en enchaînant quatre vagues. Les tests modifiaient la vague sans passer par cette fonction. Corrigé en v0.275 sur décision du porteur (« Oui, corrige-le », MAJ-130, `Bonus_Veterans_v0275.md`).

## Contrôles

- Régression complète : 161 suites sur 161, 273 159 contrôles Godot, 17 tests Python. Nouveau test `test_visuals_v274.gd` (5 249 contrôles).
- **Combat identique à la v0.273** : 28 parties complètes (sept missions, deux factions, Normal et Héroïque, unité héroïque posée en Héroïque), mêmes journaux, mêmes tirages, même or, mêmes PV.
- Régression visuelle : 251 captures comparées ; les 11 écarts sont les changements voulus (onglets sur 8 menus, repère du Paladin, pose du Seigneur). Regardées, références remplacées, puis retrouvées identiques.
- Paquet Windows vérifié : 1 050 cas et 774 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures du jeu exporté regardées : cri du Seigneur, Paladin, onglet Héroïque dans les deux factions.
- Planches de contrôle regardées : cri, frappe à ×1 et ×2 (à gauche et à droite, coup qui blesse et coup qui tue), aura, Braises au virage et en ligne droite, vol d'or (un et deux Crabes, trésor de 7 or, Herse), écrans de l'Héroïque et cartes de bonus.
- Aucun essai en jeu par le porteur à ce stade.

## Limites

- La frappe montre l'impact une seconde après le tir : c'est le temps du geste validé. Le ressenti est à juger en jeu.
- La barre de vie d'un ennemi condamné disparaît dès le tir, comme pour toutes les unités.
- Les images intermédiaires de la frappe et du cri sont calculées entre dessins : de légers fantômes de lame se voient à l'arrêt sur image (vers 0,20 s). Signalé à Codex.
