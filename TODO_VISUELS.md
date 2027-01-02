# Visuels à réaliser — file de Codex

Tâches artistiques confiées à Codex : visuels, animations, effets visuels, icônes, habillage et décor. Claude Code ajoute ici les besoins visuels qu'il rencontre en codant et ne les réalise pas lui-même. Codex coche ou retire une tâche quand il l'a livrée, et note la version concernée.

**Mission d'ensemble animations, unités et effets** : voir [TODO_ANIMATIONS_UNITES.md](TODO_ANIMATIONS_UNITES.md) (approche en phases, inventaire complet, affixes, ordre de production).

Format : une case par tâche, avec le contexte (mission, unité, écran), ce qui existe déjà et les contraintes (fichiers, taille, intégration attendue).

## À faire

- [ ] **Plateaux en relief, tous les biomes** — demande du porteur du 27 décembre 2026, inspirée des cartes de *Dofus*. **Gué** (missions 1 à 20) : fait, dix silhouettes, adopté par le porteur le 27 décembre et publié en v0.348. **Restent** : Ardoises, Marais, Cendres, Citadelles (une par camp), Dunes, Mines, Îles flottantes, Côte, Nécropole. Par biome : fond, matière des dalles, matière des parois, sculpture, cour, et la liste de cases de chaque carte. Les dalles sont toujours centrées sur le chemin. [Fiche](design/Decors_biomes.md), [format](design/Format_decor.md).
- [x] **Tombes des ennemis** — adoptées par le porteur et publiées en v0.346. Décision du porteur du 26 décembre 2026 : 24 tombes, une par unité, et une butte de terre commune, dans `prototype/assets/tombs/`. Images fixes de 256 × 256 px, animées par le jeu. Commande, tailles et objets proposés : [design/Tombes_ennemis.md](design/Tombes_ennemis.md).
- [ ] **Éclaireur elfe — vues de construction pour Tripo** — `enemy.alliance.scout`, demandé le 24 décembre 2026, **devenu facultatif le 25** : un modèle a été créé depuis la seule peinture sud-est et il sert aux bottes ; ces vues ne serviraient plus qu'à un squelette propre à l'elfe. La marche est faite avec le squelette de l'orc ajusté (épaules resserrées). Pour lui faire un modèle 3D à lui dans Tripo (abonnement du porteur actif jusqu'au 21 janvier 2027), il faut trois vues orthographiques debout, bras légèrement écartés, sans dagues : face, profil droit, dos, plus une vue de la dague. Même personnage que les quatre peintures de `design/essais/eclaireurs_v0326/scout_elfe.png` (capuche, cape courte, pantalon, bottes à revers). Format et dépôt : `design/unites_3d/enemy.alliance.scout/references/` (face.png, profil.png, dos.png, arme.png), comme le prévoit le guide d'animation, étape 1.
- [x] **Brise-remparts nain — marteau du sud-est à tourner** — livré par Codex le 26 décembre (`901f7b1b`) — `enemy.alliance.siegebreaker`, relevé par le porteur le 26 décembre 2026. La tête doit suivre l'axe avant-arrière du nain, comme dans les trois autres vues : gros bloc clair en bas à droite. Commande complète et maquette : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 26 décembre.
- [x] **Brise-remparts nain — marteau du nord-est à retourner** — livré par Codex le 26 décembre (`e0284845`) — `enemy.alliance.siegebreaker`, relevé par le porteur le 24 décembre 2026. Dans `design/unites_3d/enemy.alliance.siegebreaker/peinture_ne.png`, le côté plat de la tête du marteau pointe vers l'avant droit du nain (x 490–575, y 160–280) ; il doit pointer vers son dos, comme en nord-ouest. Retourner la tête autour du manche (axe vers x 470), donc la décaler vers la gauche, devant le casque et l'épaule, et livrer la carte des pièces `pieces_ne.png` qui va avec. Même main, même manche, même hauteur de semelles. Claude Code n'a pas retouché : le contour et la découpe changent.
- [x] **Garde royal — retouches à relire** — relues par Codex le 26 décembre (`611429f0`), rien à reprendre — `enemy.alliance.guard`, marche adoptée par le porteur le 23 décembre. Épée du sud-ouest retournée, bouclier agrandi de dos et bracelets ajoutés par Claude Code le 23 décembre, Codex étant sans quota. Codex relit le poing droit du sud-ouest, les bracelets et l'intérieur du bouclier à son retour : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 23 décembre.
- [x] **Garde noir — retouches à relire** — relues par Codex le 26 décembre (`611429f0`), rien à reprendre — `enemy.horde.guard`, marche adoptée par le porteur le 23 décembre. Épée et main du sud-ouest, bouclier de dos, épée du nord-ouest et cape derrière les jambes retouchés par Claude Code, Codex étant sans quota. Codex relit l'ourlet de la cape, le bord droit du bouclier de dos et le poignet droit à son retour : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 23 décembre.
- [x] **Chef de guerre orc — retouches à relire** — relues par Codex le 26 décembre (`611429f0`), rien à reprendre — `enemy.horde.warchief`, marche adoptée par le porteur le 24 décembre. Bout de manche de dos, épaulière du sud-ouest, bague du manche en sud-est et cape derrière les jambes retouchés par Claude Code, Codex étant sans quota. Codex relit l'ourlet et les plis de la cape, le haut de la crinière en sud-ouest et le bois du manche en sud-est à son retour : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 24 décembre.
- [x] **Capitaine orc — vues agrandies à relire** — relues par Codex le 26 décembre (`611429f0`), rien à reprendre — `enemy.horde.garrison`, marche adoptée par le porteur le 24 décembre. Trois petites vues agrandies ×2,95 et intérieur du bouclier de dos dessinés par Claude Code, Codex étant sans quota. Codex relit la netteté, le bouclier et la teinte du métal à son retour : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 24 décembre.
- [x] **Capitaine humain — sud-ouest à repeindre, hallebarde à redresser** — livré par Codex le 23 décembre (`ac232cc7`) — `enemy.alliance.garrison`, choisi par le porteur le 23 décembre pour la marche en 3D. Arme cassée de 17 à 19° à la main gauche de face, de 7° de dos ; buste sud-ouest vu de face. Fichiers, angles et repères : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 23 décembre.

- [ ] [Fluidité des unités](design/Visuels_Fluidite_unites_v0326.md) — contrôler les gestes du Vétéran et du Pillard, puis les autres poses tenues. Distinguer une anticipation volontaire d’un manque de dessins intermédiaires.

- [ ] Guerrier orc — redessiner le pas et les virages image par image. Essais articulés écartés. [Seize dessins et lecture lente](design/Visuels_Guerrier_dessins_v0326.md), poses 6 à 9 reprises. Deux extensions ajoutées. Appuis plats repris sur 18 poses. Poussées contrôlées sur sol défilant. [Foulées à vitesse égale](design/essais/infanterie_v0326/Guerrier_cadence.mp4). Comparaison [30 et 60 dessins](design/essais/infanterie_v0326/Guerrier_60.mp4). Nouvel [essai de raccords](design/essais/infanterie_v0326/Guerrier_raccords.mp4). Conserver le [modèle à 60 dessins](design/essais/infanterie_v0326/Guerrier_reference.mp4). [Marche isométrique à 30 poses](design/essais/guerrier_iso/Marche30.mp4) en attente d’avis. Ancienne étude — quatre [raccords retravaillés](design/essais/infanterie_v0326/Guerrier_liaisons.mp4) en dessins entiers, à revoir en 32–33. Vérifier les appuis avant contrôle sur route.
- [ ] Examiner la provenance des animations existantes selon AGENTS.md. [Inventaire par séquence](design/Visuels_Provenance_animations_v0326.md). Préserver les rendus en jeu en attendant des remplacements contrôlés.

- [x] **Guerrier orc — quatre orientations fixes** — Étude de enemy.horde.warrior en atelier à 34 px et ×3. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Infanterie_guerrier_angles_v0326.md)

- [x] **Chef de guerre orc — quatre orientations fixes** — Étude de enemy.horde.warchief en atelier à 58 px et ×2. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Chefs_chef-de-guerre_angles_v0326.md)

- [x] **Maréchal de l’Alliance — quatre orientations fixes** — Descente à gauche du Maréchal corrigée et contrôlée en atelier à 58 px et ×2 (enemy.alliance.marshal). Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Chefs_marechal_angles_v0326.md)

- [x] **Brise-remparts nain — quatre orientations fixes** — Étude de enemy.alliance.siegebreaker en atelier à 51 px et ×2,5. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Siege_brise-remparts_angles_v0326.md)

- [x] **Colosse troll — quatre orientations fixes** — Étude de enemy.horde.colossus en atelier à 51 px et ×2,5. Conserver la marche actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Siege_colosse_angles_v0326.md)

- [x] **Éclaireur gobelin — quatre orientations fixes** — Étude de enemy.horde.scout en atelier à 34 px et ×3. Conserver la course actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Eclaireur_gobelin_angles_v0326.md)

- [x] **Éclaireur elfe — quatre orientations fixes** — Étude de enemy.alliance.scout en atelier à 34 px et ×3. Conserver la course actuelle en attendant les cycles par direction. [Contrôle](design/Visuels_Eclaireur_elfe_angles_v0326.md)

- [x] **Fantassin humain — quatre orientations fixes** — Étude des vues fixes, marche à produire. Étude du profil 1 de l’Alliance. Épée en main droite dans les quatre vues, poing gauche libre. Conserver la marche en jeu en attendant les cycles directionnels. [Contrôle](design/Visuels_Fantassin_humain_angles_v0325.md)

- [x] **Capitaine humain — quatre orientations fixes** — Étude des vues fixes, marche à produire. Étude du profil 10 de l’Alliance. La main gauche reste côté lame dans les quatre directions. Aucun changement en jeu, attendre les cycles de marche avant intégration. [Contrôle](design/Visuels_Capitaine_humain_angles_v0325.md)

- [x] **Garde noir — quatre orientations fixes** — Étude des vues fixes, marche à produire. Profil 6 de la Horde. La seconde étude corrige les deux descentes qui regardaient du même côté. Les quatre vues conservent le bouclier au bras gauche. Ne pas intégrer ces poses fixes à la place du cycle actuel. [Contrôle](design/Visuels_Garde_noir_angles_v0325.md)

- [x] **Garde royal — quatre orientations fixes** — Étude graphique du profil 6 de l’Alliance. Le bouclier reste au bras gauche et la main droite reste du côté de l’épée. Les dessins attendent la mise en marche. Ne pas remplacer les planches en jeu à ce stade. [Contrôle](design/Visuels_Garde_royal_angles_v0325.md)

- [ ] **Latéralité des onze attaquants de faction** — Commencer par les deux gardes puis le Capitaine humain. Garder les quatre vues du Capitaine orc comme témoin. [Virages](design/Visuels_Virages_gardes_v0324.md)

- [x] **Filtrage de Gueule-de-Vase, de l’Aigle et du Revenant** — Comparaison sur deux fonds et dans les deux sens. [Comparaison](design/Visuels_Marche_neutres_v0325.md)

- [x] **Filtrage des douze attaquants de faction** — Comparaison sur deux fonds et dans les deux sens. [Comparaison](design/Visuels_Marche_factions_v0325.md)

- [x] **Inspection au confluent** — Mission 70, trois routes. Même compactes, les pastilles se recouvrent au confluent. Essai de mise en évidence locale pendant le survol, sans changer l’ordre de profondeur. [Comparaison](design/Visuels_Etats_groupes_v0325.md#inspection-au-confluent)

- [x] **Filtrage de l’Archer elfe, du Mage humain et du Lanceur de haches troll** — Comparaison sur deux fonds et dans les deux sens. [Comparaison](design/Visuels_Filtrage_initiaux_v0325.md)

- [x] **Filtrage des douze renforts restants de la boutique** — Comparaison sur deux fonds et dans les deux sens. [Comparaison](design/Visuels_Filtrage_renforts_v0325.md)

- [x] **Filtrage du Tireur d’élite elfe et de l’Arquebusière naine** — Contrôle en atelier dans les deux sens. [Comparaison](design/Visuels_Tireurs_v0325.md)

- [x] **États des renforts dans une vague dense** — Sur le pont, la volatilité disparaît derrière le groupe voisin. Proposition pour Claude dans le mode compact de ValleyView — rapprocher les trois pictogrammes de leur barre de vie et conserver le dessin des cibles isolées. Maquette sans changement du jeu. [Contrôle](design/Visuels_Etats_groupes_v0325.md)

- [x] **Virages des deux gardes face au Capitaine orc** — Contrôle animé sur routes de contrôle le 14 décembre, v0.324. [Planche](design/Visuels_Virages_gardes_v0324.md)

- [x] **Les treize attaquants neutres sur les quatre diagonales** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Visuels_Angles_neutres_v0324.md)

- [x] **Les douze attaquants des factions sur les quatre diagonales** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Visuels_Angles_factions_v0324.md)

