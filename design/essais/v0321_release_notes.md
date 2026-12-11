# Prototype v0.321 — Bandeau du boss, compte à rebours de l'annonce, décompte suspendu et partenaires de synergie

- **Bandeau du boss** : les PV s'écrivent « 124 / 600 PV », précédés d'un cœur. La perte de la forteresse devient « Forteresse −20 PV si le boss passe », précédée d'une tour. Un badge « Défaite » s'affiche à droite seulement si l'arrivée du boss serait fatale.
- **Compte à rebours de l'annonce** : le titre dit « VAGUE 2 / 10 » ou « VAGUE FINALE ». Les secondes restantes s'affichent à part, dans un cartouche à droite, qui disparaît au départ de la vague.
- **Décompte suspendu** : dans la fenêtre de spécialisation et dans les bonus acquis, un repère indique que la vague suivante est en pause. Il donne les secondes restantes et la condition de reprise (« Reprise à la fermeture », « Reprise en fermant les bonus »).
- **Partenaires de synergie** : quand le défenseur sélectionné est lié à d'autres défenseurs, la ligne sous le plateau montre leurs portraits. Le cadre est doré pour la proximité, bleu pour la spécialisation, et doré avec un filet bleu pour les deux. Le partenaire à recruter reste écrit à la suite.

**Aucune règle ni valeur de jeu ne change.** Les quatre repères lisent la partie sans la modifier.

Maquettes de Codex acceptées pour le prototype par le porteur le 4 décembre 2026 (`d56b1ee3`, `8e5290e7`, `18f6bda1`, `23b43e68`). Elles n'avaient pas été branchées avec l'écran de mission ; elles le sont dans cette version. Fiche : `design/Reperes_v0321.md`.

## Contrôles

- Régression complète : 206 suites sur 206, 2 091 859 contrôles Godot, 17 tests Python.
- **Nouveau test `test_mission_cues_v321.gd`** (18 260 contrôles) : il reprend telles quelles les valeurs des quatre maquettes, dans les deux factions.
  - **Bandeau du boss** : les 200 missions en Normal et en Héroïque (valeur la plus large : 98 px). Cinq missions (1, 26, 71, 145, 197) avec plusieurs PV restants et plusieurs états de la forteresse, arrivée fatale ou non. Valeurs géantes construites pour la réduction jusqu'à 11 px.
  - **Compte à rebours** : missions 1 et 197, vitesses 1 et 10, vagues 2 à 10, six temps restants, puis l'annonce au départ.
  - **Décompte suspendu** : spécialisation, liste des bonus, « Fermer » dans l'en-tête, détail d'un bonus, dernière seconde, choix obligatoire et avant la première vague.
  - **Synergies** : les cas de la maquette, puis 72 tirages au hasard sur six missions.
- **Suites adaptées** : `test_boss_status.gd` (172), `test_hp_v303.gd` (4 521), `test_countdown_notice.gd` (66), `test_readability_v291.gd` (289 575), `test_mission_marks_v312.gd` (10 051), `test_synergy_slots_v290.gd` (7 934), `test_synergy_feedback.gd` (123). `verify_windows_export.py` attend le nouveau titre et le cartouche.
- **Défauts introduits exprès** : 90. Le premier passage en a détecté 85. Le centrage de « Défaite » n'était pas contrôlé : il l'est maintenant, et ce défaut est détecté. Les quatre autres ne peuvent rien changer en partie :
  - la pause du délai découle déjà des fenêtres ouvertes ;
  - pendant le choix obligatoire, le délai ne court pas ;
  - le délai n'est jamais négatif entre deux vagues d'une mission lancée ;
  - rien n'est ajouté aux fenêtres après le repère, qui reste au premier plan.
- **Comparaison aux maquettes** : les quatre ateliers de Codex, rejoués avec le jeu branché dans les deux factions, donnent 55 images sur 60 identiques au pixel près à ses maquettes rejouées sur la v0.320.
  - Les quatre images « avant » du bandeau du boss diffèrent d'un niveau de couleur sur 2 à 12 pixels de bord du cœur et de la tour, à cause des icônes importées. Avec les icônes de l'atelier, elles sont identiques.
  - La vague lancée de la mission 197 ne diffère que dans le bandeau du boss, qui suit maintenant sa maquette.
- **Paquet Windows** : 1 050 cas sans erreur, 1 219 contrôles de sources. Sur 1 049 captures comparées à la v0.320 :
  - 469 sont identiques ;
  - 523 ne changent que par le numéro de version ;
  - 47 montrent les portraits des partenaires sous le plateau, dont 2 avec le nouveau bandeau du boss ;
  - 4 autres montrent le nouveau bandeau du boss ;
  - 4 montrent le cartouche des secondes ;
  - 2 ne diffèrent que par une image d'animation d'un ennemi ou du souverain. C'est aussi le cas de 2 des 47 captures des synergies. Ces quatre captures variaient déjà entre la v0.319 et la v0.320.
- **Régression visuelle du combat sur le jeu exporté** : 251 captures. 99 changent, sans rien ailleurs que les nouveaux repères : 71 par les portraits des partenaires, 10 par le bandeau du boss, 18 par les deux. Leurs références (119 images, 47 scénarios) sont mises à jour, puis confirmées par une nouvelle passe complète : 251 captures, aucun écart. Les trois premières passes ont ouvert des fenêtres du jeu sur l'écran du porteur, faute d'avoir été lancées sur le bureau caché. Depuis cette version, `visual_regression.py` s'y relance seule (`--visible` pour l'écran). La passe finale n'a ouvert aucune fenêtre.

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Les libellés, couleurs et tailles sont ceux des maquettes ; ils restent des habillages de prototype à confirmer.
- « Survolez pour les détails » n'est plus écrit quand les portraits s'affichent ; l'infobulle des synergies reste au survol de la ligne.
- Le repère de pause écrit « 1 s restante » au singulier ; la maquette n'avait que des cas au pluriel.
