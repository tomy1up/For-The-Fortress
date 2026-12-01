# Icônes de l'interface : format et inventaire (lot 5)

**Statut.** Lot 5 de la revue de lisibilité (`Audit_lisibilite_v0290.md`), demandé par le porteur le 1er décembre 2026 (« Oui, lot 5 »). Dessin : Codex. Branchement : Claude Code, après validation du porteur. L'inventaire, les identifiants et les associations sont une **proposition à confirmer** ; Codex peut en fusionner ou en proposer d'autres.

Liste lisible par programme : [`icones_interface.json`](icones_interface.json) (73 icônes, 117 fichiers). Elle fait foi pour les noms et les tailles.

## But

Remplacer des mots par des images quand l'image se comprend d'un coup d'œil, sans les répéter à côté (règle « Lisibilité dans tout le jeu »). Le nombre reste toujours écrit. La règle complète reste au survol.

## Trois livraisons

| Sous-lot | Contenu | Icônes | Ce qu'il remplace |
| --- | --- | --- | --- |
| **5A** | mission et caractéristiques | 14 | « FORTERESSE », « OR DE COMBAT », « Ennemis restants », « Dégâts », « Intervalle », « Portée », « Explosion », « Rebond », « Malédiction », « PV », « or » |
| **5B** | menus | 20 | « PO », « XP », « points », « Débloquée définitivement », « Option choisie », noms de biome, emblèmes de faction, cor d'alarme |
| **5C** | effets de bonus | 39 | rien n'est retiré : l'effet écrit reste, l'icône le fait reconnaître de loin ; les talents réutilisent 5A |

Chaque sous-lot se branche seul. 5A est le plus utile : il est à l'écran pendant toute la partie.

## Format des fichiers

- **Dossier** : `prototype/assets/ui/icons/`, sauf les deux cors d'alarme, avec les autres affixes dans `prototype/assets/ui/combat/affixes/`.
- **Nom** : `<identifiant>_<taille>.png`, par exemple `or_16.png`.
- **PNG carré, RGBA, fond transparent**, dessiné à sa taille native : 16, 24, 32 ou 48. Le jeu n'agrandit ni ne réduit. Une version de 16 px n'est pas une réduction de celle de 24 : elle est simplifiée.
- **Contraste** : au moins 3 pour 1 avec le fond des panneaux (`#102923`). Les icônes déjà dans le jeu sont entre 5,6 et 14,7.
- **Fond** : celui des panneaux (`#102923`), mais aussi celui des boutons (`#1c3b31`) et des boutons grisés, où le jeu estompe l'icône à 42 %.
- **Dessin** : au moins 60 % du cadre ; un pixel de marge aide à ne pas coller au texte.
- **Distinction** : ne pas s'appuyer sur la couleur seule. `or` et `po` doivent avoir deux formes différentes, comme `pv` et `forteresse`, ou `malediction` et `brulure`.
- **Pastilles de condition** (`si_…`, 16 px) : posées au coin bas droit d'une icône de 32 px, en débordant de 4 px. Prévoir un contour qui les détache.

Contrôle avant livraison :

```
python prototype/tools/check_icons.py --lot 5A
python prototype/tools/check_icons.py --planche planche.png
```

## Emplacements, à taille réelle

Carrés jaunes : place et taille de chaque icône sur les écrans de la v0.292. Le texte qu'elle remplace sera retiré au branchement.

![Mission et bonus](essais/icones_interface_lot5/Emplacements_mission.png)

![Menus](essais/icones_interface_lot5/Emplacements_menus.png)

## Sous-lot 5A : mission et caractéristiques