- [x] **Synchronisation simulée des deux lanceurs de la Horde** — Contrôle animé au Gué le 14 décembre, v0.324. [Planche](design/Visuels_Horde_Gue_v0324.md)

- [x] **Geste du Grenadier gobelin** — Planche en attente de synchronisation le 14 décembre, v0.324. [Planche](design/Silhouettes_Grenadier_v0324.md)

- [x] **Geste du Traqueur troll** — Planche en attente de synchronisation le 14 décembre, v0.324. [Planche](design/Silhouettes_Traqueur_v0324.md)

- [x] **Recul du Mousquetaire nain** — Contrôle animé au Gué le 14 décembre, v0.324. [Planche](design/Silhouettes_Mousquetaire_v0324.md)

- [x] **Tir et réarmement du Rôdeur elfe** — Contrôle animé au Gué le 14 décembre, v0.324. [Planche](design/Silhouettes_Rodeur_v0324.md)

- [x] **Contrôle animé des deux archers au Gué** — Contrôle animé au Gué le 14 décembre, v0.324. [Planche](design/Silhouettes_Archers_Gue_v0324.md)

- [x] **Filtrage de la Sentinelle et de l’Archer double** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Silhouettes_Filtrage_Archers_v0324.md)

- [x] **Silhouettes des deux héros** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Silhouettes_Heros_v0324.md)

- [x] **Silhouettes des 23 défenseurs de la Horde** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Silhouettes_Horde_v0324.md)

- [x] **Silhouettes des 23 défenseurs de l’Alliance** — Contrôle des poses en atelier le 14 décembre, v0.324. [Planche](design/Silhouettes_Alliance_v0324.md)

- [x] **Boutique · Valeurs stables avant et après amélioration** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Effets_Avant_Amelioration_v0324.md)

- [x] **Boutique · Retour à la carte survolée** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Retour_Survol_v0324.md)

- [x] **Boutique · Un seul aperçu actif** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Priorite_Apercus_v0324.md)

- [x] **Boutique · Alignement des dégâts secondaires** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Alignement_Effets_v0324.md)

- [x] **Boutique · Aperçu du retrait** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Retrait_Renfort_v0324.md)

- [x] **Boutique · Aperçu du renfort avant sélection** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Apercu_Renfort_v0324.md)

- [x] **Boutique · Portrait de la famille de talents** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Familles_Cartes_v0324.md)

- [x] **Boutique · Rôles visibles sur les cartes** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_Roles_Cartes_v0324.md)

- [x] **Boutique · dégâts après amélioration** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_ApresBoost_Exemple_v0324.md)

- [x] **Boutique · conditions de l’amélioration héroïque** — Accord de principe pour intégration le 14 décembre. [Comparatif](design/Visuels_SeuilHero_Exemple_v0324.md)

- [x] **Boutique · gains avant achat héroïque** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_AvantBoost_Exemple_v0324.md)

- [x] **Boutique · aperçu des dégâts héroïques** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_GainHero_Exemple_v0324.md)

- [x] **Boutique · amélioration héroïque dans le comparatif** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_BonusDuo_Exemple_v0324.md)

- [x] **Boutique · repère du renfort choisi sur sa fiche** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_ChoixFiche_Exemple_v0324.md)

- [x] **Boutique · statut des recrues voisines** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Voisins_Exemple_v0324.md)

- [x] **Boutique · déblocage du renfort comparé** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_AchatDuo_Exemple_v0324.md)

- [x] **Boutique · talents communs aux renforts** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Familles_Exemple_v0324.md)

- [x] **Boutique · rôles des renforts** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Roles_Exemple_v0324.md)

- [x] **Boutique · délai des explosions** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Delai_Exemple_v0324.md)

- [x] **Boutique · progression des vétérans** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Experience_Exemple_v0324.md)

- [x] **Boutique · position sur la route** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Route_Exemple_v0324.md)

- [x] **Boutique · types d’ennemis** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Profils_Exemple_v0324.md)

- [x] **Boutique · cible blessée** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Blessure_Exemple_v0324.md)

- [x] **Boutique · effet de l’aura** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Aura_Exemple_v0324.md)

- [x] **Boutique · gain de pillage** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Butin_Exemple_v0324.md)

- [x] **Boutique · tir allié sur cible marquée** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Marque_Exemple_v0324.md)

- [x] **Boutique · trajet de la cible** — Présentation acceptée provisoirement le 14 décembre. [Comparatif](design/Visuels_Trajet_Comparatif_v0323.md)

- [x] **Boutique · dégâts sur la durée** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Duree_Comparatif_v0323.md)

- [x] **Boutique · dégâts secondaires** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Voisins_Comparatif_v0323.md)

- [x] **Boutique · rayon et rebonds** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Rayon_Comparatif_v0323.md)

- [x] **Boutique · cibles secondaires** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Cibles_Comparatif_v0323.md)

- [x] **Boutique · dégâts par tir** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Barres_Degats_Comparatif_v0323.md)

- [x] **Boutique · coût de recrutement** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Prix_Comparatif_v0323.md)

- [x] **Boutique · cadence sur six secondes** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Cadence_Comparatif_v0323.md)

- [x] **Boutique · portée en cases** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Portee_Comparatif_v0323.md)

- [x] **Boutique · comparer au renfort choisi** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Renfort_Comparatif_v0322.md)

- [x] **Boutique · navigation dans le comparatif** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Navigation_Comparatif_v0322.md)

- [x] **Boutique · déblocage dans le comparatif** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Etat_Comparatif_v0322.md)

- [x] **Boutique · vétérans** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Veterans_Boutique_v0322.md)

- [x] **Boutique · progression de la cible** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Trajet_Boutique_v0322.md)

- [x] **Boutique · types d’ennemis** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Profils_Boutique_v0322.md)

- [x] **Boutique · cible blessée** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Blessure_Boutique_v0322.md)

- [x] **Boutique · aura de soutien** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Aura_Boutique_v0322.md)

- [x] **Boutique · or de combat** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Butin_Boutique_v0322.md)

- [x] **Boutique · cible marquée** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Marque_Boutique_v0322.md)

- [x] **Boutique · ralentissement** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Ralenti_Boutique_v0322.md)

- [x] **Boutique · dégâts sur la durée** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Duree_Boutique_v0322.md)

- [x] **Boutique · déclenchement des explosions** — Présentation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Explosion_Boutique_v0322.md)

- [x] **Boutique · écarts chiffrés** — Écarts acceptés provisoirement le 13 décembre. [Comparatif](design/Visuels_Ecarts_Boutique_v0322.md)

- [x] **Boutique · repère de la recrue choisie** — Coche acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Repere_Choix_v0322.md)

- [x] **Boutique · navigation par portraits** — Navigation acceptée provisoirement le 13 décembre. [Comparatif](design/Visuels_Pages_Boutique_v0322.md)

- [x] **Boutique · solde après achat** — Aperçu accepté provisoirement le 13 décembre. [Comparatif](design/Visuels_Solde_Boutique_v0322.md)

- [x] **Boutique · conditions de déblocage** — Jauges de missions et de PO acceptées provisoirement le 12 décembre. [Comparatif](design/Visuels_Seuils_Boutique_v0322.md)

- [x] **Boutique · statistiques** — Comparatif sur les 40 recrues accepté provisoirement le 12 décembre. [Comparatif](design/Visuels_Stats_Boutique_v0322.md)

- [x] **Boutique · choix de la quatrième recrue** — Bandeau accepté provisoirement le 12 décembre. [Comparatif](design/Visuels_Choix_Boutique_v0322.md)

- [x] **Boutique · amélioration héroïque** — Aperçu avant achat et bonus acquis proposés le 12 décembre. [Comparatif](design/Visuels_Bonus_Boutique_v0322.md)

- [x] **Repères de campagne** — Blason de faction et légende du chapitre acceptés provisoirement le 12 décembre. [Comparatif](design/Visuels_Reperes_Campagne_v0322.md)

- [x] **Sceau des anciens · pictogramme des dégâts** — Comparaison en jeu des deux tailles, 32 px natif accepté provisoirement le 12 décembre. [Comparatif](design/Visuels_Sceau_32_v0322.md)

- [x] **XP gagnée dans le bilan de campagne** — Maquette v0.322 du gain et de la progression, acceptée provisoirement le 12 décembre. [Comparatif](design/Visuels_Experience_Bilan_v0322.md)

- [x] **Points à placer sur le bouton Talents de campagne** — Maquette v0.321 avec le pictogramme à 16 px et une pastille sur l’action concernée. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Bouton_Talents_Campagne_v0321.md)

- [x] **Pictogrammes du Cor d’alarme dans le bandeau** — Maquette v0.321 de l’annonce et de l’impulsion, acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Cor_Pictogrammes_Bandeau_v0321.md)

- [x] **Médaillon et chevrons des Éruptions** — Comparatif v0.321 sur 77, 80 et 113. Le porteur a retenu le médaillon actuel le 11 décembre, sans ajout des chevrons. [Comparatif](design/Visuels_Chevrons_Eruptions_v0321.md)

- [x] **Bulle des arrivées rapprochées** — Maquette v0.321 des pertes sur une courte fenêtre. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Passages_Rapproches_v0321.md)

- [x] **Statuts cumulés dans la fiche des attaquants** — Maquette v0.320 des protections et capacités affichées avec leurs pictogrammes. Acceptée pour le prototype par le porteur le 11 décembre, à brancher. [Comparatif](design/Visuels_Statuts_Cumules_Inspection_v0320.md)

- [x] **Horaires par entrée dans la prévision** — Maquette v0.320 des repères d’apparition au survol d’une puce ou d’une entrée du plateau. Acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Horaires_Par_Entree_v0320.md)

- [x] **Noms des défenseurs dans le détail des offres** — Maquette v0.320 des sept noms longs sur une ligne, acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Noms_Defenseurs_Offres_v0320.md)

- [x] **Sceau des anciens dans le détail de l’offre** — Maquette v0.320 acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Sceau_Fiche_Offre_v0320.md)

- [x] **Sceau des anciens près du panneau du boss** — Maquette v0.320 du rappel compact, acceptée pour le prototype par le porteur le 10 décembre et branchée en v0.322. [Comparatif](design/Visuels_Sceau_Panneau_Boss_v0320.md)

- [x] **Hiver éternel dans le détail de l’offre** — Maquette v0.300 acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Hiver_Fiche_Offre_v0300.md)

- [x] **Chausse-trappes et Temps suspendu dans le détail des offres** — Maquette v0.300 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Ralentissements_Fiches_Offres_v0300.md)

- [x] **Bonus de composition dans le détail des offres** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Composition_Fiches_Offres_v0299.md)

- [x] **Formation serrée et Francs-tireurs dans le détail des offres** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Placement_Fiches_Offres_v0299.md)

- [x] **Rage du désespoir dans le détail de l’offre** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Rage_Fiche_Offre_v0299.md)

- [x] **Moral montant dans le détail de l’offre** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Moral_Fiche_Offre_v0299.md)

- [x] **Frénésie sanguinaire dans le détail de l’offre** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Frenesie_Fiche_Offre_v0299.md)

- [x] **Exécution dans le détail de l’offre** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Execution_Fiche_Offre_v0299.md)

- [x] **Champions et boss dans le détail des offres** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Champions_Fiches_Offres_v0299.md)

- [x] **Ennemis concernés dans le détail des offres** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Cibles_Fiches_Offres_v0299.md)

- [x] **Perce-armures dans le détail de l’offre** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Perce_Armures_Fiche_Offre_v0299.md)

- [x] **Seuils de PV ennemis dans le détail des offres** — Maquette v0.299 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Seuils_PV_Fiches_Offres_v0299.md)

- [x] **Zones d’effet dans le détail des offres** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Zones_Fiches_Offres_v0298.md)

- [x] **Promotion et Ascension dans le détail des offres** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Niveaux_Fiches_Offres_v0298.md)

- [x] **Forge ardente dans le détail de l’offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Forge_Fiche_Offre_v0298.md)

- [x] **Dernier souffle dans le détail de l’offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Dernier_Souffle_Fiche_Offre_v0298.md)

- [x] **Herse et Muraille vivante dans le détail des offres** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Protections_Fiche_Offre_v0298.md)

- [x] **Pacte de sang dans le détail de l’offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Pacte_Fiche_Offre_v0298.md)

- [x] **Réparations dans le détail de l’offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Reparations_Fiche_Offre_v0298.md)

- [x] **Intérêts dans le détail de l’offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Interets_Fiche_Offre_v0298.md)

- [x] **Or de combat versé au choix d’un bonus** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Or_Fiches_Offres_v0298.md)

- [x] **PV de la forteresse dans le détail d’une offre** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_PV_Fiches_Offres_v0298.md)

- [x] **Prix dans les offres de bonus** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Prix_Offres_Bonus_v0298.md)

- [x] **Effets d’une offre sur les défenseurs** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Impact_Offres_Bonus_v0298.md)

- [x] **Pictogrammes dans le détail des offres** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Pictogrammes_Fiches_Offres_v0298.md)

