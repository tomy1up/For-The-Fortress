# Prototype v0.290 — Cases compatibles avec une synergie

- **Maillon cyan** sur les cases libres où recruter un partenaire de proximité du défenseur sélectionné : familles qu'il attend encore, à cinq cases au plus. Visible en préparation et entre les vagues ; il s'efface pendant les aperçus et le combat.
- **Ligne courte** sous le plateau : « Partenaire à recruter · Arbalétrier nain ou Mage humain ». Quand il ne manque rien, le nombre de synergies actives reste affiché comme avant.
- **Infobulles sans numéro d'emplacement** : la liste « E2, E3 » est remplacée par la règle (« Partenaire à 5 cases au plus »), puisque le plateau montre les cases et les liens. Les familles, les bonus et les conditions de spécialisation restent écrits.
- Le prix et les limites de recrutement restent indiqués au moment du choix d'une recrue.
- **Rendu seulement** : aucune règle, aucune valeur ne change.

Fiche : `design/Maillon_synergies_v0290.md`.

## Contrôles

- Régression complète : 174 suites sur 174, 384 526 contrôles Godot, 17 tests Python. Nouveau test `test_synergy_slots_v290.gd` (7 934 contrôles) : sur les 200 cartes, chaque case marquée crée vraiment une synergie si l'on y recrute le partenaire, et aucune autre ; familles restantes, cases prises, combat, aperçus, unités de boutique et de héros, textes. Six défauts introduits exprès sont tous détectés. `test_synergy_feedback.gd` et `test_synergy_preview.gd` suivent les nouveaux textes.
- **Combat inchangé** : `valley_model.gd` n'est pas modifié.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). 1 049 captures comparées à celles de la v0.289 : les 29 nettement changées sont des écrans de préparation, d'entre-vagues et de spécialisation (maillon, ligne courte) ; quatre regardées en grand.
- Comparaison visuelle sur le jeu exporté : 251 captures sur 251 sans écart (elles montrent le combat, où le maillon ne paraît pas).
- Neuf situations regardées à taille de jeu (Gué, marais, volcan, citadelle, désert, mines, îles), deux factions.
- Aucun essai en jeu par le porteur à ce stade.
