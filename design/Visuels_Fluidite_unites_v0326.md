# Fluidité des unités — contrôle des poses tenues

Sur les 233 séquences d’unités déclarées, 41 sont des poses fixes. Sur les 192 autres, 38 attaques et le repos de l’archer elfe contiennent des répétitions consécutives exactes. Aucune des marches analysées ne contient ce type de répétition. Cela ne garantit ni la continuité d’un mouvement ni sa qualité à taille de jeu. Le loup en maillage et les effets ne font pas partie de cette mesure.

## Premier chantier après les contacts du guerrier

Chez le Vétéran de l’Alliance et le Pillard, 48 cases donnent 13 poses successives sur 0,96 seconde. Certaines tiennent cinq rafraîchissements à ×1, soit environ 83 ms. Examiner en priorité les arrêts au milieu du geste et de la reprise. Conserver les pauses intentionnelles de visée ou d’anticipation. Pour les autres, dessiner les poses intermédiaires complètes en conservant la durée, la prise et le moment de l’impact. Ne pas supprimer les cases répétées en raccourcissant le geste.

## Méthode et limites

Lecture des PNG selon les dimensions et colonnes des descriptions. Comparaison des pixels visibles avec alpha prémultiplié, puis contre-vérification des 38 attaques en RGBA brut. Les deux méthodes donnent les mêmes répétitions. Une pose qui revient après un dessin différent compte de nouveau. Au repos de l’archer, la quatrième case est identique à la cinquième et la huitième à la première.

Simulation à 60 Hz réguliers, départ à la première case. À chaque rafraîchissement avant la fin de la durée déclarée, prendre la partie entière de la progression multipliée par le nombre de cases, comme dans animation_library.gd. Compter les poses successives visibles et la plus longue tenue en rafraîchissements. La simulation exclut le temps de rendu, les interruptions en combat et les ralentissements. Les contrôles en jeu restent à réaliser. Pour la marche du Guerrier orc, le jeu progresse en distance, avec une case tous les 1,6 pixels projetés. Le plus grand changement sur walk et walk_down est au raccord entre les cases 16 et 1, à contrôler lors du redessin.

| Unité | Geste | Cases | Poses successives | Vues ×1 | Tenue max ×1 | Vues ×2 | Tenue max ×2 |
|---|---|---:|---:|---:|---:|---:|---:|
| defender.alliance.veteran | attack | 48 | 13 | 13 | 5 | 13 | 3 |
| defender.horde.pillager | attack | 48 | 13 | 13 | 5 | 13 | 3 |
| defender.alliance.alchemist | attack | 48 | 16 | 16 | 5 | 16 | 3 |
| defender.horde.minelayer | attack | 60 | 21 | 21 | 4 | 21 | 2 |
| defender.alliance.mercenary | attack | 22 | 9 | 9 | 8 | 9 | 4 |
| defender.alliance.trapper | attack | 22 | 9 | 9 | 7 | 9 | 4 |
| defender.horde.elder | attack | 22 | 9 | 9 | 9 | 9 | 5 |
| defender.horde.sapper | attack | 12 | 5 | 5 | 6 | 5 | 3 |
| defender.horde.kamikaze | attack | 60 | 27 | 26 | 4 | 19 | 2 |
| defender.horde.swampshaman | attack | 33 | 15 | 15 | 5 | 15 | 3 |
| defender.horde.maceman | attack_up12 | 26 | 12 | 12 | 12 | 12 | 6 |
| defender.horde.maceman | attack_down12 | 26 | 12 | 12 | 12 | 12 | 6 |
| defender.horde.maceman | attack_down24 | 26 | 12 | 12 | 12 | 12 | 6 |
| defender.horde.maceman | attack_down36 | 26 | 12 | 12 | 12 | 12 | 6 |
| defender.alliance.frostmage | attack | 18 | 9 | 9 | 7 | 9 | 3 |
| defender.alliance.frostmage | attack_up | 18 | 9 | 9 | 7 | 9 | 3 |
| defender.alliance.frostmage | attack_down | 18 | 9 | 9 | 7 | 9 | 3 |
| defender.alliance.priest | attack | 20 | 10 | 10 | 7 | 10 | 4 |
| defender.alliance.priest | attack_up | 20 | 10 | 10 | 7 | 10 | 4 |
| defender.alliance.priest | attack_down | 20 | 10 | 10 | 7 | 10 | 4 |
| defender.horde.blowgun | attack | 14 | 7 | 7 | 7 | 7 | 4 |
| defender.horde.blowgun | attack_up | 14 | 7 | 7 | 7 | 7 | 4 |
| defender.horde.blowgun | attack_down | 14 | 7 | 7 | 7 | 7 | 4 |
| defender.horde.maceman | attack | 26 | 13 | 13 | 12 | 13 | 6 |
| defender.alliance.observer | attack | 28 | 18 | 18 | 17 | 17 | 9 |
| defender.horde.wartotem | attack | 24 | 21 | 21 | 8 | 19 | 4 |
| defender.alliance.crossbow | attack | 18 | 16 | 16 | 8 | 16 | 4 |
| defender.alliance.heavycrossbow | attack | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.heavycrossbow | attack_up12 | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.heavycrossbow | attack_down12 | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.heavycrossbow | attack_down36 | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.heavycrossbow | attack_up24 | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.heavycrossbow | attack_down24 | 28 | 25 | 25 | 7 | 25 | 4 |
| defender.alliance.marksman | attack | 22 | 21 | 21 | 4 | 19 | 2 |
| defender.alliance.sentinel | attack | 23 | 22 | 22 | 5 | 22 | 2 |
| defender.alliance.sentinel | attack_up12 | 23 | 22 | 22 | 5 | 22 | 2 |
| defender.alliance.sentinel | attack_down12 | 23 | 22 | 22 | 5 | 22 | 2 |
| defender.alliance.ballista | attack | 36 | 35 | 35 | 3 | 29 | 1 |
