# Cadrage des quatre extensions de la boutique

Les types 10 à 45 disposent de leur illustration, de leur attaque et d’un délai de départ en v0.325. Sur 2422 poses, le bord le plus opaque atteint seulement 4 sur 255. Aucun recadrage nécessaire.

Le contrôle Godot porte sur chaque cellule des variantes attack du type concerné. La planche affiche à taille de jeu la première pose qui atteint la marge la plus faible. Les nombres donnent le type, la marge en pixels de texture puis le numéro de pose dans la variante. Les deux valeurs orange viennent de pixels quasi transparents au bord inférieur. La Catapulte atteint 4 sur 255 sur ses 24 poses descendantes et le Lanceur de masse 1 sur 255 sur la pose 14 des variantes montante à 12° et descendante à 36°.

![Marges](essais/cadrage_v0325/Marges.png)

Les tests shop_art et animation_library passent 201 et 270 contrôles. Cette mesure ne valide ni le mouvement, ni l’arrivée des projectiles, ni les effets en combat. Le filtrage reste hétérogène, notamment entre les types 11 et 13.

| Type | Identifiant | Poses examinées | Variante la plus proche du bord | Marge |
|---|---|---:|---|---:|
| 10 | defender.alliance.sentinel | 69 | attack | 15 |
| 11 | defender.alliance.marksman | 154 | attack_up24 | 5 |
| 12 | defender.alliance.arquebusier | 12 | attack | 5 |
| 13 | defender.alliance.bombard | 20 | attack | 10 |
| 14 | defender.alliance.pikeman | 60 | attack | 13 |
| 15 | defender.alliance.pyromancer | 60 | attack | 17 |
| 16 | defender.horde.watcher | 63 | attack | 10 |
| 17 | defender.horde.javelin | 60 | attack | 20 |
| 18 | defender.horde.shardthrower | 80 | attack_up12 | 17 |
| 19 | defender.horde.catapult | 72 | attack_down | 0 |
| 20 | defender.horde.spearman | 140 | attack_far | 11 |
| 21 | defender.horde.cinderburner | 60 | attack | 17 |
| 22 | defender.alliance.lightning | 60 | attack | 14 |
| 23 | defender.alliance.doublearcher | 120 | attack_up12 | 4 |
| 24 | defender.alliance.heavycrossbow | 168 | attack | 14 |
| 25 | defender.alliance.sling | 105 | attack | 10 |
| 26 | defender.horde.chainaxe | 120 | attack | 5 |
| 27 | defender.horde.doublethrower | 138 | attack | 15 |
| 28 | defender.horde.maceman | 130 | attack_up12 | 0 |
| 29 | defender.horde.blowgun | 42 | attack_down | 8 |
| 30 | defender.alliance.frostmage | 54 | attack | 10 |
| 31 | defender.alliance.observer | 28 | attack | 10 |
| 32 | defender.alliance.priest | 60 | attack | 14 |
| 33 | defender.horde.swampshaman | 33 | attack | 17 |
| 34 | defender.horde.wartotem | 24 | attack | 21 |
| 35 | defender.horde.elder | 22 | attack | 17 |
| 36 | defender.alliance.mercenary | 22 | attack | 15 |
| 37 | defender.alliance.trapper | 22 | attack | 15 |
| 38 | defender.alliance.ballista | 36 | attack | 7 |
| 39 | defender.alliance.alchemist | 48 | attack | 12 |
| 40 | defender.alliance.veteran | 48 | attack | 9 |
| 41 | defender.horde.pillager | 48 | attack | 4 |
| 42 | defender.horde.minelayer | 60 | attack | 6 |
| 43 | defender.horde.warballista | 60 | attack | 5 |
| 44 | defender.horde.kamikaze | 60 | attack | 1 |
| 45 | defender.horde.warveteran | 64 | attack | 6 |