- [x] **États des protections dans les fiches détaillées** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Etats_Fiches_Bonus_v0298.md)

- [x] **États des bonus acquis sur la v0.298** — Maquette avec les pictogrammes intégrés acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Etats_Bonus_Acquis_v0298.md)

- [x] **Message d’export du rapport** — Maquette v0.298 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Etat_Export_Rapport.md)

- [x] **Résultat de chaque vague dans le bilan** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Resultats_Vagues_Bilan.md)

- [x] **Vagues jouées par chaque défenseur** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu](design/Visuels_Presence_Defenseurs_Bilan.md)

- [x] **Frise des pertes par vague** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu](design/Visuels_Frise_Pertes_Bilan.md)

- [x] **Sort du boss final dans le bilan** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu](design/Visuels_Boss_Bilan_Essentiel.md)

- [x] **Arrivées par entrée dans le bilan** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Arrivees_Bilan.md)

- [x] **Focus au passage au choix héroïque** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Focus_Transition_Heroique.md)

- [x] **Repli du maillon en mission 192** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Maillon_Mission_192.md)

- [x] **Carte active au clavier dans les bonus** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Focus_Choix_Bonus.md)

- [x] **Relance disponible dans le choix d’un bonus** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Relance_Choix_Bonus.md)

- [x] **Deux choix de bonus avant la reprise** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Double_Choix_Bonus.md)

- [x] **PV de la forteresse après le choix d’un bonus** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Bonus_PV_Forteresse.md)

- [x] **Signal de Promotion et d’Ascension** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Promotion_Ascension.md)

- [x] **Versements d’or dans les bonus acquis** — Maquette v0.296 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Versements_Bonus_Acquis.md)

- [x] **Protections dans les bonus acquis** — Maquette v0.296 des losanges sur la Herse et la Muraille vivante, acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Protections_Bonus_Acquis.md)

- [x] **État du Dernier souffle dans les bonus acquis** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Etat_Dernier_Souffle.md)

- [x] **Dégâts et réparations lors de la même fin de vague** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Degats_Et_Reparations.md)

- [x] **Signaux cumulés près de la forteresse** — Maquette v0.295 de la position de repli du blocage lors d’un vol, acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Cumul_Signaux_Forteresse.md)

- [x] **Vérification conjointe des effets de fin de vague** — Quatre signaux essayés ensemble dans les deux factions sur la v0.295. Essai accepté pour le prototype le 5 décembre. [Aperçu animé](design/Visuels_Cumul_Fin_Vague.md)

- [x] **Dégâts lors de plusieurs arrivées** — Maquette v0.295 du cartouche compact, acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Degats_Passages_Groupes.md)

- [x] **Pacte de sang** — Maquette v0.295 de la baisse de PV maximum, acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Pacte_de_Sang.md)

- [x] **Forge ardente** — Maquette v0.295 du signal sur le défenseur amélioré, acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Forge_Ardente.md)

- [x] **Intérêts de fin de vague** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Interets_Fin_Vague.md)

- [x] **Réparations de la forteresse en fin de vague** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Reparations_Forteresse.md)

- [x] **Signal du Dernier souffle** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Dernier_Souffle.md)

- [x] **Signal de passage bloqué** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Aperçu animé](design/Visuels_Signal_Protections.md)

- [x] **Protections restantes de la forteresse** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Protections_Forteresse.md)

- [x] **Braises du Golem dans l’inspection** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Golem_Braises_Inspection.md)

- [x] **Vol d’or du Crabe dans l’inspection** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Crabe_Vol_Inspection.md)

- [x] **Charge du Bouquetin dans l’inspection** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Bouquetin_Charge_Inspection.md)

- [x] **Accélération du Scorpion dans l’inspection** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Scorpion_Inspection.md)

- [x] **Enfouissement de la Taupe dans l’inspection** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Taupe_Inspection.md)

- [x] **Capacités des attaquants de biome dans la prévision** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Capacites_Biomes_Prevision.md)

- [x] **PV affichés en entiers** — Règle du porteur le 5 décembre. Maquette corrigée, branchement global à faire. [Comparatif](design/Visuels_PV_Entiers.md)

- [x] **Capacités des attaquants dans la prévision** — Maquette v0.295 acceptée le 9 décembre et branchée en v0.320. [Comparatif](design/Visuels_Capacites_Prevision.md)

- [x] **Chronologie des groupes dans la prévision** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Chronologie_Prevision.md)

- [x] **Survol croisé des entrées dans la prévision** — Maquette v0.295 acceptée pour le prototype le 5 décembre, à brancher. [Comparatif](design/Visuels_Survol_Prevision_Entrees.md)

- [x] **Effets temporaires dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype, à brancher. [Comparatif](design/Visuels_Effets_Temporaires_Inspection.md)

- [x] **Bouclier restant dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Bouclier_Inspection.md)

- [x] **Relève des ennemis dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Releve_Inspection.md)

- [x] **Régénération de Gueule-de-Vase dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Gueule_Regeneration_Inspection.md)

- [x] **Protection de la Gardienne dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Protection_Fiche_Ennemi.md)

- [x] **Traits des champions dans la fiche d’inspection** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Traits_Inspection.md)

- [x] **Affixe et rappel dans l’en-tête de mission** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Affixes_Entete_Mission.md)

- [x] **Totaux de fin de mission** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. [Comparatif](design/Visuels_Totaux_Fin_Mission.md)

- [x] **Portraits des partenaires de synergie** — Maquette v0.295 acceptée pour le prototype le 4 décembre, branchée en v0.321. [Comparatif](design/Visuels_Portraits_Synergies.md)

- [x] **Décompte suspendu entre deux vagues** — Maquette v0.295 acceptée pour le prototype le 4 décembre, branchée en v0.321. Repère de pause sur les fenêtres de spécialisation et de bonus. [Comparatif](design/Visuels_Pause_Decompte_Vague.md)

- [x] **Compte à rebours de l’annonce de vague** — Maquette v0.295 acceptée pour le prototype le 4 décembre, branchée en v0.321. Cartouche de secondes séparé du nom de la vague. [Comparatif](design/Visuels_Decompte_Vague.md)

- [x] **Bandeau du boss** — Maquette v0.295 acceptée pour le prototype le 4 décembre, branchée en v0.321. Cœur, tour et badge de défaite conditionnel. [Comparatif](design/Visuels_Bandeau_Boss.md)

- [x] **Prérequis visuel des talents** — Maquette v0.295 acceptée pour le prototype le 4 décembre, à brancher. Repère sur le talent requis et sa flèche. [Comparatif](design/Visuels_Prerequis_Talents.md)

- [x] **Prochain palier des talents** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Une jauge au premier seuil fermé de chaque spécialisation. [Comparatif](design/Visuels_Prochain_Palier_Talents.md)

- [x] **Aperçu du prochain rang d’un talent** — Maquette v0.294 acceptée le 9 décembre et branchée en v0.320. Gains de rang, bénéficiaires et conditions d’investissement. [Captures](design/Visuels_Prochain_Rang_Talents.md)

- [x] **En-tête des talents** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Emblème, points à placer et XP jusqu’au prochain seuil. [Captures](design/Visuels_Entete_Talents.md)

- [x] **Nouveautés et récompense de l’encart héroïque** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Pictogrammes de nouveautés, portraits et progression de la récompense du chapitre 20. [Captures](design/Visuels_Nouveautes_Encart_Heroique.md)

- [x] **Bonus de la fiche de chapitre héroïque** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Effets et conditions du lot 5C, repère de nouveauté aligné. [Captures](design/Visuels_Bonus_Detail_Heroique.md)

- [x] **Rappels héroïques sur la fiche de mission** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Image, nom et moment d’apparition alignés, Vents contraires indiqués comme permanents. [Comparatif](design/Visuels_Fiche_Rappels_Heroiques.md)

- [x] **Fiches de l’écran Rencontres** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Pictogrammes de PV et de dégâts de passage, effectifs et défilement des listes denses. [Captures](design/Visuels_Fiches_Rencontres.md)

- [x] **Dégagement des repères de case** — Maquette affinée v0.294 acceptée pour le prototype le 4 décembre, à brancher. Conserve les cartouches dégagés et déplace certains chevauchements résiduels. [Comparatif](design/Visuels_Degagement_Repères_Clavier.md)

- [x] **Confirmation de réinitialisation des talents** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Points avant et après, faction concernée et focus sur Annuler. [Captures](design/Visuels_Confirmation_Talents.md)

- [x] **Récompenses de campagne** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Solde, gains de première victoire et récompenses déjà perçues. [Captures](design/Visuels_Recompenses_Campagne.md)

- [x] **Progression au choix de faction** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Pictogrammes de PO, PV et talents, barre d’XP par faction. [Captures](design/Visuels_Progression_Faction.md)

- [x] **Choix de faction** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Emblèmes existants et fonds de faction. [Captures](design/Visuels_Choix_Faction.md)

- [x] **Compteurs du panneau de mission** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Pictogrammes de forteresse, d’or et d’ennemis, valeurs alignées. [Comparatif](design/Visuels_Compteurs_Mission.md)

- [x] **PV, menace et butin des attaquants** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Cœur, tour et pile de pièces dans la prévision et l’inspection. [Comparatif](design/Visuels_PV_Ennemis.md)

- [x] **Statistiques avant recrutement** — Maquette v0.294 acceptée pour le prototype le 4 décembre, à brancher. Pastilles de statistiques, effets et prix à l’emplacement envisagé. [Comparatif](design/Visuels_Apercu_Recrutement.md)

- [x] **Gains et contreparties avant amélioration** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Pastilles et signes dans les aperçus de niveau et de spécialisation. [Comparatif](design/Visuels_Apercu_Amelioration.md)

- [x] **Statistiques dans la fiche du défenseur** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Dégâts, intervalle, portée et effets dans les deux modes de lecture. [Comparatif](design/Visuels_Fiche_Defenseur.md)

- [x] **Chiffres clés du bilan essentiel** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Pictogrammes des tuiles, distinction des monnaies et jauge de forteresse. [Comparatif](design/Visuels_Bilan_Essentiel.md)

- [x] **Composition des dégâts au bilan des défenseurs** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. La jauge de PV retirés détaille les trois composantes. [Comparatif](design/Visuels_Bilan_Defenseurs.md)

- [x] **Pertes et soins dans le bilan des vagues** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Les deux mouvements se comparent avec une échelle commune. [Comparatif](design/Visuels_Bilan_PV.md)

- [x] **Pictogrammes dans les bonus acquis** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Les effets et leurs contreparties restent visibles dans les cartes à une et deux rangées. [Comparatif](design/Visuels_Bonus_Acquis.md)

- [x] **Pictogrammes dans les offres de bonus** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Les 75 bonus des deux factions affichent leurs pictogrammes et pastilles. [Comparatif](design/Visuels_Offres_Bonus.md)

- [x] **Biomes et progression dans la liste des chapitres** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. La liste montre l’icône du biome et les réussites des dix missions. [Comparatif](design/Visuels_Chapitres_Biomes.md)

- [x] **Pictogrammes des arbres de talents** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Le lot 5A est essayé dans les six arbres. [Comparatif](design/Visuels_Icones_Talents.md)

- [x] **États des recrues en boutique** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Les cartes distinguent le seuil de missions, les PO insuffisantes, l’option choisie et l’amélioration. [Comparatif](design/Visuels_Etats_Boutique.md)

- [x] **Repères d’avantage dans le comparatif de boutique** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. Un + ou un − donne le sens de l’écart selon le type de caractéristique. Les 40 fiches actives sont contrôlées. [Comparatif](design/Visuels_Comparatif_Boutique.md)

- [x] **Prix et limites des recrues dans les boutons** — Maquette v0.294 acceptée pour le prototype le 3 décembre, à brancher. La pièce barrée désigne un manque d’or et les losanges pleins les exemplaires déjà déployés. [Comparatif](design/Visuels_Prix_Recrutement.md)

- [x] **Repère de l’option de boutique en campagne** — Maquette v0.294 sur les deux factions, acceptée pour le prototype par le porteur. La quatrième case affiche un +, une coche, une médaille ou un cadenas selon l’état. Le héros débloqué garde sa propre case. [Comparatif](design/Visuels_Option_Campagne.md)

- [x] **Icônes de l'interface, lot 5 de la revue de lisibilité** — Demandé par le porteur le 1er décembre 2026 (« Oui, lot 5 »). 73 icônes en trois livraisons : **5A** mission et caractéristiques (14 : or, PV, forteresse, ennemis, dégâts, cadence, portée, explosion, rebond, malédiction, brûlure, cibles, rayon, niveau), **5B** menus (20 : PO, XP, talent, marques de boutique, emblèmes, biomes, cor d'alarme), **5C** effets de bonus (39, dont 26 pastilles de condition). Noms, tailles, emplacements et associations : [Format_icones_interface.md](design/Format_icones_interface.md), [liste](design/icones_interface.json). Contrôle : `python prototype/tools/check_icons.py --lot 5A`. Branchement par Claude Code après validation du porteur, sous-lot par sous-lot. [Lot 5A complet](design/Visuels_Icones_5A.md) livré le 2 décembre après validation du style. Les 39 PNG passent le contrôle. 5A validé par le porteur pour le prototype le 2 décembre, à brancher. [Lot 5B](design/Visuels_Icones_5B.md) validé pour le prototype le 2 décembre, à brancher. [Lot 5C](design/Visuels_Icones_5C.md) livré pour revue le 2 décembre, 52 PNG contrôlés. Contrôle global des visuels : 117 PNG conformes. 5C validé par le porteur pour le prototype le 2 décembre, à brancher.

