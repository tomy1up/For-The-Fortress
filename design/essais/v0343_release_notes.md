# Prototype v0.343 — La progression ne se perd plus quand Windows est lent

**Sauvegarde, dans les deux factions**
- Le jeu fait déchiffrer la progression par Windows au démarrage. Si Windows répondait trop lentement, le jeu croyait la sauvegarde abîmée et reprenait une copie plus ancienne : les derniers gains pouvaient être perdus.
- Désormais, le jeu attend plus longtemps et essaie deux fois. Sans réponse, il n'écrit rien et affiche : « Sauvegarde intacte, mais Windows n’a pas répondu à temps. Fermez puis relancez le jeu. »
- Si le fichier est vraiment abîmé, la copie de secours est reprise comme avant, et le fichier abîmé est gardé à part.
- Les sauvegardes existantes restent lisibles : leur format ne change pas.

**Aucune règle ni valeur de jeu ne change.**

Correction demandée par le porteur le 25 décembre 2026. Fiche : `design/Sauvegarde_Windows_sans_reponse.md`.

## Contrôles

- **Sauvegarde** : 25 contrôles dédiés (lecture lente, fichier occupé, fichier abîmé, écriture sans réponse), sans aucun fichier remplacé à tort.
- **Défauts volontaires** : 7 sur 7 détectés.
- **Régression complète** : 215 suites sur 215, 2 201 240 contrôles Godot, 17 tests Python.
- **Paquet** : 1 050 cas réussis sur 1 050, dont la protection de la sauvegarde dans les deux factions ; 1 247 sources conformes au projet. Face à la v0.342, deux captures sur 1 049 changent ailleurs que sur le numéro de version, de quelques pixels de fumée animée.
- **Pas relancé** : la régression visuelle des 255 écrans, car l'affichage ne change pas. Le nouveau message a été regardé dans l'écran de campagne.

## Limites

- Dans le pire cas, le jeu peut rester figé une trentaine de secondes au démarrage avant d'afficher le message.
- Le jeu bloqué demande d'être relancé : il n'y a pas de bouton pour réessayer depuis le menu. Le bilan de mission garde le sien.
- La lenteur de Windows est simulée dans les tests ; elle n'a pas été provoquée en surchargeant réellement un PC. La perte n'a jamais été signalée en jeu.
