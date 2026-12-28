# Régression visuelle et parties aléatoires

**Statut : outils de contrôle ajoutés le 15 novembre 2026 par Claude Code (aucune règle de jeu modifiée).** Ils complètent la régression technique (`run_regression.py`), qui ne voit ni l'image ni les enchaînements imprévus.

## Parties aléatoires (`prototype/tests/test_fuzz_games.gd`)

Fait partie de `run_regression.py`. 120 parties complètes reproductibles (graine fixe) : mission, faction et alternative de boutique tirées au hasard, puis achats, améliorations, reventes, pas de temps (0,05 s, 0,5 s ou 300 s) et bonus aléatoires. Contrôles : or jamais négatif, PV de forteresse dans la limite, aucun ennemi vivant sans PV, conservation de l'or (or = départ + revenus − dépenses + reventes), chaque vague se termine, le rapport final se rejoue exactement. ~5 000 contrôles, une dizaine de secondes.

## Régression visuelle (`prototype/tests/visual_regression.py`)

Hors `run_regression.py`. 255 captures en tout, environ vingt-cinq minutes. Depuis la v0.321, elle se relance d'elle-même sur un bureau Windows caché (`hidden_desktop.py`) : aucune fenêtre du jeu n'apparaît chez le porteur. `--visible` ouvre le jeu sur l'écran de droite (`--screen 1`, pas de fenêtre minimisée).

```
python prototype/tests/visual_regression.py                      # compare tout aux références
python prototype/tests/visual_regression.py --group menus        # un groupe : units, menus, missions, effects, affixes, armies, attackers
python prototype/tests/visual_regression.py --types 40-47        # une plage de types (groupe units)
python prototype/tests/visual_regression.py --only unit46_pose   # une capture, ou une série sans son instant (mission_horde_marsh51, pas mission_horde_marsh51play_v01_t03.00)
python prototype/tests/visual_regression.py --update             # crée ou remplace les références
python prototype/tests/visual_regression.py --exe <dossier export>/For_the_Fortress.exe --group units --group menus   # contrôle le jeu exporté
```

**Plus vite, en lots parallèles** (22 décembre 2026) : cinq lancements simultanés ont fait les 251 captures en 4 min 30, processeur à 64 %, avec les mêmes contrôles. Lots : `--group units --types 0-23`, `--group units --types 24-47`, `--group missions`, `--group menus --group affixes --group armies`, `--group attackers --group effects`. Garder un journal par lot, car `report.json` ne contient que le dernier lot fini. Un nom inconnu passé à `--only` arrête l'outil avec une erreur ; il passait auparavant pour un contrôle réussi (`captures=0`, `ok=True`). Ne pas les superposer à `run_regression.py`.

**Jeu exporté** : l'option `--exe` lance les mêmes captures avec le jeu exporté au lieu des sources, pour détecter un écart propre à l'export (fichier non déclaré, planche chargée autrement). Premier essai le 15 novembre 2026 sur l'export v0.214 : 107 captures sur 108 identiques aux sources ; la seule différence (type 46, tir) vient du croissant de coup d'épée ajouté aux sources après cet export.

| Groupe | Contenu | Captures |
| --- | --- | --- |
| `units` | Les 48 défenseurs (types 0 à 47) à la pose d'attaque (`unitNN_pose`) et en plein vol du projectile (`unitNN_shot`), seuls sur le Gué | 96 |
| `menus` | Menu de campagne (neuf, terminé, talents, chapitre 20, sauvegarde bloquée) et boutique, pour chaque faction | 12 |
| `missions` | Une mission par chapitre (3, 6, 7, 8, 9, 10, 11, 13, 15, 17, 20), deux défenseurs posés, vagues 1, 5 et 10, pour chaque faction | 66 |
| `affixes` | Éruptions (mission 71, instants 3 à 17 s), tempête de sable (115), éboulement (135) et brume marine (175), à des instants de combat choisis, pour chaque faction | 28 |
| `armies` | Armée complète (six défenseurs de niveaux 1 à 3, option `--capture-full-army`) face aux vagues 5 et 10 des missions 31, 94 et 195, pour chaque faction | 12 |
| `attackers` | Depuis la v0.272 : attaquants des chapitres pairs (missions 34, 74, 114, 134 et 174, vague 4, armée complète, en marche puis au combat) et unité héroïque posée (mission 171 en Héroïque), pour chaque faction. Depuis le 22 décembre 2026, mission 62, vague 6 : Colosse troll et Brise-remparts nain, qu'aucune autre capture ne montrait. Depuis le 28 décembre 2026, mission 11, vague 4 : Tortue gardienne (`turtle_*`) | 28 |
| `effects` | Élimination (une par faction), tombes des élites debout (0,45 s après leur mort) et foule qui s'écrase dans la poussière (0,11 s) (`--capture-kill`, une série par faction), tic de dégâts, malédiction ; gestes à plusieurs temps (`--capture-secondary`, `--capture-shot-number`) : deux ricochets de la Hache en chaîne, deux bras du Lanceur double troll (tir n° 2 = bras haut, tir n° 3 = bras bas), chaîne du Mage de la foudre | 13 |