- [x] **Plateau sans étiquettes E1 à E6** — Maquette contrôlée sur copie v0.283 en préparation et en combat, à intégrer par Claude Code. [Comparatif](design/Visuels_Plateau_Sans_Numeros.md). Contrôle du désert et du littoral réalisé dans les deux factions.

- [x] **Cartouche E3 recouvert par la forteresse en mission 127** — Retiré de la file le 1er décembre 2026 après la décision de supprimer les étiquettes du plateau. [Écran complet](design/Visuels_Cartouches_Armees.md).

- [x] **Cartouches de deux emplacements occupés et serrés** — Décalage conditionnel du repère supérieur essayé dans quatre missions. Retiré de la file le 1er décembre 2026 après la décision de supprimer les étiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Campagne.md).

- [x] **Cartouche E2 dans la mission 121** — Comparatif sur copie v0.282, défenseur posé et aperçu d’achat. Retiré de la file le 1er décembre 2026 après la décision de supprimer les étiquettes du plateau. [Comparatif](design/Visuels_Cartouches_Mine.md).

- [x] **Éclat du Paladin dans un virage** — Tir depuis E2 au Gué. Trajectoire et arrivée du repère de ralentissement vérifiées. [Comparatif](design/Visuels_Paladin_Virage.md).

- [x] **Traînée du Seigneur quand la cible dépasse la lame** — Maquette en combat à la Mine et vol témoin au Gué. Validé pour le prototype le 1er décembre 2026 (cd44387f), à brancher. [GIF et réglage](design/Visuels_Heros_Deux_Sens.md).

- [x] **Départs de tir des héros au Gué** — Éclat du Paladin et départ au sol du Seigneur contrôlés sur copie v0.279. Correction de la lame livrée. [Comparatif](design/Visuels_Departs_Heros.md).

- [x] **Filtrage des deux vétérans** — Essai sur deux fonds et dans les deux factions. Validé pour le prototype le 1er décembre 2026 (bedf98bc). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Veterans.md).

- [x] **Filtrage du Piégeur nain et du Poseur de mines** — Essai à deux emplacements de la Mine. Validé pour le prototype le 1er décembre 2026 (32e8f630). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Pieges.md).

- [x] **Filtrage du Marchand mercenaire et du Pillard gobelin** — Essai à taille native au Ravin des Ardoises. Validé pour le prototype le 1er décembre 2026 (0f885115). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Pillage.md).

- [x] **Filtrage du Totem de guerre et de l’Ancien des tribus** — Essai à taille native au Ravin des Ardoises. Validé pour le prototype le 1er décembre 2026 (b599f3c7). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Totem_Ancien.md).

- [x] **Filtrage du Prêtre guerrier et du Chaman des marais** — Essai à taille native au Ravin des Ardoises. Validé pour le prototype le 1er décembre 2026 (cf0a1911). Les six réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Soutien.md).

- [x] **Filtrage des mages de foudre et de givre** — Essai au Ravin des Ardoises, avec chaîne et ralentissement. Validé pour le prototype le 1er décembre 2026 (c5b9e46e). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Foudre_Givre.md).

- [x] **Filtrage du Pyromancien et du Brûleur de cendres** — Essai en combat au Ravin des Ardoises. Validé pour le prototype le 1er décembre 2026 (742e1950). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Feu.md).

- [x] **Filtrage des arbalètes de l’Alliance** — Comparaison sur deux fonds et pendant la recharge. Validé pour le prototype le 1er décembre 2026 (c8769315). Le réglage de l’Arbalétrier nain est livré. L’Arbalète lourde conserve son rendu actuel. [GIF et réglage](design/Visuels_Filtrage_Arbaletes.md).

- [x] **Filtrage de la Balliste royale et de la Baliste de guerre** — Essai sur les quatre planches au Seuil des Cendres. Validé pour le prototype le 1er décembre 2026 (012c9b2c). Les quatre réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Balistes.md).

- [x] **Filtrage du Bombardier nain et de la Catapulte gobeline** — Comparaison sur sol volcanique en garde et pendant le geste complet. Validé pour le prototype le 1er décembre 2026 (f9806529). Les huit réglages d’import sont livrés. [GIF et réglage](design/Visuels_Filtrage_Machines.md).

- [x] **Contours du Sapeur au lancer** — Essai de filtrage de sa planche d’attaque, vérifié au Seuil des Cendres. Validé le 1er décembre 2026 (6e2f72f2), réglage livré. [GIF et planches](design/Visuels_Silhouettes_Siege.md).

- [x] **Filtrage des armes fines des deux lanceurs trolls** — Essai sur les planches de garde et de lancer, GIF à taille native. Validé pour le prototype le 30 novembre 2026 (af3256ff). Onze réglages d’import livrés, contrôle complémentaire au Seuil des Cendres. [Comparatif](design/Visuels_Armes_Fines.md).

- [x] **Comparatif des silhouettes des tireurs au Gué** — Douze défenseurs des deux factions, en repos et pendant le tir. Revue à taille de jeu sur v0.279. [Planches](design/Visuels_Silhouettes_Tir.md).

- [x] **Contrôle commun de l’inspection des ennemis** — Les quatre repères approuvés ont été essayés ensemble sur copie v0.279, dans les deux factions. À brancher. [Comparatif et guide](design/Visuels_Inspection_Ennemis.md).

- [x] **Entrée de l’ennemi survolé** — Étiquette et point de départ mis en évidence sur les cartes à plusieurs entrées. Validé pour le prototype le 30 novembre 2026 (6a99724e), à brancher. [Comparatif](design/Visuels_Entree_Ennemi.md).

- [x] **Portrait de l’ennemi inspecté** — Portrait repris de la prévision de vague, dans la fiche de survol. Validé pour le prototype le 30 novembre 2026 (ed5aac92), à brancher. [Comparatif](design/Visuels_Portrait_Ennemi.md).

- [x] **Repère de la Tortue gardienne** — Bouclier à côté de sa barre lorsque l’ennemi inspecté lui transfère une partie des dégâts. Validé pour le prototype le 30 novembre 2026 (4e1aa720), à brancher. [Comparatif](design/Visuels_Gardienne_Survol.md).

- [x] **Repère de l’ennemi survolé** — Chevron au-dessus de la barre de PV lorsque les ennemis se superposent. Validé pour le prototype le 30 novembre 2026 (b14765dc), à brancher. [Comparatif](design/Visuels_Ennemi_Survole.md).

- [x] **Contrôle commun des miniatures de campagne** — 400 comparaisons avant-après dans les deux factions et deux planches d’exemples. Les visuels approuvés sont prêts au branchement. [Planches et guide](design/Visuels_Miniatures_Campagne.md).

- [x] **Bassins et végétation dans les miniatures des marais** — Calques de combat, roseaux, saules et ruines. Les tronçons inondés se lisent toujours en cyan. Validé pour le prototype le 30 novembre 2026 (5f183bd2), à brancher. [Comparatif](design/Visuels_Miniatures_Decors_Marais.md).

- [x] **Décor dans les miniatures du Gué** — Pins, rochers et végétaux du plateau, quatre par carte des missions 1 à 20. Validé pour le prototype le 30 novembre 2026 (7b2af900), à brancher. [Comparatif](design/Visuels_Miniatures_Decors_Gue.md).

- [x] **Pins et rochers dans les miniatures des Ardoises** — Jusqu’à trois pièces par carte des missions 21 à 40. Validé pour le prototype le 30 novembre 2026 (f5e7b7a9), à brancher. [Comparatif](design/Visuels_Miniatures_Ardoises.md).

- [x] **Décor adverse dans les miniatures des citadelles** — Trois pièces par carte des missions 81 à 100. Validé pour le prototype le 30 novembre 2026 (f61811e7), à brancher. [Comparatif](design/Visuels_Miniatures_Citadelles.md).

- [x] **Strates et décor dans les miniatures des mines** — Calque du plateau et trois pièces par carte des missions 121 à 140. Validé pour le prototype le 30 novembre 2026 (4cd35b24), à brancher. [Comparatif](design/Visuels_Miniatures_Mines.md).

- [x] **Dunes et ruines dans les miniatures du désert** — Calque de sable et trois éléments du décor par carte des missions 101 à 120. Validé pour le prototype le 30 novembre 2026 (3c6a8f88), à brancher. [Comparatif](design/Visuels_Miniatures_Desert.md).

- [x] **Cendres et décor dans les miniatures volcaniques** — Calque du plateau et trois pièces par carte des missions 61 à 80. Validé pour le prototype le 30 novembre 2026 (7d1b55d6), à brancher. [Comparatif](design/Visuels_Miniatures_Volcan.md).

- [x] **Mer et falaises dans les miniatures du littoral** — Calque de combat réemployé, avec fondu de la mer vers le fond de l’aperçu. Validé pour le prototype le 30 novembre 2026 (f052440c), à brancher. [Comparatif](design/Visuels_Miniatures_Littoral.md).

- [x] **Décor dans les miniatures de la nécropole** — Trois pièces par carte des missions 181 à 200. Validé pour le prototype le 30 novembre 2026 (2a360986), à brancher. [Comparatif](design/Visuels_Miniatures_Necropole.md).

- [x] **Miniatures des îles flottantes, missions 141 à 160** — Falaises suspendues et nuages au-dessous de la surface. Validé pour le prototype le 30 novembre 2026 (2e72cdaf), à brancher. [Comparatif](design/Visuels_Miniatures_Iles.md).

- [x] **Forteresses par faction dans les miniatures** — Les bâtiments du jeu sont réduits à 24 px et reliés à la fin de la chaussée. Validé pour le prototype le 30 novembre 2026 (cf3b540c), à brancher. [Comparatif](design/Visuels_Forteresses_Miniatures.md).

- [x] **Entrées numérotées dans les miniatures de campagne** — Repères de la même couleur que ceux de la prévision de vague, contrôlés sur les 114 cartes à plusieurs entrées. Validé pour le prototype le 30 novembre 2026 (23a9e06b), à brancher. [Comparatif](design/Visuels_Entrees_Miniatures.md).

- [x] **Rivière et pont dans la miniature de la mission 1** — Calques existants réemployés et contrôlés avec trois missions témoins. Validé pour le prototype le 30 novembre 2026 (7d089fe2), à brancher. [Comparatif](design/Visuels_Miniature_Gue.md).

- [x] **Tronçons inondés dans les miniatures des missions 51 à 60** — Traits bleu-vert et légende dans l’aperçu de la campagne. Géométrie vérifiée sur les dix cartes. Validé pour le prototype le 30 novembre 2026 (d370a41b), à brancher. [Comparatif](design/Visuels_Miniatures_Marais.md).

- [x] **Portée de tir pendant la Tempête de sable** — Réduction pendant la rafale et rétablissement vérifiés dans les deux factions à ×1 et ×2. Correction visuelle de la tangence validée pour le prototype le 30 novembre (262a6447), à reprendre au branchement. [Captures](design/Visuels_Portee_Tir_Tempete.md).

- [x] **Portée sur la route** — Filet sombre découpé par l’anneau aux intersections pour la portée actuelle et l’aperçu d’achat. Vérifiées à taille de jeu, au Gué et sur une carte à trois entrées. Validé pour le prototype le 30 novembre 2026 (6d290cb7), à brancher. [Comparatif](design/Visuels_Portee_Tir.md).

- [x] **Repères des emplacements de défense** — Sélection et numéros essayés à taille de jeu au Gué et sur une carte à trois entrées. Validé pour le prototype le 30 novembre 2026 (c1b12a47), à brancher. [Comparatif](design/Visuels_Reperes_Emplacements.md).

- [x] **Repères du bouton de vitesse** — Trois PNG essayés en préparation, en combat et pendant le décompte. Validé pour le prototype le 30 novembre 2026 (6231d875), à brancher. [Comparatif](design/Visuels_Repere_Vitesse.md).

- [x] **Lisibilité des liens de synergie** — Trois situations contrôlées dans les deux factions, dont un aperçu de spécialisation qui traverse la chaussée et la rivière. Validé pour le prototype le 30 novembre 2026 (67d1aaf2), à brancher. [Comparatif](design/Visuels_Liens_Synergies.md).

- [x] **Emblèmes du bilan de partie** — Trois PNG essayés dans les deux factions, à taille de jeu. Validé pour le prototype le 30 novembre 2026 (ab74d253), à brancher. [Comparatif](design/Visuels_Bilan_Resultat.md).