| Identifiant | Tailles | Ce qu'elle dit |
| --- | --- | --- |
| `or` | 16, 24 | or de combat : prix, gain, trésor de la partie |
| `pv` | 16, 24 | points de vie d'un ennemi |
| `forteresse` | 16, 24, 32 | points de vie de la forteresse, et dégâts qu'elle subit |
| `ennemis` | 16, 24 | nombre d'ennemis |
| `degats` | 16, 24, 32 | dégâts d'une attaque |
| `cadence` | 16, 24, 32 | temps entre deux attaques |
| `portee` | 16, 24, 32 | portée |
| `explosion` | 16, 24, 32 | dégâts d'explosion |
| `rebond` | 16, 24, 32 | dégâts de rebond |
| `malediction` | 16, 24, 32 | dégâts sur la durée, magie noire |
| `brulure` | 16, 24, 32 | dégâts sur la durée, feu |
| `cibles` | 16, 24, 32 | autres ennemis touchés |
| `rayon` | 16, 24, 32 | rayon d'explosion ou distance de rebond |
| `niveau` | 16, 24, 32 | niveau d'un défenseur, amélioration |

Les talents réutilisent ces icônes en 24 px, au centre de leur nœud de 42 px, à la place des signes dessinés par le code : `hp` → `forteresse`, `direct` → `degats`, `secondary` → `explosion` (`rebond` pour les haches), `curse` → `malediction`, `range` → `portee`. Le jeu les teinte selon l'état du nœud : prévoir qu'elles restent lisibles estompées.

## Sous-lot 5B : menus

| Identifiant | Tailles | Ce qu'elle dit |
| --- | --- | --- |
| `po` | 16, 24 | pièces d'or de la faction, gardées d'une partie à l'autre : à ne pas confondre avec « or » |
| `xp` | 16, 24 | expérience de la faction |
| `talent` | 16, 24 | points de talent |
| `possedee` | 24 | unité de boutique débloquée |
| `choisie` | 24 | unité de boutique choisie pour la mission |
| `heroique` | 16, 24 | amélioration héroïque d'une unité de boutique (+30 % de dégâts) |
| `cor_warning` | 24 | Cor d'alarme annoncé (le seul affixe sans pictogramme), avec les autres dans assets/ui/combat/affixes |
| `cor_active` | 24 | Cor d'alarme en cours |
| `alliance` | 24, 48 | emblème de l'Alliance des Royaumes |
| `horde` | 24, 48 | emblème de la Horde des Cendres |
| `biome_gue` | 24 | Gué, chapitres 1 et 2 |
| `biome_ardoises` | 24 | Ardoises, chapitres 3 et 4 |
| `biome_marais` | 24 | Marais, chapitres 5 et 6 |
| `biome_volcan` | 24 | Terres volcaniques, chapitres 7 et 8 |
| `biome_citadelle` | 24 | Citadelle, chapitres 9 et 10 |
| `biome_desert` | 24 | Désert, chapitres 11 et 12 |
| `biome_mines` | 24 | Mines, chapitres 13 et 14 |
| `biome_iles` | 24 | Îles flottantes, chapitres 15 et 16 |
| `biome_cotes` | 24 | Côtes, chapitres 17 et 18 |
| `biome_necropole` | 24 | Nécropole, chapitres 19 et 20 |

## Sous-lot 5C : effets de bonus

Une ou plusieurs icônes de 32 px sur la carte (24 px dans la liste des bonus acquis), et une pastille quand le bonus dépend d'une condition. Une contrepartie se montre par l'icône de ce qui baisse, avec la pastille `si_malus`.

| Identifiant | Tailles | Ce qu'elle dit |
| --- | --- | --- |
| `soin` | 24, 32 | PV rendus à la forteresse |
| `butin` | 24, 32 | or gagné par élimination |
| `prix_recrue` | 24, 32 | recrues moins chères |
| `prix_amelioration` | 24, 32 | améliorations moins chères |
| `ralentissement` | 24, 32 | ennemis ralentis |
| `marque` | 24, 32 | ennemi marqué, qui subit plus de dégâts |
| `execution` | 24, 32 | ennemi achevé sous un seuil de PV |
| `soutien` | 24, 32 | effets des unités de soutien |
| `herse` | 24, 32 | passage bloqué, sans dégâts pour la forteresse |
| `dernier_souffle` | 24, 32 | défaite évitée une fois |
| `explosion_mort` | 24, 32 | ennemi qui explose en mourant |
| `sceau` | 24, 32 | affixe rappelé annulé |
| `perce_armure` | 24, 32 | boucliers et blindages ignorés |

