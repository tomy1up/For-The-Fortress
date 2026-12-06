# Bilan : résultat de chaque vague et message d'export (v0.304)

**Statut.** Le porteur a accepté pour le prototype, le 5 décembre 2026, deux maquettes de Codex (branche `art/codex`) :
- **Résultat de chaque vague** : commit `286261e8`, fiche `Visuels_Resultats_Vagues_Bilan.md` ;
- **Message d'export du rapport** : commit `5352226a`, fiche `Visuels_Etat_Export_Rapport.md`.

Branchement demandé le 6 décembre 2026 (« go, on enchaîne avec la suite »), comme prévu dans la passation.

**Rendu seulement.** Aucune règle ni valeur de jeu ne change. Le rapport exporté (`rapport.md`, `rapport.json`) est identique.

## Résultat de chaque vague (onglet Vagues)

La colonne « Résultat » montre un pictogramme de 18 × 18 px au début de la cellule. La forme seule distingue les quatre états, même sans les couleurs :

| État | Pictogramme |
|---|---|
| Terminée | coche verte |
| Défaite | croix corail |
| Non relevée | point d'interrogation ambré |
| Non jouée | tiret gris |

- **États inchangés.** Une vague sans relevé, jusqu'à la vague finale comprise, est « Non relevée ». Les suivantes sont « Non jouées ».
- **Libellé conservé.** Le libellé reste écrit dans la cellule, mais transparent. Le survol du pictogramme l'affiche en toutes lettres, et il reste le nom accessible du pictogramme. Le reste de la ligne garde l'infobulle détaillée de la vague.
- **Ligne cliquable.** Un clic sur le pictogramme sélectionne la ligne, comme avant. Les lignes grisées montrent aussi leur libellé au survol.
- **Repère du boss** inchangé, dans la première colonne.

![Onglet Vagues d'une défaite à la deuxième vague, avant et après](essais/bilan_v0304/Resultats.png)

## Message d'export du rapport (pied commun aux quatre onglets)

- **Mise en page.** Le panneau du bilan gagne 26 px vers le bas. Les quatre boutons restent à leur place.
- **Message court**, à gauche, 6 px sous le bouton d'export :
  - « Rapport enregistré » en vert après un export réussi ;
  - « Export impossible » en corail en cas d'échec ;
  - « Ouverture impossible » en corail si le dossier du rapport ne s'ouvre pas.
- **Survol.** Il donne le chemin du dossier ou le détail de l'erreur.
- **Bouton.** Après un export réussi, il devient « Ouvrir le dossier du rapport », comme avant.
- **Messages remplacés.** Les longs messages de la v0.298, écrits au-dessus des boutons, disparaissent (« Rapport enregistré sur ce PC : rapport.md et rapport.json. », « Export impossible. Survolez ce message pour lire le détail. », « Ouverture impossible. Survolez ce message pour lire le chemin du dossier. »).

![Pied du bilan après un export réussi, avant et après](essais/bilan_v0304/Export.png)

## Code

- **`summary_marks.gd`** : classe `WaveResult`, avec le dessin de l'atelier de Codex repris tel quel. On y trouve aussi les constantes du pied : 26 px d'agrandissement, 6 px d'écart, les trois messages et leurs deux couleurs.
- **`main.gd`** :
  - un repère par ligne de l'onglet Vagues, mis à jour avec le libellé ;
  - le message placé sous le bouton d'export ;
  - `_show_report_status` pour le texte, l'infobulle et la couleur.
- **Remplacements pour les tests** : le dossier des rapports (`report_base`) et l'ouverture du dossier (`report_opener`). Le jeu garde `user://rapports` et l'Explorateur de Windows. Les tests passent un dossier d'essai et une ouverture simulée : aucun dossier ne s'ouvre pendant les vérifications.

## Écarts avec la maquette

- **Hauteur des boutons.** Ils mesurent 31 px, imposés par la taille minimale de leur police. Le message se place à 6 px sous le bas réel du bouton d'export, à y = 659 dans le panneau, comme dans l'atelier de Codex.
- **Zone de survol du message.** Elle est réduite à la largeur du bouton d'export (240 px) au lieu de toute la largeur du panneau. Le survol des trois autres boutons ne montre donc plus le chemin du rapport. Rendu identique.
- **Infobulle du résultat.** Elle est portée par le pictogramme. Le reste de la cellule, désormais vide, garde l'infobulle détaillée de la vague, comme le reste de la ligne.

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

## Limites

- Aucun essai en jeu par le porteur à ce stade. Vérifié en 1280 × 800 seulement.
- Le nom accessible est contrôlé par sa propriété (`accessibility_name`), pas avec un lecteur d'écran.
- Les tests n'ouvrent pas réellement le dossier dans l'Explorateur : ils simulent une ouverture réussie ou refusée.