- [x] **Signal de perte de PV de la forteresse** — Proposition essayée en combat dans les deux factions, dont une arrivée fatale et deux cartes à entrées multiples. Validé pour le prototype le 30 novembre 2026 (269307c9), à brancher. [Comparatif](design/Visuels_Signal_Breche.md).

- [x] **Pictogrammes des annonces de vague** — Trois signes pour le compte à rebours, le départ et la finale. Vérifiés à taille de jeu dans les deux factions, avec le panneau du boss visible au départ final. Validé pour le prototype le 30 novembre (91a179c5), à brancher. [Comparatif](design/Visuels_Annonces_Vague.md).

- [x] **Repères d’entrée dans la prévision de vague** — Puces colorées avec numéro et effectif. Le cinquième groupe apparaît en 197 Héroïque. Validé pour le prototype le 30 novembre (4a177bca), à brancher. [Comparatif](design/Visuels_Previsions_Entrees.md).

- [x] **Habillage du panneau du boss** — Portrait de l’attaquant et cadre distinct si son arrivée entraîne la défaite. Essai dans les deux factions, avec et sans survol. Validé pour le prototype le 30 novembre (eeae4992), à brancher. [Comparatif](design/Visuels_Panneau_Boss.md).

- [x] **Bonus des Vétérans dans la fiche de combat** — Repère des vagues tenues pour les types 40 et 45, testé jusqu’au plafond et après revente et rachat. Validé pour le prototype le 30 novembre (24d517d2), à brancher. [Aperçu](design/Visuels_Fiche_Veterans.md).

- [x] **Contrôle commun des bandeaux d’affixe** — Série approuvée vérifiée sur copie v0.275 avec le Cor d’alarme existant. Guide de branchement et planche des dix bandeaux, validés par le porteur le 30 novembre 2026 (d8a3fe7f). [Guide](design/Visuels_Bandeaux_Affixes.md).