- **Références** : vignettes 320 × 200 dans `design/essais/captures_reference/` (environ 7 Mo). Deux captures identiques donnent un écart de 0,00 ; les seuils sont donc serrés (moyenne 0,15 ; tuile de 20 × 20 px : 0,8), de façon à voir un projectile ou un effet déplacé. Exception : les traits de vent des Vents contraires (mission 31) suivent l'horloge réelle (tolérance de 2,0). **Graine fixe depuis la v0.272** : toute scène de campagne est capturée avec `--capture-seed=3`. Sans elle, l'Éruption visait un emplacement au hasard (missions 71 et 74) et deux captures du même jeu différaient ; la tolérance élargie de la mission 71 (12 sur une tuile), attribuée jusque-là à la cadence d'images, venait de ce tirage. Elle est retirée : l'écart de la mission 71 est de 0,00. Un écart est toujours confirmé par une seconde capture avant d'être signalé ; le pied de page (numéro de version) est ignoré.
- **En cas d'écart** : `dist/visual/<nom>_ecart.png` montre « courant | référence | écart » et `dist/visual/report.json` résume. **Si le changement est voulu** (nouveau sprite, nouvel effet), regarder l'image puis relancer avec `--update` sur les captures concernées ; **s'il ne l'est pas**, c'est un défaut à corriger.
- **Limites** : l'outil dit qu'une image a changé, pas qu'elle est belle ; les références doivent être regardées avant d'être acceptées. Les missions du groupe `missions` ne montrent qu'une armée de deux défenseurs ; le groupe `armies` en montre six, mais les vagues sont sautées (la capture de la vague 10 affiche donc « Défaite » : l'armée est seule face au boss). Les ennemis ne sont pas isolés (ils apparaissent dans les vagues des missions) et les instants des affixes ont été choisis approximativement : à cette échelle (vignettes 320 × 200) seul l'avertissement et l'état actif des éruptions sont nets ; la tempête de sable, l'éboulement et la brume marine y sont peu visibles. À affiner si un effet doit être surveillé de près.
- **Références renouvelées le 29 novembre 2026** (jeu v0.272). Celles du 17 novembre étaient périmées : 215 écarts sur 227, en v0.271 comme en v0.272. Avant de les remplacer, les captures des deux versions ont été comparées entre elles (267 images égales aux tolérances près). Les 251 références ont ensuite été reprises une seconde fois et retrouvées identiques. Le groupe `attackers`, lancé sur la v0.271, signale 18 écarts sur 24 : il voit bien les attaquants redessinés (les six autres captures ne montrent rien de modifié).
- **v0.274** : onze références renouvelées après regard (onglets de difficulté sur huit menus, repère du Paladin, pose du Seigneur de guerre).
- **v0.348** : 247 références renouvelées et 6 créées (carte du Gué en mission, `ford11play`), parce que tous les plateaux ont changé. Sur les 138 captures de plateaux plats, l'écart est cherché hors du chemin : aucun sur 135, un ou deux pixels sur trois. Les captures prises sur le Gué ont été regardées. Les douze écrans de menu n'ont pas changé.
- **v0.350** : 117 références renouvelées. Six menus, où la miniature montre une carte du Gué ; 111 vues du Gué, où seule la chouette change (avec le numéro de version). Les 158 autres captures n'ont pas d'écart.
- **24 décembre 2026, après la v0.341** : seize références renouvelées après regard (marches du Capitaine orc et de l'Éclaireur gobelin) ; les 239 autres captures sont restées conformes.
- **26 décembre 2026, v0.344** : référence de la mission 165 de la Horde renouvelée après regard (PV du boss, 1 986 au lieu de 1 896) ; les autres captures sont restées conformes. Lancée en quatre groupes simultanés, elle a pris treize minutes au lieu de vingt-cinq environ, PC partagé avec deux autres contrôles.
- **26 décembre 2026, v0.346** : 259 captures comparées. Vingt-quatre références changent à cause des tombes, regardées puis renouvelées ; `--capture-kill` du groupe `effects` montre désormais la tombe debout (0,45 s) et la foule qui s'écrase (0,11 s).
- Les références actuelles ont été regardées en planche-contact par l'agent : aucun défaut graphique évident à cette échelle ; le jugement artistique reste au porteur. Un défaut d'interface relevé au passage : pendant la vague du boss, le panneau du boss recouvre la fin de la ligne d'affixe (« Drain d'âmes · chaque mort soigne ses voisins, 4… »), dans dix des onze biomes capturés. Il est antérieur à la v0.272 ; corrigé en v0.273, les références des captures avec boss sont renouvelées.
