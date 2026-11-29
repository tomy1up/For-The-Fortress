> **Correction du 29 novembre 2026.** Les mesures de l'Héroïque ci-dessous reposaient sur trois graines, soit environ trois observations. Refait sur 30 graines et 20 missions, l'écart entre le joueur avisé et celui qui prend la première carte est de 18,5 points de marge pour la Horde [12,0 ; 25,1] et de 9,4 pour l'Alliance [3,3 ; 16,1] (intervalles à 95 %). La cause indiquée (16 bonus notés sous 20) comparait des notes de niveaux différents. De plus, 24 des 30 compositions sont réellement jouées. Voir la [v0.271](https://github.com/tomy1up/For-The-Fortress/releases/tag/v0.271). Le texte d'origine est conservé.

# Prototype v0.270 — Golem de magma et Braise dessinés ; l'Héroïque mesuré pour un joueur ordinaire

## Ce qui change

- **Golem de magma et Braise** : les silhouettes de Codex, validées par le porteur le 28 novembre 2026, remplacent les silhouettes provisoires teintées. Elles apparaissent au Volcan (missions 71 à 80) et dans les rappels de l'Héroïque. Elles se retournent selon la route ; les portraits de la prévision et de l'éclaireur suivent.
  - La marche du Golem attend l'avis du porteur.
  - L'éclatement du Golem et la course de la Braise restent à dessiner.
- **Mesure de l'Héroïque pour un joueur ordinaire** (aucune règle ne change). Un joueur qui prend toujours la première carte de bonus, comparé au joueur avisé du calibrage, sur les 200 missions et trois tirages :
  - **Horde** : marge moyenne de la meilleure composition 27 % au lieu de 58 %, et 186 parties sur 600 perdues avec les 30 compositions ;
  - **Alliance** : 30 % au lieu de 44 % aux chapitres 1 à 10, et 68 % au lieu de 57 % aux chapitres 11 à 20.
  - **Cause** : 16 bonus ordinaires sont notés sous 20 pour la Horde, aucun pour l'Alliance.
  - **Suite à donner** : décision du porteur.

Fiches : `design/Integration_Golem_Braise_v0270.md`, `design/Heroique_joueur_ordinaire_v0270.md`.

## Contrôles

- Régression complète : 158 suites sur 158, 267 482 contrôles Godot, 17 tests Python. `test_biome_attackers.gd` vérifie que les profils 13 à 15 n'ont plus de teinte provisoire.
- Paquet Windows vérifié : 1 050 cas et 706 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur).
- Captures inspectées, depuis les sources puis le jeu exporté : missions 71 et 74, vague 4, dans les deux factions, de 10 à 24 s. Le Golem se lit nettement et les deux Braises nées à sa mort sont visibles.
- Mesure : 4 800 études sans erreur (`design/essais/equilibre_bonus/v270/`).