- [x] **Pictogramme des Vents contraires** — Fanion bleu-gris pour l’affixe permanent. Comparaison dans les deux factions, dans les Ardoises et lors des rappels héroïques. Validé pour le prototype le 30 novembre (735aa814), à brancher. [Comparatif](design/Visuels_Vents_Contraires.md#pictogramme-des-vents-contraires-en-v0274).

- [x] **Pictogramme de la Crue** — Deux états au Gué et lors des rappels dans le désert et sur le littoral. Essai à taille native en 2, 20, 115 et 176. Validé pour le prototype le 30 novembre (c96cb032), à brancher. [Comparatif](design/Visuels_Crue_Gue.md#pictogramme-de-la-crue-en-v0274).

- [x] **Pictogramme des Vapeurs toxiques** — Deux états vérifiés en 51, 60, 117 et 178, dont la succession avec la Brume marine. Validé pour le prototype le 30 novembre (cd60deed), à brancher. [Comparatif](design/Visuels_Vapeurs_Toxiques.md#pictogramme-des-vapeurs-toxiques-en-v0274).

- [x] **Pictogramme des Éruptions** — Cratère et panache en deux états. Vérifié à taille native dans le volcan et sur deux rappels héroïques. Validé pour le prototype le 30 novembre (426263a6), à brancher. [Comparatif](design/Visuels_Biome_Volcanique.md#pictogramme-des-éruptions-en-v0274).

- [x] **Pictogramme de la Tempête de sable** — Rafale dorée à l’annonce et ocre avec davantage de grains en phase active. Vérifié en 111, 120, 137 et 173. Validé pour le prototype le 30 novembre (da6ffdb9), à brancher. [Comparatif](design/Visuels_Biome_Desert.md#pictogramme-de-la-tempête-de-sable-en-v0274).

- [x] **Pictogramme des Courants ascendants** — Remous doré à l’annonce et vert pâle à l’impulsion. Le rappel héroïque affiche la distance du bond en entier. Essai à taille native en 141, 156, 175 et 166. Validé pour le prototype le 29 novembre (d9cf087e), à brancher. [Comparatif](design/Visuels_Courants_Ascendants.md#pictogramme-des-courants-ascendants-en-v0274).

- [x] **Pictogramme de l’Éboulement** — Deux états à taille native. Blocage des entrées 1 et 2 observé en 134, rappel héroïque en 146 et 174. Validé pour le prototype le 29 novembre (85e49829), à brancher. [Comparatif](design/Visuels_Transitions_Eboulement.md#pictogramme-de-léboulement-en-v0274).

- [x] **Pictogramme du Drain d’âmes** — Feu follet doré à l’annonce, violet sous l’effet. Vérifié à taille native dans les deux factions, dont la succession avec la Brume marine en Héroïque. Validé pour le prototype le 29 novembre (9d65a560), à brancher. [Comparatif](design/Visuels_Drain_Ames.md#pictogramme-du-drain-dâmes-en-v0274).

- [x] **Pictogramme de la Brume marine** — Nappes dorées à l’annonce et bleu pâle sous l’effet. Comparaison à taille native en Normal et en rappel Héroïque sur copie v0.274. Validé pour le prototype le 29 novembre (bdd0bb32), à brancher. [Comparatif](design/Visuels_Cotes_Recifs.md#pictogramme-de-la-brume-marine-en-v0274).

- [x] **Cor d’alarme : lisibilité des boucliers dans les groupes** — Repère compact et transition selon la distance projetée, comparés en copie v0.274 dans les deux factions et en Héroïque. Validé pour le prototype le 29 novembre (66592895), à brancher. [Comparatif](design/Visuels_Cor_Alarme.md#boucliers-dans-les-groupes-en-v0274).

- [x] **Espacement des emblèmes dans les onglets de difficulté** — Proposition essayée en copie v0.274, trois emblèmes déplacés de 4 px vers la gauche pour dégager le libellé Héroïque. Validé pour le prototype le 29 novembre (60f79dff), à brancher. [Avant-après](design/Visuels_Onglets_Difficulte.md#espacement-des-emblèmes-en-v0274).

- [x] **Seigneur de guerre : lame pendant l’armé** — Sept poses reprises dans la frappe v0.274 pour corriger le dédoublement. Contrôle en combat dans les deux sens. Validé pour le prototype le 29 novembre (16b15e4d), à brancher. [GIF et planche](design/Visuels_Seigneur_de_guerre.md#lame-unique-pendant-larmé-en-v0274).

- [x] **Unités héroïques du prototype** — Paladin du Rempart et Seigneur de guerre, types 48 et 49. Garde, attaque et cri du Seigneur contrôlés en v0.324. [Contrôle au Gué](design/Visuels_Heros_Gue_v0324.md) · [Paladin](design/Visuels_Paladin_du_Rempart.md) · [Seigneur de guerre](design/Visuels_Seigneur_de_guerre.md)

- [x] **Laurier des chapitres héroïques terminés** — Icône dorée de 16 à 20 px, dans la liste des chapitres (onglet Héroïque) et dans l'encart « Héroïque · chapitre N » de l'écran de campagne. Dessinée par le code dans la v0.270. Visuel validé par le porteur le 29 novembre 2026 (a5b137fc), à intégrer en 16 et 20 px. [Fiche et comparaison](design/Visuels_Laurier_Heroique.md).

- [x] **Profondeur du plateau** — Généraliser le tri par l’appui projeté aux décors et effets ancrés. Validation des recouvrements en combat après branchement. [Règle et contrôle du plateau](design/Visuels_Profondeur_Plateau.md). Premiers essais forteresse et décors déclarés par carte livrés sur copie v0.284. [Comparatif forteresse et phare](design/Visuels_Profondeur_Plateau.md#forteresse-et-décors-en-volume). Application aux cendres d’éruption essayée sur 77 et 80. [Comparatif des cendres](design/Visuels_Profondeur_Plateau.md#cendres-dune-éruption-active). Contrôle de la copie de travail v0.287 sur 3, 17 et 41. [Comparatif des décors des premières cartes](design/Visuels_Profondeur_Plateau.md#arbres-rochers-et-ruines-sur-la-copie-v0287). Contrôle du carreau et de la hache sur la copie v0.287 en 2 et 94. [Comparatif des tirs en vol](design/Visuels_Profondeur_Plateau.md#projectiles-en-vol-sur-la-copie-v0287). Contrôle des chutes et de leur extinction sur 2 et 94. [Comparatif des éliminations](design/Visuels_Profondeur_Plateau.md#éliminations-sur-la-copie-v0287). Contrôle des impacts et des cercles de zone sur 2 et 94. [Comparatif des impacts et cercles de zone](design/Visuels_Profondeur_Plateau.md#impacts-et-cercles-de-zone-sur-la-copie-v0287). Contrôle des nappes et du transfert d’âme sur 51 et 191. [Comparatif des nappes et du transfert](design/Visuels_Profondeur_Plateau.md#nappes-au-sol-et-transfert-dâme-sur-la-copie-v0287). Contrôle des amas de l’Éboulement sur 134 et 140. [Comparatif des amas aux entrées](design/Visuels_Profondeur_Plateau.md#amas-de-léboulement-sur-la-copie-v0287). Contrôle du givre et des ombres en 2, 54 et 141. [Comparatif du givre et des ombres](design/Visuels_Profondeur_Plateau.md#givre-et-ombres-sous-les-silhouettes-sur-la-copie-v0287). Le tri est intégré dans la v0.287 (f79dbd8d).

- [x] **Pictogramme des Éruptions sur le défenseur concerné** — Maquette v0.287 dans les deux factions et en rappel héroïque, avec deux unités identiques. Le bandeau garde le compte à rebours. Intégré en v0.289 (f257099c). [Comparatif](design/Avertissement_Eruptions.md#repère-sur-le-défenseur-et-bandeau-allégé)

- [x] **Cases de recrutement compatibles avec une synergie** — Maquette v0.287 au Gué dans les deux factions. Intégré en v0.290 (7325287b). [Comparatif](design/Visuels_Liens_Synergies.md#cases-où-recruter-un-partenaire)

- [x] **Pastille de niveau près de la forteresse** — Maquette v0.287 pour dégager la pastille sur la mission 122. Comparaison dans les deux factions aux niveaux 2 et 4B. Accepté pour le prototype par le porteur le 1er décembre (6ef37219), à intégrer. [Comparatif](design/Visuels_Profondeur_Plateau.md#pastille-de-niveau-près-de-la-forteresse)

- [x] **Liseré des cases de synergie** — Maquette v0.291 en réponse au maillon caché derrière le défenseur. Accepté pour le prototype par le porteur le 1er décembre (3d0ff098) et intégré en v0.293. [Maillon décalé pour les cas résiduels](design/Visuels_Liens_Synergies.md#maillon-décalé-sur-la-v0294) accepté le 2 décembre pour le prototype, à brancher.

- [x] **Habillage des repères de case au clavier** — Maquette v0.291 vérifiée aux missions 2, 122 et 145 dans les deux factions. Accepté pour le prototype le 1er décembre (1fe19d92) et intégré en v0.293. [Nouvelle proposition de dégagement](design/Visuels_Numeros_Clavier.md#dégagement-des-cartouches-sur-la-v0294) acceptée pour le prototype le 2 décembre, à brancher.

- [x] **Flèche sur les cartes à entrée unique** — Maquette v0.291 à taille de jeu. Contrôle sur trois cartes à entrée unique et une carte à deux entrées. Accepté pour le prototype par le porteur le 1er décembre (17714000), à intégrer. [Comparatif](design/Visuels_Fleche_Entree_Unique.md)

- [x] **Repères compacts sur les cartes à plusieurs entrées** — Maquette v0.291 à taille de jeu. Contrôle du survol et de l’inspection dans les deux factions. Accepté pour le prototype par le porteur le 1er décembre (99264595), à intégrer. [Comparatif](design/Visuels_Reperes_Entrees_Multiples.md)

- [x] **Jauge au pied de la forteresse** — Maquette v0.291 en préparation et après des dégâts réels. Acceptée pour le prototype par le porteur le 1er décembre (151a309b), à intégrer. [Comparatif](design/Visuels_Jauge_Forteresse.md)

- [x] **Bulle de perte de PV raccourcie** — Maquette v0.291 après une arrivée simple et deux arrivées fatales, dans les deux factions. Acceptée pour le prototype par le porteur le 1er décembre (d0a23898), à intégrer. [Comparatif](design/Visuels_Perte_PV_Compacte.md)

- [x] **Dégagement de la barre sous la bulle de dégâts** — Maquette v0.291 testée aux missions 2 et 122. Accepté pour le prototype par le porteur le 1er décembre (86ab4ed6), à intégrer. [Comparatif](design/Visuels_Perte_PV_Compacte.md#dégager-la-barre-ennemie-au-départ-de-la-bulle)

- [x] **Jauges des ennemis ordinaires indemnes** — Maquette v0.291 en groupe, après impact et au survol. Accepté pour le prototype par le porteur le 1er décembre (96a0b974), à intégrer. [Comparatif](design/Visuels_Jauges_Ennemis.md)

- [x] **Alerte d’éruption pendant l’éclatement du Golem** — Maquette de deux chevrons pendant la dernière seconde de l’avertissement, corrigée pour respecter le plan du socle. Le porteur conserve le médaillon actuel sans chevrons, décision du 11 décembre 2026. [Comparatif avec les Braises](design/Visuels_Golem_Braise.md#alerte-déruption-et-naissance-des-braises-en-v0284).

- [x] **Séparation des Braises au virage** — Écart d’affichage commun à l’éclatement du Golem, validé pour le prototype le 29 novembre 2026 (aeb387ff). [Fiche et captures](design/Visuels_Golem_Braise.md#séparation-des-braises-au-virage).

- [x] **Signal de vol d’or du Crabe pilleur** — Pastille près de la forteresse, à partir du montant réel. Validé pour le prototype le 29 novembre 2026 (e51aa9a6), à brancher. [Fiche et GIF](design/Visuels_Crabe_Pilleur.md#vol-dor-à-la-forteresse).

- [x] **Aura du Paladin du Rempart** — Repères au sol et portée du soutien en sélection validés pour le prototype le 29 novembre 2026 (7e9cd365), à brancher. [Fiche et captures](design/Visuels_Paladin_du_Rempart.md#aura-de-soutien-sur-le-plateau).

- [x] **Habillage des onglets de difficulté** — Onglet actif souligné, cadenas et sablier suivant la disponibilité du mode. Validé pour le prototype le 29 novembre 2026 (f408da3d), à intégrer. [Fiche et comparaison](design/Visuels_Onglets_Difficulte.md).

- [x] **Habillage de la fiche Héroïque** — Colonnes distinctes pour les traits et les bonus, nouveautés surlignées. Validé pour le prototype le 29 novembre 2026 (86143952), à intégrer. [Fiche et captures](design/Visuels_Fiche_Heroique.md).

- [x] **Habillage de l’encart Héroïque** — Traits, compteur de bonus et nouveautés regroupés. Validé pour le prototype le 29 novembre 2026 (66db8930), à intégrer. [Fiche et comparaison](design/Visuels_Encart_Heroique.md).

- [x] **Cadre des cartes de bonus héroïques** — Cadre ambre testé sur les offres v0.272 en Alliance et Horde. Validé pour le prototype le 29 novembre 2026 (fe3b26f3), à intégrer. [Fiche et comparaison](design/Visuels_Carte_Bonus_Heroique.md).

- [x] **Icônes des 12 traits de champions mutants (Héroïque)** — Planche de pictogrammes à 11 px et aura segmentée. Les douze traits ont été contrôlés dans les deux factions sur v0.263. Validé par le porteur le 28 novembre 2026. À intégrer par Claude Code. [Planche et captures](design/Visuels_Champions_Heroiques.md).

- [x] **Bouquetin des crêtes (Ardoises, missions 31 à 40)** — Pose fixe, marche (6b9c4c9b), charge (3fd547c7) et élimination (9ce24ce7) validées le 28 novembre 2026. Lot à brancher pour `enemy.neutral.ibex`. [Fiche et captures](design/Visuels_Bouquetin_Cretes.md).

- [x] **Golem de magma et Braise (Volcan, missions 71 à 80)** — Silhouettes contrôlées et validées le 28 novembre 2026 (419f6446). Marche du Golem validée le 28 novembre 2026 (9c4ae96e), à brancher. Course de la Braise validée le 28 novembre 2026 (78fb84a8), à brancher. Éclatement du Golem validé dans sa version actuelle le 28 novembre 2026 (f70b7100), à brancher. Élimination de la Braise validée le 28 novembre 2026 (67de7243), à brancher. [Fiche et captures](design/Visuels_Golem_Braise.md).

- [x] **Scorpion des dunes (Désert, missions 111 à 120)** — Marche et mort, `enemy.neutral.scorpion`, taille 1,0. Il court deux fois plus vite pendant la Tempête de sable. Pose fixe validée le 28 novembre 2026 (270afb28), à brancher. Course validée le 28 novembre 2026 (5c40a3ae), à brancher. Élimination validée le 28 novembre 2026 (acac6997), à brancher. [Fiche et captures](design/Visuels_Scorpion_Dunes.md).

- [x] **Taupe des galeries (Mines, missions 131 à 140)** — Marche et mort, `enemy.neutral.mole`, taille 0,85, et si possible un monticule en mouvement pour ses passages sous terre (dessiné par le code pour l'instant). Pose fixe validée le 28 novembre 2026 (786499f8), à brancher. Marche validée le 29 novembre 2026 (98444613), à brancher. Enfouissement, monticule mobile et sortie validés le 29 novembre 2026 (720f1976), à brancher. Élimination validée le 29 novembre 2026 (2e73e8ce), à brancher. [Fiche et captures](design/Visuels_Taupe_Galeries.md).

- [x] **Crabe pilleur (Côtes, missions 171 à 180)** — Marche et mort, `enemy.neutral.crab`, taille 1,0. Il vole de l'or en atteignant la forteresse. Pose fixe validée le 29 novembre 2026 (5c5be361), à brancher. Démarche latérale validée le 29 novembre 2026 (841874c9). Orientation de marche révisée (entrée de face et quatre vues en virage) validée le 29 novembre 2026 (2fefd428), à brancher. Élimination validée pour le prototype le 29 novembre 2026 (f8c20aff), à brancher. [Fiche et captures](design/Visuels_Crabe_Pilleur.md).

- [x] **Affixe Crue (Gué, missions 2 à 20)** — Filets d’annonce, lame d’eau qui s’élargit et écume orientée dans les virages, sous le pont. Planches et essais livrés. Première version validée le 24 novembre 2026. À intégrer par Claude Code. [GIF et fiche](design/Visuels_Crue_Gue.md).

- [x] **Affixe Vapeurs toxiques (Marais, missions 41 à 60)** — Volutes autour des bassins à l’annonce et au pied des défenseurs une fois actives. Planches et vérifications livrées. Premier jet validé le 24 novembre 2026. À intégrer par Claude Code. [GIF et fiche](design/Visuels_Vapeurs_Toxiques.md).

- [x] **Affixe Cor d’alarme (Citadelle, missions 81 à 100)** — Cor animé dans le bandeau, bouclier doré et éclats d’application et de rupture. Essai en groupes serrés livré. Premier jet validé, à brancher. Affiner ensuite la lisibilité des boucliers dans les groupes serrés. [GIF et fiche](design/Visuels_Cor_Alarme.md).

- [x] **Affixe Courants ascendants (Îles flottantes, missions 141 à 160)** — Quatre planches et bond visuel avec ombre au sol et reprise de la marche. Rappel en Héroïque sur la mission 166 et regroupement des remous contrôlés en v0.273. Lecture aux vitesses ×1 et ×2 contrôlée en v0.274. Validé pour le prototype le 29 novembre, à brancher. [GIF et fiche](design/Visuels_Courants_Ascendants.md).

- [x] **Affixe Drain d’âmes (Nécropole, missions 181 à 200)** — Volutes d’annonce et d’activité, âme dirigée vers chaque ennemi soigné et éclat d’absorption. Planches et contrôles livrés. Validé par le porteur le 24 novembre 2026. À intégrer par Claude Code. [GIF et fiche](design/Visuels_Drain_Ames.md).

- [x] **Décor du Gué, missions 1 à 20** — Sept images sur dix plateaux, validées le 23 novembre 2026 (3feb9b09). Branchement à faire par Claude Code. [Fiche et captures](design/Visuels_Gue_01_20.md).

- [x] **Décor des Ardoises, missions 21 à 40** — Six pièces sur onze cartes, validées le 22 novembre 2026 (6ecb5d3). Branchement à faire par Claude Code. [Fiche et captures](design/Visuels_Ardoises_21_40.md).

- [x] **États d’endommagement des forteresses** — Trois calques par faction validés le 22 novembre 2026 (lot c81b52a). Branchement à faire par Claude Code. [Captures](design/Visuels_Degats_Forteresses.md).

- [x] **Nouveaux tracés du littoral, missions 161 à 180** — 100 placements adaptés, 48 captures de combat dans les deux factions. Alerte, active et dissipation de la Brume marine vérifiées en 174 et 180. [Captures](design/Visuels_Cotes_Recifs.md#décors-sur-les-nouveaux-tracés-des-missions-161-à-180). Implantations actives depuis la v0.242. [Contrôle complémentaire de la Brume marine en v0.283](design/Visuels_Cotes_Recifs.md#contrôle-de-la-brume-marine-en-v0283).

- [x] **Nouveaux tracés de la nécropole, missions 181 à 200** — 100 placements adaptés, quarante captures de combat dans les deux factions. Revenants visibles sur 191 à 200. [Captures](design/Visuels_Necropole.md#décors-sur-les-nouveaux-tracés-des-missions-181-à-200). Implantations actives depuis la v0.242. [Comparatif de la relève et du soin](design/Visuels_Necropole.md#relève-du-revenant-sous-le-drain-dâmes-en-v0283).

- [x] **Nouveaux tracés des îles flottantes, missions 151 à 160** — 50 emplacements adaptés, vingt vues avec Aigles des cimes en vol dans les deux factions. [Captures](design/Visuels_Iles_Flottantes.md#décor-sur-les-nouveaux-tracés-des-missions-151-à-160). Implantations actives depuis la v0.242. [GIF à taille de jeu](design/Visuels_Iles_Flottantes.md#aigles-sous-les-courants-ascendants-en-v0283).

- [x] **Nouveaux tracés des îles flottantes, missions 141 à 150** — 50 emplacements adaptés, vingt vues de combat dans les deux factions. [Captures](design/Visuels_Iles_Flottantes.md#décor-sur-les-nouveaux-tracés-des-missions-141-à-150). Lot 60d2efe validé le 22 novembre 2026, à activer par Claude Code.

- [x] **Nouveaux tracés des mines, missions 131 à 140** — 50 emplacements adaptés, 34 captures et trois entrées bloquées à tour de rôle à la Voûte Instable. [Captures](design/Visuels_Biome_Mines.md#décor-sur-les-nouveaux-tracés-des-missions-131-à-140). Lot f2a2d99 validé le 22 novembre 2026, à activer par Claude Code.

- [x] **Nouveaux tracés des mines, missions 121 à 130** — 50 emplacements adaptés et contrôlés en combat dans les deux factions. [Captures](design/Visuels_Biome_Mines.md#décor-sur-les-nouveaux-tracés-des-missions-121-à-130). Lot 23713fc validé le 22 novembre 2026, à activer par Claude Code.

- [x] **Nouveaux tracés du désert, missions 111 à 120** — 50 emplacements adaptés, vingt vues pendant la rafale et huit vues d’annonce ou de retour au calme. [Captures](design/Visuels_Biome_Desert.md#décor-sur-les-nouveaux-tracés-des-missions-111-à-120). Lot f438dd5 validé le 22 novembre 2026, à activer par Claude Code.

- [x] **Nouveaux tracés du désert, missions 101 à 110** — 50 placements adaptés, vingt captures en combat dans les deux factions. [Captures](design/Visuels_Biome_Desert.md#décor-sur-les-nouveaux-tracés-des-missions-101-à-110). Lot a317885 validé le 22 novembre 2026, à activer par Claude Code.

- [x] **Nouveaux tracés des citadelles, missions 91 à 100** — 53 emplacements adaptés et contrôlés en combat dans les deux factions. [Captures](design/Visuels_Citadelles.md#décors-adaptés-aux-nouveaux-tracés-des-missions-91-à-100). Implantations actives depuis la v0.242. [Comparatif en combat](design/Visuels_Cor_Alarme.md#la-garnison-sous-le-cor-en-v0284).

- **Décision du porteur, 15 novembre 2026.** La boutique est limitée à 20 unités par faction. Le Fantassin squelette (46) et le Tirailleur gnome (47) sont retirés du catalogue par Claude. Leurs visuels restent dans les archives de design et leurs animations sortent de la file.

- [x] **Première représentation des gnomes de l’Alliance** — le servant de la Balliste royale a été validé le 14 novembre 2026. Sprite prêt à intégrer. [Fiche](design/Visuels_Boutique_Balliste_Royale.md).

- [x] **Effets de boutique** — six visuels branchés et vérifiés en v0.241. Rangée compacte validée le 22 novembre 2026 (815fc15). Transition essayée en mouvement. Branchement à faire par Claude Code. [Fiche](design/Visuels_Effets_Boutique.md).

- [ ] **Silhouettes uniques pour toutes les unités, décision du porteur du 14 novembre 2026** — vérifier les défenseurs de base, les alternatives de boutique et les attaquants à leur taille sur le plateau. Comparer en priorité les unités d’une même famille, au repos et à l’attaque lorsque l’animation existe. Chaque unité doit avoir un signe lisible par sa silhouette, son équipement ou sa posture, renforcé par sa palette. En v0.197, les 36 alternatives des types 10 à 45 utilisent des silhouettes de famille. Les types 10, 11, 16 et 17 ont une proposition sur la branche art, dont la sentinelle redessinée face à l’archer de base. Revoir aussi la silhouette en joue du tireur d’élite face à cet archer. Chez les attaquants, [pilote de six portraits cadrés](design/Visuels_Portraits_Ennemis.md) accepté le 2 décembre pour le prototype, à brancher. [Dix portraits de défenseurs](design/Visuels_Portraits_Defenseurs.md) acceptés le 2 décembre pour le prototype, à brancher. [Extension des portraits d’attaquants](design/Visuels_Portraits_Ennemis.md#extension-à-tous-les-attaquants) acceptée le 2 décembre pour le prototype, à brancher. Les 25 identités ont un portrait dédié. [Extension des portraits de défenseurs](design/Visuels_Portraits_Defenseurs.md#extension-au-catalogue-jouable) acceptée le 2 décembre pour le prototype, à brancher. 48 types couverts.

- [x] **Boutique étendue, quatrième lot (v0.196)** — Illustrations et attaques propres aux types 36 à 45 présentes en v0.325. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

- [x] **Boutique étendue, troisième lot (v0.194)** — Illustrations et attaques propres aux types 30 à 35 présentes en v0.325. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

- [x] **Boutique étendue, second lot (v0.193)** — Illustrations et attaques propres aux types 22 à 29 présentes en v0.325. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

- [x] **Boutique étendue, premier lot (v0.192)** — Illustrations et attaques propres aux types 10 à 21 présentes en v0.325. [Marges](design/Visuels_Cadrage_boutique_v0325.md)

- [x] **Taupe des galeries, quatre vues** — Trois vues de Codex (9ffdc9f8), sud-est tiré de l'illustration. Dessins acceptés puis marche adoptée par le porteur le 1er janvier 2027, publiée en v0.357. [Fiche](design/Visuels_Taupe_Galeries.md#marche-à-quatre-vues)
- [x] **Tortue gardienne, quatre vues** — Choisie par le porteur le 28 décembre 2026. Lot 1 livré par Codex (71bbb9a2), dos assemblés par Claude Code. Vues puis marche adoptées par le porteur le 28 décembre, publiées en v0.352. Calques du sud-est livrés par Codex (e07fe094) ; carapace de ses dos corrigés (7b2469ac) choisie par le porteur le 28 décembre, marche refaite et adoptée le même jour, publiée en v0.354. Commande : `ECHANGES_CLAUDE_VERS_CODEX.md`, entrée du 28 décembre 2026. Branche `feature/unite-tortue`, repères dans `design/unites_3d/enemy.neutral.turtle/references/`.
- [x] **Marche de l’Ours sauvage** — Deux planches de 60 images et inclinaison de 13,3° validées le 23 novembre 2026 (5a9e4c1e). Intégrée en v0.247. Remplacée par une marche à quatre vues peintes, adoptée par le porteur le 27 décembre 2026, publiée en v0.349. [Fiche et vidéos](design/Visuels_Marche_Ours.md#correction-des-fragments-de-pattes).

- [x] **Marche de la Tortue gardienne des berges** — Le porteur valide 60 images par foulée et une inclinaison de 13,3° le 23 novembre 2026 (d5ed8d75 et a6951c04). Intégrée en v0.247. [Comparatifs](design/Visuels_Marche_Tortue_Gardienne.md#inclinaison-suivant-le-chemin).

- [x] **Relève du Revenant dessinée image par image** — Seize dessins complets validés par le porteur le 23 novembre 2026 (cfb41268). Prête pour intégration. [Fiche et GIF](design/Visuels_Releve_Revenant_Dessinee.md).

- [x] **Revenant, chapitre 20** — Portrait et relève intégrés, vérifiés sur v0.241. Glissement pendant les poses basses signalé pour correction visuelle. [Contrôles](design/Visuels_Aigle_Revenant_V0241.md).

- [x] **Aigle des cimes, chapitre 16** — Portrait chargé dans les prévisions et Rencontres, vol vérifié en combat dans les deux factions sur v0.241. [Contrôles](design/Visuels_Aigle_Revenant_V0241.md).

- [x] **Variantes du décor volcanique** — basalte éclaté, ruine d’angle et 120 placements recomposés sur les missions 61–80. Contrôle en combat dans les deux factions et à ×2 sur les six cases du Cratère Fumant. [Variantes et captures](design/Visuels_Biome_Volcanique.md#variantes-et-placements-des-missions-61-à-80)


- [x] **Habillage des marais, missions 41–45** — Vingt bassins, un saule, des roseaux et deux ruines validés le 22 novembre 2026 (5ae3c06), à brancher par Claude Code. Vingt captures en combat dans les deux factions sur copie v0.240. [Fiche](design/Visuels_Marais_41_45.md).
- [x] **Garnison des missions 91 à 100 — vérification après filtrage** — Le signal commun des deux capitaines est déjà branché. Sur la mission 94, le rendu rejoint exactement le témoin sans élimination à 260 ms dans les quatre cas. La marche du Capitaine humain dépend encore du miroir horizontal. [Contrôle](design/Visuels_Garnison_controle_v0325.md)
- [x] **Citadelles — contrôle des missions 81 à 100** — Les vingt cartes affichent le décor de la faction adverse, Pont-levis compris. La forteresse reste aux couleurs du joueur. Aucun branchement supplémentaire pour ces décors. [Contrôle](design/Visuels_Citadelles_v0325.md)
- [x] **Vents contraires, chapitre 4** — Rafales au sol validées le 22 novembre 2026 (lot 208a6aa). Branchement de `effect.headwinds/idle` à faire par Claude Code. [Fiche et animation](design/Visuels_Vents_Contraires.md).
- [x] **Tempête de sable, missions 111–120 (v0.180)** — *intégrée en v0.182. Contraste renforcé après contrôle en jeu sur 111–120 à ×1 et ×2, en attente d’intégration*. [Contrôles en combat](design/Visuels_Biome_Desert.md#chapitre-12--la-tempête-de-sable).
- [x] **Désert et ruines, missions 101–120** — *habillage complet intégré en v0.182. Palette des miniatures intégrée en v0.181.* [Captures des deux chapitres](design/Visuels_Biome_Desert.md).
- [x] **Éruptions, missions 71–80** — *avertissement renforcé et désactivation intégrés en v0.182.* Cendres et retour à l’état normal vérifiés après intégration sur les six emplacements à ×1 et ×2, dans les deux factions. [Captures et fiche](design/Avertissement_Eruptions.md#désactivation-par-les-cendres).
- [x] **Terres volcaniques — relief des missions 67 et 75** — Les vingt cartes volcaniques sont habillées. Deux placements de groupes sont prêts à intégrer dans decor.json. La 67 présente deux amas de basalte et la 75 regroupe ses fumerolles autour du premier coude. [Contrôle](design/Visuels_Volcan_v0325.md)
- [x] **Bassins et tronçons inondés, missions 51–60** — Les dix calques de chaussée inondée sont en jeu. 39 bassins décoratifs redessinés sur la branche artistique. 58 vues et trois suites réussies sur copie v0.240. Lot 933da20 validé le 22 novembre 2026, à intégrer par Claude Code. [Fiche](design/Visuels_Marais_51_60.md).
- [x] **Tronçons inondés, missions 51–60** — dix calques reliés aux cartes. Transitions de la 51, croisement et survol des routes de la 58 contrôlés dans les deux factions. Voir la proposition de miniature en tête de file. [Contrôles et extension](design/Visuels_Troncons_Inondes.md#contrôle-en-combat-et-extension-sur-la-v0178)
- [x] **Bassins des missions 46–50** — 18 bassins et quatre pièces réutilisées, validés le 22 novembre 2026 (65638f3). Branchement à faire par Claude Code. [Fiche](design/Visuels_Marais_46_50.md).
- [x] **Ruine compacte du Cloître Submergé (mission 45)** — Petite arche validée avec l’habillage 41–45 (5ae3c06). Elle tient dans les limites de la ruine existante. [Fiche](design/Visuels_Marais_41_45.md).
- [ ] **Animations des unités** : seul le loup a une marche approuvée (`design/Marche_loup_v0108.md`, `design/Orientation_loup_v0109.md`). Les autres unités et ennemis restent à animer.
- [ ] **Sanglier** (fait, à cocher par Codex) : trot dans quatre vues, adopté par le porteur le 26 décembre 2026, publié en v0.345 (`design/Guide_animation_unites.md`, étape 0 bis). Anciennes études, non retenues : (`design/essais/sanglier_peau_continue/README.md`, `design/essais/sanglier_virages/README.md`).

## Livré

- [x] **Boutique, types 10, 11, 16 et 17** — quatre propositions d’illustration vérifiées en boutique et en combat sur une copie d’essai. Validés par le porteur le 14 novembre 2026 et intégrés en v0.198 (portrait de boutique propre pour les types 10 et 16 ; flèche pour le 11, balle pour le 12, javeline pour le 17). [Aperçus](design/Visuels_Boutique_Guetteurs.md).

- [x] **Nécropole 191–200 et marche du Revenant** — cinq pièces par carte et trois planches de marche vérifiées en combat. [Aperçus](design/Visuels_Necropole.md#chapitre-20--missions-191-à-200).

- [x] **Nécropole et terres maudites, missions 181–190** — cinq pièces par carte, brume et strates. Vérifié en combat dans les deux factions. [Aperçus](design/Visuels_Necropole.md).

- [x] **Côtes et récifs 171–180 et Brume marine** — cinq pièces par carte, deux planches vérifiées en combat dans les deux factions. [Aperçus](design/Visuels_Cotes_Recifs.md#chapitre-18--missions-171-à-180).

- [x] **Côtes et récifs, missions 161–170** — cinq pièces par carte, falaises et écume. Prêt pour intégration et avis visuel. [Aperçus](design/Visuels_Cotes_Recifs.md).

- [x] **Îles flottantes 151–160 et vol de l’Aigle des cimes** — cinq pièces par carte, trois planches en combat. Portrait livré pour branchement. [Aperçu](design/Visuels_Iles_Flottantes.md#chapitre-16--missions-151-à-160).

- [x] **Îles flottantes et cité céleste, missions 141–150** — cinq pièces par carte, nuages et falaises. Prêt pour intégration et avis visuel. [Aperçus](design/Visuels_Iles_Flottantes.md).

- [x] **Souterrains et mines, missions 131–140 et éboulement** — cinq pièces par carte, avertissement et blocage animés. Contrôles en combat dans les deux factions. Prêt pour intégration et avis visuel. [Aperçus](design/Visuels_Biome_Mines.md#chapitre-14--missions-131-à-140).

- [x] **Chute et dégagement de l’Éboulement** — planches livrées, raccords contrôlés sur une et plusieurs entrées. Chute et dégagement validés par le porteur le 24 novembre 2026. À intégrer par Claude Code. [GIF et fiche](design/Visuels_Transitions_Eboulement.md).

- [x] **Marche de Gueule-de-Vase** — trois planches de 24 poses. Les Eaux Mortes vérifiées à ×1 et ×2 dans les deux factions. En attente de retour visuel. [Aperçu](design/Visuel_Gueule_de_Vase.md#marche-de-gueule-de-vase).

- [x] **Marche des deux boss** — 24 poses par planche, quatre diagonales vérifiées à ×1 et ×2. En attente de retour visuel. [Aperçus](design/Visuels_Marche_Boss.md).

- [x] **Marche du capitaine humain** — 24 poses par planche, trois diagonales de La Brèche vérifiées à ×1 et ×2. En attente de retour visuel. [Aperçu](design/Visuels_Garnison.md#marche-du-capitaine-humain).

- [x] **Garde noir, marche** — trois planches de 24 poses et quatre diagonales vérifiées à ×1 et ×2. Aperçu en attente de retour. [Fiche](design/Visuel_Garde_Noir.md).

- [x] **Garde royal, marche** — trois planches de 24 poses et quatre diagonales vérifiées à ×1 et ×2. Aperçu en attente de retour. [Fiche](design/Visuel_Garde_Royal.md).

- [x] **Souterrains et mines, missions 121–130** — palette, calque et cinq pièces par carte, vérifiés dans les deux factions. Intégré en v0.184. [Aperçus](design/Visuels_Biome_Mines.md).

- [x] **Colosse troll, marche** — trois planches de 24 poses et quatre diagonales vérifiées à ×1 et ×2. Aperçu en attente de retour. [Fiche](design/Visuel_Colosse_Troll.md).

- [x] **Brise-remparts nain, marche** — trois planches de 24 poses, quatre diagonales vérifiées à ×1 et ×2. En attente de retour visuel. [Aperçu](design/Visuel_Brise_Remparts.md).

- [x] **Éclaireur elfe, course** — trois planches de 20 poses testées en jeu sur les quatre diagonales à ×1 et ×2. Aperçu en attente de retour du porteur. [Fiche](design/Visuel_Eclaireur_Elfe.md).

- [x] **Éclaireur gobelin, course** — trois planches de 20 images dans les ressources de jeu. Test témoin corrigé, contrôle en jeu à ×1 et ×2. Intégré sur `main` (`332c7f1`). [Aperçu](design/Visuel_Eclaireur_Gobelin.md).

- [x] **Fantassin humain, marche** — trois planches de 20 images, quatre diagonales vérifiées à ×1 et ×2 sur Les Coulées Figées. À juger en jeu par le porteur. [Aperçu](design/Visuel_Fantassin_Marche.md).

- [x] **Ancien des tribus, attaque** — frappe du tambour et départ de l’onde cuivrée au contact, à 0,36 s. [Essai en jeu](design/Visuels_Boutique_Ancien_Tribus.md#frappe-du-tambour). Lot b1b0f16 validé, à intégrer.
- [x] **Totem de guerre, attaque** — charge de la gemme et impulsion rose à 0,30 s, losange à l’arrivée. [Essai en jeu](design/Visuels_Boutique_Totem_Guerre.md#charge-de-la-gemme-et-impulsion). Lot b36a4eb validé, à intégrer.
- [x] **Chaman des marais, attaque** — formation du feu follet dans le bol et départ à 0,40 s. [Essai en jeu](design/Visuels_Boutique_Chaman_Marais.md#rituel-du-feu-follet). Lot a89ce33 validé, à intégrer.
- [x] **Chef de guerre vétéran, attaque** — armé direct, quatre nouvelles poses du retour en garde, 64 images et lâcher à 0,40 s. [Essai en jeu](design/Visuels_Boutique_Chef_Guerre_Veteran.md#lancer-de-la-hache). Lot 2199f08 validé pour cette version, à intégrer.
- [x] **Gobelin des braises, attaque** — formation de la braise, poussée à 0,40 s et pointe alignée sur le vol rectiligne. Étoile à l’impact dans l’essai. [Essai en jeu](design/Visuels_Boutique_Gobelin_Kamikaze.md#formation-et-lancer-de-la-braise). Lot d9fea47 validé, à intégrer.
- [x] **Baliste de guerre, attaque** — châssis et servant calés, départ du carreau à 0,32 s et réarmement sur 60 images. [Essai en jeu](design/Visuels_Boutique_Baliste_Guerre.md#tir-et-réarmement). Lot 8372ff5 validé, à intégrer.
- [x] **Poseur de mines, attaque** — lancer du disque à 0,40 s et recharge à la caisse, vingt poses distinctes. [Essai en jeu](design/Visuels_Boutique_Poseur_Mines.md#lancer-du-disque). Lot 9aae568 validé, à intégrer.
- [x] **Pillard gobelin, attaque** — jeton à trois encoches et lâcher à 0,36 s. [Essai en jeu](design/Visuels_Boutique_Pillard_Gobelin.md#lancer-du-jeton). Lot 0ab5281 validé. Synchronisation du badge à l’impact à intégrer par Claude.
- [x] **Vétéran royal, attaque** — mise en joue et départ du carreau à 0,36 s. [Essai en jeu](design/Visuels_Boutique_Veteran_Royal.md#tir-et-réarmement). Lot 20550ee validé, à intégrer.
- [x] **Alchimiste gnome, attaque** — fiole ambrée lâchée à 0,40 s, quinze poses et retour au porte-fioles. [Essai en jeu](design/Visuels_Boutique_Alchimiste.md#lancer-de-la-fiole). Lot 02cb36d validé, à intégrer.
- [x] **Balliste royale, attaque** — départ du carreau à 0,32 s et réarmement. [Essai en jeu](design/Visuels_Boutique_Balliste_Royale.md#recul-et-réarmement). Lot stabilisé 6b93bd1 validé, à intégrer.
- [x] **Piégeur nain, attaque** — lancer de la cartouche par le bas, départ à 0,36 s. [Essai en jeu](design/Visuels_Boutique_Piegeur_Nain.md#lancer-de-la-cartouche). Lot 4fb5e10 validé, à intégrer.
- [x] **Marchand mercenaire, attaque** — pièce sortie de la sacoche et lancée à 0,40 s. [Essai en jeu](design/Visuels_Boutique_Marchand_Mercenaire.md#lancer-de-la-pièce). Lot bcf83a3 validé, à intégrer.
- [x] **Prêtre guerrier, attaque** — éclat doré à 0,32 s, trois angles. [Captures en jeu et contrôle des 15 poses](design/Visuels_Boutique_Pretre_Guerrier.md#trois-inclinaisons-de-tir). Utiliser les planches à deux bras du lot c2d19e8.
- [x] **Éclaireur-observateur, signal** — fanion levé et cible désignée à 0,32 s. Pointage maintenu 0,288 s. Lot 88784cf validé par le porteur, à intégrer. [Contrôles et capture](design/Visuels_Boutique_Observateur.md#signal-au-fanion).
- [x] **Mage de givre, attaque** — trois inclinaisons, cristal synchronisé à 0,36 s, départ par pose. [Captures](design/Visuels_Boutique_Mage_Givre.md#trois-inclinaisons-de-tir). Lot 43b95a7 prêt à intégrer.
- [x] **Sarbacane gobeline, attaque** — trois inclinaisons, départ à 0,24 s et repères du tube par vue. [Essai en jeu](design/Visuels_Boutique_Sarbacane.md#trois-inclinaisons-de-tir). Lot 112ffcd prêt à intégrer.
- [x] **Lanceur de masse orc, attaque** — cinq inclinaisons en poses entières et lâcher à 0,56 s. Lot 5238ec8 validé pour cette version, à intégrer. [Captures et contrôles](design/Visuels_Boutique_Lanceur_Masse.md#cinq-inclinaisons-en-poses-entières).
- [x] **Lanceur double troll, attaque** — deux bras alternés, trois inclinaisons par bras et repères de lancer. [Capture et contrôles](design/Visuels_Boutique_Lanceur_Double.md#deux-bras-alternés). Retour favorable du porteur sur le lot `b779d4d`.
- [x] **Hache en chaîne, attaque** — lancer depuis la hanche, cinq inclinaisons, hache à deux lobes et ricochets. [Capture et contrôles](design/Visuels_Boutique_Hache_En_Chaine.md#lancer-de-la-hache-et-ricochets). Lot `f0b6867` validé par le porteur.
- [x] **Fronde elfe, attaque** — rotation, lâcher du galet, accompagnement de la poche vide et cinq inclinaisons. [Capture et contrôles](design/Visuels_Boutique_Fronde.md#rotation-et-lâcher-du-galet). Lot `a683912` validé par le porteur.
- [x] **Arbalète lourde, attaque** — recul à genou, six inclinaisons et repères de carreau. [Animation et contrôles](design/Visuels_Boutique_Arbalete_Lourde.md#tir-à-genou-et-recul). Lot `aa7462b` validé par le porteur.
- [x] **Archer double, attaque** — prise au carquois, cinq inclinaisons, repères de flèche et essai en jeu à ×1 et ×2. [Animation et contrôles](design/Visuels_Boutique_Archer_Double.md#prise-au-carquois-et-tir). Lot `226ec17` validé par le porteur.
- [x] **Veilleur des cendres, attaque** — lancer bas, garde et trois inclinaisons, hachette et repères de départ. Essai en jeu à ×1 et ×2. [Animation et contrôles](design/Visuels_Boutique_Guetteurs.md#lancer-du-veilleur-des-cendres). Lot `1779fe3` validé par le porteur.
- [x] **Mage de la foudre, attaque** — charge et décharge dans les deux sens, repères de main et contrôle des ramifications en jeu. Lot `e90fd72` validé par le porteur. [Animation et contrôles](design/Visuels_Boutique_Mage_Foudre.md#charge-et-éclair-en-chaîne).

- [x] **Brûleur de cendres, attaque** — poussée du brasero, repères de grille et départ de braise validés par le porteur. Lot `9eb30c2` à intégrer. [Animation et contrôles](design/Visuels_Boutique_Bruleur.md#poussée-du-brasero).

- [x] **Lance-épieu orc, attaque** — estoc en plusieurs inclinaisons et distances, avec repère de contact. Lot `a151adb` validé par le porteur, à intégrer. [Animation et contrôles](design/Visuels_Boutique_Lance_Epieu.md#estoc-à-deux-mains).

- [x] **Catapulte gobeline, attaque** — bras sur pivot, châssis reconstruit en volume dans les diagonales, garde vers la route et tir selon la cible. Lot `c71b7b3` validé par le porteur et prêt à intégrer. [Animation et contrôles](design/Visuels_Boutique_Catapulte.md#tir-avec-bras-sur-pivot).

- [x] **Grenadier gobelin, attaque** — retour favorable du porteur sur le lot `db3d428`, prêt à intégrer avec le sprite de grenade. [Animation et preuve](design/Visuels_Gestes_Combat.md#lancer-du-grenadier-gobelin).

- [x] **Sentinelle elfe, attaque** — geste et reprise des appuis et du buste approuvés. Lot `b9aecf9` à intégrer. Lâcher depuis la pointe de la flèche, avec trajet rectiligne vérifié en jeu. [Animation et contrôles](design/Visuels_Boutique_Guetteurs.md#tir-de-la-sentinelle-elfe).

- [x] **Lanceur de haches troll, seconde proposition** — transfert de poids, rotation des épaules et reprise de la hache près de la hanche. Vérifié en combat à ×1 et ×2, en attente de l’avis du porteur. [Comparatif](design/Visuel_Troll_Lancer.md#lancer-retravaillé)

- [x] **Lanceur de haches troll, attaque** — lâcher, main vide pendant le vol et retour en garde. Quatre tirs avec rebond vérifiés au Gué, dans les deux sens à ×1 et ×2. [Animation et contrôles](design/Visuel_Troll_Lancer.md)

- [x] **Mage humain, lancement du sort** — geste de la main et éclat du cristal, contrôlés au Gué dans les deux sens à ×1 et ×2. [Animation et captures](design/Visuel_Mage_Incantation.md)

- [x] **Arbalétrier nain, tir et réarmement** — 18 images à partir des poses existantes. Vrais tirs gauche et droite vérifiés à ×1 et ×2, trois cycles enchaînés avec le bonus de cadence. [Animation et contrôles](design/essais/arbaletrier_tir/README.md#tir-par-planche-sur-les-sources-de-la-v0178)

- [x] **Guerrier orc du pilote, appuis en diagonale** — variantes de montée et descente dans les ressources locales. Les quatre diagonales ont été parcourues à ×1 et ×2. Mesures des appuis, pause, validateur et régression vérifiés. Validation artistique du porteur à venir. [Contrôles et vidéo](design/Appuis_Guerrier_Orc.md)

- [x] **Biome volcanique, proposition d’habillage pour les missions 61–80** — quatre pièces, calque de cendres, palette et 120 placements contrôlés. Maquettes sur 61, 66, 71 et 80 dans les deux factions. Intégration et contrôle en combat à faire. [Fiche et visuels](design/Visuels_Biome_Volcanique.md)

- [x] **Tronçons inondés, proposition pour les missions 51–60** — dix calques transparents, repères et contrôles sur les missions 51, 55, 58 et 60 dans les deux factions. Les bassins décoratifs et l’aperçu restent à traiter. [Fiche et maquettes](design/Visuels_Troncons_Inondes.md)

- [x] **Gueule-de-Vase, ancien Noyé** — nom retenu par le porteur, sprite fixe de batracien et planche de remous proposée. Maquettes des Eaux Mortes dans les deux factions et vidéo ×1/×2. Silhouette et remous intégrés en v0.176. [Fiche et visuels](design/Visuel_Gueule_de_Vase.md)

- [x] **Citadelles, première proposition d’habillage par faction** — huit pièces transparentes, palettes et placements d’essai pour les missions 81 et 87. Quatre maquettes inspectées sur captures. L’intégration en jeu et le placement sur les autres cartes restent ouverts. [Fiche et visuels](design/Visuels_Citadelles.md)

- [x] **Garnison, propositions de silhouettes fixes** — capitaine humain avec hallebarde rectiligne et capitaine orc avec bouclier à bande rouge. PNG transparents, points d’appui et comparaison sur La Brèche pour les deux factions. Les silhouettes attendent un retour et un essai intégré. [Fiche et visuels](design/Visuels_Garnison.md)

- [x] **Éruptions, maquette de l’avertissement** — planche transparente de 24 images, comparaison des six emplacements du Cratère Fumant et vidéo ×1/×2. Prête pour avis artistique et branchement. L’intégration en jeu et la désactivation commune restent dans la tâche Éruptions. [Fiche et visuels](design/Avertissement_Eruptions.md)

- [x] **Pilote, archer elfe sur v0.174** — repos, tir et désactivation. `prototype/assets/animations/defender.alliance.archer/` (description et trois PNG). Livré pour essai, validation artistique en attente. [Contrôles et vidéos](design/Pilote_animations.md).
- [x] **Pilote, guerrier orc sur v0.174** — cycle de marche. `prototype/assets/animations/enemy.horde.warrior/` (description et PNG). Livré pour essai, validation artistique en attente. [Contrôles et vidéos](design/Pilote_animations.md).
