# Prototype v0.304 — Bilan : résultat de chaque vague et message d'export

- **Résultat de chaque vague** : dans l'onglet Vagues du bilan, la colonne « Résultat » montre une coche (vague terminée), une croix (défaite), un point d'interrogation (vague sans relevé) ou un tiret (vague non jouée), dans une réserve de 18 px. La forme distingue les quatre états sans les couleurs. Le libellé s'affiche au survol et reste le nom accessible. La ligne reste cliquable.
- **Message d'export du rapport** : le panneau du bilan gagne 26 px vers le bas. Le message passe sous le bouton d'export, dans le pied commun aux quatre onglets : « Rapport enregistré » en vert, « Export impossible » ou « Ouverture impossible » en corail. Le chemin du dossier ou le détail de l'erreur s'affiche au survol. Les quatre boutons restent à leur place.

**Aucune règle ni valeur de jeu ne change** ; le rapport exporté est identique.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`286261e8`, `5352226a`), branchement demandé le 6 décembre. Fiche : `design/Bilan_resultats_export_v0304.md`.

## Contrôles

- Régression complète : 188 suites sur 188, 1 517 805 contrôles Godot, 17 tests Python. Nouveau test `test_summary_v304.gd` (1 019 contrôles), qui écrit tels quels les couleurs, tailles et messages des maquettes pour qu'une valeur modifiée par erreur soit vue.
  - **Résultat de chaque vague** : les trois scénarios de l'atelier de Codex (victoire, défaite à la deuxième vague, relevé incomplet) dans les deux factions, plus un bilan rouvert après le retrait d'un relevé. Pour chaque ligne : pictogramme de 18 px au début de la cellule, bon état, libellé gardé mais transparent, libellé au survol et comme nom accessible, ligne grisée seulement sans relevé. Un vrai clic de souris sur le pictogramme sélectionne la ligne ; sur une ligne grisée, il ne change rien. Il vérifie aussi le retour depuis la défense finale, la sélection au clavier, le repère du boss resté à part, et que partie et rapport restent inchangés.
  - **Message d'export** : panneau de 972 × 686, quatre boutons à leur place, message à gauche 6 px sous le bouton d'export, dans le panneau, sur les quatre onglets, sans rien de l'onglet dessous, et légende des dégâts à plus de 50 px. Il vérifie l'état initial, l'export refusé (dossier occupé par un fichier), l'export réussi (deux fichiers écrits, `rapport.json` identique au rapport en mémoire), l'ouverture du dossier réussie (message inchangé) ou refusée (« Ouverture impossible », chemin au survol), un nouvel essai sans message, un export par un vrai clic depuis un bilan de défaite, et la disparition des anciens longs messages. Les exports vont dans un dossier d'essai, et l'ouverture du dossier est simulée : rien ne s'ouvre à l'écran.
- **Défauts introduits exprès** : 36, tous détectés. Exemples : couleurs échangées, réserve de 20 px, pictogramme qui capte le clic ou ignore la souris, infobulle ou nom accessible absent, libellé visible, masqué ou effacé, repère figé à la réouverture, décalé ou hors de la ligne, panneau non agrandi, écart de 4 px, message à droite, boutons déplacés, ancien long message, mauvaise couleur, chemin ou détail absent, ouverture ratée silencieuse, message gardé au nouvel essai. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt. Un premier passage a montré que la mise à jour du message au redimensionnement du bouton ne servait à rien : le bouton a déjà sa hauteur définitive à sa création. Elle a été retirée.
- **Comparaison aux images de Codex** : ses scénarios sont rejoués avec le jeu branché, dans les deux factions. Pour le résultat : 6 bilans et 60 lignes. Pour le message : 3 états sur 4 onglets. Les 192 zones comparées (pictogrammes, cellules, message, pied du panneau) sont identiques au pixel près à ses images « après ».
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.303 et en v0.304.
- **Paquet Windows vérifié** : 1 050 cas, tous terminés sans erreur, et 1 206 contrôles de sources, sur un bureau caché, sans fenêtre sur l'écran du porteur. Aucun nouveau fichier n'est à déclarer. Sur 1 049 captures, 550 changent :
  - 491 seulement par le numéro de version affiché ;
  - 54 bilans, uniquement dans la colonne « Résultat » et le pied du panneau :
    - 17 onglets Vagues ;
    - 23 autres onglets après un export, où l'ancien message disparaît ;
    - 14 autres onglets sans export, où seul le bas du panneau descend ;
  - 5 par une variation d'animation sans lien avec ce lot (poussière aux pieds d'ennemis, roi de la Horde touché ; 4 à 51 px), comme dans les versions précédentes.
- **Comparaison visuelle sur le jeu exporté** : 251 captures sur 251 identiques aux références ; aucune référence renouvelée.
- **Captures du paquet regardées** : onglet Vagues d'une défaite, Essentiel de la Horde et Talents de l'Alliance après export. Planches avant/après dans `design/essais/bilan_v0304/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