### Pastilles de condition

| Identifiant | Tailles | Ce qu'elle dit |
| --- | --- | --- |
| `si_tir_direct` | 16 | tirs directs seulement |
| `si_tir_rapide` | 16 | défenseurs à tir rapide |
| `si_tir_lent` | 16 | défenseurs à tir lent |
| `si_longue_portee` | 16 | défenseurs à longue portée |
| `si_courte_portee` | 16 | défenseurs à courte portée |
| `si_niveau_bas` | 16 | défenseurs de niveau 1 ou 2 |
| `si_niveau_haut` | 16 | défenseurs de niveau 3 ou 4 |
| `si_groupes` | 16 | défenseurs groupés |
| `si_isoles` | 16 | défenseurs isolés |
| `si_varies` | 16 | selon le nombre de types |
| `si_famille_unique` | 16 | une seule famille |
| `si_nombre` | 16 | selon le nombre de défenseurs |
| `si_heros` | 16 | le défenseur le plus avancé |
| `si_pres_forteresse` | 16 | ennemis près de la forteresse |
| `si_pres_entree` | 16 | ennemis près de l'entrée |
| `si_indemnes` | 16 | ennemis indemnes |
| `si_blesses` | 16 | ennemis blessés |
| `si_lourds` | 16 | ennemis lourds et boss |
| `si_rapides` | 16 | ennemis rapides |
| `si_petits` | 16 | petits ennemis |
| `si_champions` | 16 | champions et boss |
| `si_premier_tir` | 16 | premier tir reçu |
| `si_par_vague` | 16 | à chaque vague |
| `si_par_elimination` | 16 | à chaque élimination |
| `si_pv_perdus` | 16 | selon les PV perdus par la forteresse |
| `si_malus` | 16 | contrepartie : ce que le bonus coûte (posée sur l'icône de ce qui baisse) |

### Association par bonus

| Bonus | Icônes |
| --- | --- |
| R-01 Armes affûtées | `degats` |
| R-02 Exercice de tir | `cadence` |
| R-03 Postes d’observation | `portee` |
| R-04 Éclats meurtriers | `explosion` (Horde : `rebond`) |
| R-05 Propagation | `rayon` |
| R-06 Impacts appuyés | `degats`, pastille `si_tir_direct` |
| R-07 Recrues aguerries | `degats`, pastille `si_niveau_bas` |
| R-08 Vétérans | `degats`, pastille `si_niveau_haut` |
| R-09 Maçonnerie renforcée | `forteresse` |
| R-10 Ateliers efficaces | `prix_amelioration` |
| R-11 Recrutement organisé | `prix_recrue` |
| R-12 Chasse aux colosses | `degats`, pastille `si_lourds` |
| R-13 Salves rapprochées | `degats`, pastille `si_tir_rapide` |
| R-14 Coups de maître | `degats`, pastille `si_tir_lent` |
| R-15 Tir de barrage | `cibles` |
| R-16 Sortilèges durables | `brulure` (Horde : `malediction`) |
| R-17 Vue dégagée | `degats`, pastille `si_longue_portee` |
| R-18 Mêlée acharnée | `degats`, pastille `si_courte_portee` |
| R-19 Soutien efficace | `soutien` |
| R-20 Pari risqué | `degats`, contrepartie `forteresse` |
| R-21 Cadence effrénée | `cadence`, contrepartie `portee` |
| R-22 Tir tendu | `portee`, contrepartie `degats` |
| R-23 Marché noir | `prix_recrue`, contrepartie `prix_amelioration` |
| R-24 Forteresse blindée | `forteresse`, contrepartie `degats` |
| R-25 Élite sacrifiée | `degats`, contrepartie `degats`, pastille `si_niveau_haut` |
| R-26 Formation serrée | `degats`, pastille `si_groupes` |
| R-27 Francs-tireurs | `degats` + `portee`, pastille `si_isoles` |
| R-28 Armée variée | `degats`, pastille `si_varies` |
| R-29 Dernier rempart | `degats`, pastille `si_pres_forteresse` |
| R-30 Embuscade | `degats`, pastille `si_pres_entree` |
| R-31 Premier sang | `degats`, pastille `si_indemnes` |
| R-32 Coup de grâce | `degats`, pastille `si_blesses` |
| R-33 Moral montant | `degats`, pastille `si_par_vague` |
| R-34 Chasseurs de rapides | `degats`, pastille `si_rapides` |
| R-35 Briseurs de hordes | `degats`, pastille `si_petits` |
| R-36 Prime de butin | `butin` |
| R-37 Lames runiques | `degats` + `cadence` |
| R-38 Écho des ricochets | `cibles` + `explosion` (Horde : `cibles` + `rebond`) |
| R-39 Malédiction tenace | `brulure` (Horde : `malediction`) |
| R-40 Chausse-trappes | `ralentissement`, pastille `si_premier_tir` |
| R-41 Réparations | `soin`, pastille `si_par_vague` |
| R-42 Trésor de guerre | `or` |
| R-43 Intérêts | `or`, pastille `si_par_vague` |
| R-44 Promotion | `niveau` |
| R-45 Exécution | `execution` |
| R-46 Tueur de géants | `degats`, pastille `si_lourds` |
| R-47 Herse | `herse` |
| R-48 Tir de couverture | `portee` + `degats`, pastille `si_longue_portee` |
| R-49 Rage du désespoir | `degats`, pastille `si_pv_perdus` |
| R-50 Levée en masse | `prix_recrue` + `prix_amelioration` |
| R-51 Marque du chasseur | `marque` |
| R-52 Prime de guerre | `butin` |
| R-53 Dernier souffle | `dernier_souffle` |
| R-54 Armée d’élite | `degats` + `cadence` |
| R-55 Ascension | `niveau` |
| R-56 Frénésie sanguinaire | `degats`, pastille `si_par_elimination` |
| R-57 Forteresse imprenable | `forteresse` + `soin` |
| R-58 Pluie de feu | `cibles` + `rayon` + `explosion` |
| R-59 Fortune royale | `or` + `prix_recrue` |
| R-60 Temps suspendu | `ralentissement`, pastille `si_premier_tir` |
| H-01 Chasseur de champions | `degats`, pastille `si_champions` |
| H-02 Prime des champions | `butin`, pastille `si_champions` |
| H-03 Forge ardente | `niveau`, pastille `si_par_vague` |
| H-04 Sceau des anciens | `sceau` + `degats` |
| H-05 Hiver éternel | `ralentissement` |
| H-06 Charges en chaîne | `explosion_mort` |
| H-07 Héros du rempart | `degats` + `portee`, pastille `si_heros` |
| H-08 Doctrine unique | `degats`, pastille `si_famille_unique` |
| H-09 Supériorité numérique | `degats`, pastille `si_nombre` |
| H-10 Perce-armures | `perce_armure` + `degats`, pastille `si_lourds` |
| H-11 Muraille vivante | `herse` |
| H-12 Pacte de sang | `degats`, contrepartie `forteresse`, pastille `si_par_vague` |
| H-13 Arsenal royal | `prix_amelioration` |
| H-14 Fléau | `malediction`, pastille `si_par_elimination` |
| H-15 Dernier carré | `degats`, pastille `si_pres_forteresse` |

## Ce qui reste écrit

- Tous les **nombres**, les **noms** des unités, des bonus et des talents, les **règles** au survol.
- Les **consignes** et le **compte à rebours** (règle de lisibilité).

## Hors de ce lot

Portraits cadrés sur la tête : utiles seulement si tu juges les silhouettes entières trop petites à 30 ou 40 px (v0.292). À proposer à part.
