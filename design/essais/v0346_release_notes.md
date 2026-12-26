# Prototype v0.346 — Chaque ennemi vaincu laisse sa tombe

**Dans les deux factions : la mort des ennemis change**
- Un ennemi vaincu s'écrase dans un nuage de poussière, et sa pierre tombale surgit à sa place. Elle rebondit, reste un instant bien lisible, puis s'enfonce dans la terre.
- Chacune des 24 unités a sa propre tombe, dessinée par Codex : bandeau et hache du Guerrier orc, tresses rousses du Brise-remparts nain, plumes de l'Aigle, pinces du Crabe.
- La pierre indique le camp : claire et taillée pour l'Alliance, sombre et brute pour la Horde, rocher ou souche pour les créatures.
- Le tout dure 0,8 s de combat. La route est libre ensuite : aucune tombe ne reste devant les ennemis suivants.

**Cas particuliers**
- Le Golem de magma garde son éclatement, car il montre la naissance de ses deux Braises. Les Braises, elles, ont leur tombe.
- Le Revenant ne laisse sa tombe qu'à sa mort définitive, après s'être relevé.
- La tombe d'une Taupe vaincue sous terre sort directement du sol.
- Un boss reste debout jusqu'à ce que le dernier projectile l'atteigne ; il disparaissait avant l'impact.

**Aucune règle ni valeur de jeu ne change.** Un ennemi vaincu ne bloque rien pendant que sa tombe s'affiche.

Idée et choix du porteur, 26 décembre 2026 : une tombe propre à chaque unité, dans l'esprit de *Worms Armageddon* ; Golem (« Garder l'éclatement ») ; les 24 dessins (« Oui, je les adopte »). Dessins de Codex, animation et poussière de Claude Code. Fiche : `design/Tombes_ennemis.md`.

## Contrôles

- **Régression complète**, sur le contenu réuni avec la v0.345 : 218 suites sur 218, 2 203 574 contrôles Godot, 22 tests Python.
- **Défauts volontaires** : 16 sur 16 détectés, témoin sans défaut conforme.
- **Régression visuelle** : 259 écrans comparés. Vingt-quatre changent à cause des tombes, regardés puis renouvelés.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 282 sources conformes au projet. Face à la v0.345, hors numéro de version, 30 captures sur 1 049 changent : 28 montrent une mort d'ennemi, 2 la forteresse touchée, dont l'animation est lue à un instant à peine différent.
- **Regardé en combat** : les 24 tombes, files serrées, boss avec ses gardes, Taupe vaincue au sol et sous terre, dans les deux factions ; Taupe et foule aussi dans le jeu exporté.

## Limites

- Les durées sont un réglage de prototype à confirmer.
- Une seule vue par tombe, la même pour les quatre directions.
- Les six anciens effets de mort remplacés par les tombes restent dans les fichiers, sans être affichés.
