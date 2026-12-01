# Cases où recruter un partenaire de synergie (v0.290)

**Statut.** Maquette de Codex (62a48555, `Visuels_Liens_Synergies.md` sur sa branche) ; intégration demandée par le porteur le 1er décembre 2026 : « Oui, intègre-le ». Application de la règle de lisibilité (MAJ-145).

- **Maillon cyan** sur les cases libres où recruter un partenaire de proximité du défenseur sélectionné : familles qu'il attend encore, à cinq cases au plus. Visible en préparation et entre les vagues ; il s'efface pendant les aperçus et le combat.
- **Ligne courte** sous le plateau : « Partenaire à recruter · Arbalétrier nain ou Mage humain ». Quand il ne manque rien, le nombre de synergies actives reste affiché comme avant.
- **Infobulles sans numéro d'emplacement** : la liste « E2, E3 » est remplacée par la règle (« Partenaire à 5 cases au plus »), puisque le plateau montre les cases et les liens. Les familles, les bonus et les conditions de spécialisation restent écrits.
- Le prix et les limites de recrutement restent indiqués au moment du choix d'une recrue.
- **Rendu seulement** : aucune règle, aucune valeur ne change.
- Code : `missing_proximity`, `open_synergy_slots` et `_draw_open_synergy_slot` (`valley_view.gd`) ; ligne courte et infobulles dans `main.gd`.

![Six situations à taille de jeu](essais/maillon_synergies_v0290/Maillons.png)

## Écarts avec l'essai de Codex

L'essai vidait ou raccourcissait d'autres textes. Gardés tels quels, car ils portent une information que le plateau ne montre pas :

- la ligne « Aucune synergie active · Survolez pour voir les associations possibles » quand aucune case libre n'est assez proche ;
- le nombre de synergies actives et l'invitation à survoler ;
- la légende des couleurs pendant l'aperçu d'achat ;
- la famille du partenaire dans l'infobulle d'une synergie active (« Active avec … »).

## Contrôles

- Régression complète : 174 suites sur 174, 384 526 contrôles Godot, 17 tests Python. Nouveau test `test_synergy_slots_v290.gd` (7 934 contrôles) : sur les 200 cartes, chaque case marquée crée vraiment une synergie si l'on y recrute le partenaire, et aucune autre ; familles restantes, cases prises, combat, aperçus, unités de boutique et de héros, textes. Six défauts introduits exprès sont tous détectés. `test_synergy_feedback.gd` et `test_synergy_preview.gd` suivent les nouveaux textes.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). 1 049 captures comparées à celles de la v0.289 : les 29 nettement changées sont des écrans de préparation, d'entre-vagues et de spécialisation (maillon, ligne courte) ; quatre regardées en grand.
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 sans écart (elles montrent le combat, où le maillon ne paraît pas).
- Neuf situations regardées à taille de jeu (Gué, marais, volcan, citadelle, désert, mines, îles), deux factions.
- Aucun essai en jeu par le porteur à ce stade.

## Limite

Le maillon est à plat sur la case, sous les unités. Quand la case libre est juste derrière le défenseur sélectionné, il peut être caché par lui : 279 cas sur 13 248 (2 %), répartis sur 51 missions. Le déplacer dans le losange ne suffit pas toujours. Signalé à Codex.
