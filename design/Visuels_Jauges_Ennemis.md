# Jauges des ennemis ordinaires indemnes

Maquette du 1er décembre 2026 sur la v0.291. Les barres des ennemis ordinaires à pleine vie sont moins lumineuses au milieu d’un groupe. Dès que la barre indique des dégâts, elle retrouve son vert habituel. Le survol garde le doré, y compris à pleine vie. Les champions, les ennemis protégés par un bouclier et les profils spéciaux gardent leur teinte actuelle.

![Ennemis indemnes, blessés et survolés à taille de jeu](essais/jauges_ennemis_v0291/Jauges_combat_avant_apres.png)

[Mission 2 en plein écran](essais/jauges_ennemis_v0291/Mission_2_taille_native.png)

Dans _draw_enemy_actor, partir du ratio des PV affichés après synchronisation de l’impact. Utiliser #6C825B à ratio plein pour les profils de base 0 à 5, hors ennemi inspecté, champion ou ennemi doté d’un bouclier. Le vert ordinaire #A1BA75 et le doré d’inspection #EDCC80 restent les autres choix de remplissage. Garder la largeur de 24 px, la hauteur de 4 px et l’ancrage actuel, la profondeur et le flash de dégâts à l’impact.

Vingt-quatre captures en combat dans les missions 2, 77 et 145, dans les deux factions. Les captures comparent des groupes indemnes, une blessure due à un tir du défenseur et le survol. La comparaison au pixel vérifie que le seul changement de couleur se trouve dans les barres admissibles. Les trois suites ciblées totalisent 260 contrôles réussis avec la maquette activée. Le porteur a accepté les barres atténuées pour le prototype le 1er décembre 2026 (96a0b974). Le branchement reste à faire.
