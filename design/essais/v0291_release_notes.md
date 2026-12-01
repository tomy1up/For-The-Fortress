# Prototype v0.291 — Lisibilité : erreurs, textes inutiles et numéros

**Erreurs corrigées (lot 1)**

- **PV perdus** : le bilan et le rapport comptent les PV vraiment perdus au combat. Avant, un soin de fin de vague les réduisait, parfois jusqu'à un nombre négatif. Les PV rendus sont indiqués au survol de la ligne.
- **Quatre ou cinq recrues** : la consigne ne passe plus sous les boutons.
- **Détail d'un bonus** et **bilan essentiel à plusieurs entrées** : les textes ne se touchent plus.
- **« % »** ne passe plus seul à la ligne dans les bonus.

**Textes retirés (lot 2)**

- **Une seule place par information en mission** : la vague dans l'en-tête et sur le bouton, le temps sur le bouton, l'effectif dans la prévision, l'effectif par entrée dans les pastilles et sur le plateau.
- **Panneau de gauche** : la forteresse, l'or, les ennemis restants et les boutons. Les arrivées, y compris par entrée, sont dans « Chiffres du combat ».
- **Aides** (consigne de trois lignes, « Survolez un ennemi… », « Survolez les groupes… ») : à la première vague d'une partie seulement.
- **Annonces de vague** : une ligne, le titre seul, plus le nom du boss pour la dernière. Le bandeau, plus bas, ne recouvre plus les étiquettes d'entrée.
- **Textes de développement** retirés de tous les écrans : « Prototype… », « Réglage d'essai », « Barème d'essai », « à confirmer », « échantillon », « simulées », « Nouvel essai », « Mode infini à venir »…
- **Boutique** : le prix et le choix se lisent sur les boutons. **Miniature** : plus de légende, sauf les zones inondées.

**Numéros E1 à E6 (lot 3)**

- Retirés des fiches, des aperçus, du détail des bonus et du bilan, remplacés par le nom et le niveau.
- **Touches 1 à 6 gardées** : leur numéro s'affiche 2,5 s au bas de chaque case après une touche, et jamais pour qui joue à la souris.

**Aucune règle ni valeur ne change.**

Fiche : `design/Lisibilite_v0291.md`.

## Contrôles

- Régression complète : 175 suites sur 175, 633 536 contrôles Godot, 17 tests Python. Nouveau test `test_readability_v291.gd` (249 020 contrôles) : pertes exactes vague par vague et au bilan, rapports anciens et nouveaux rejouables, aucun texte qui en touche un autre ou passe sous un bouton (accueil, campagne et boutique non mesurés), aucun texte de développement ni numéro d'emplacement à l'écran ou en infobulle, une seule place pour la vague, le temps et l'effectif, numéros après une touche 1 à 6 seulement, annonces hors des étiquettes d'entrée des 200 cartes. 32 défauts introduits exprès, tous détectés. 26 anciens tests suivent les nouveaux textes.
- **Combat inchangé** : 134 parties (1 290 vagues, Normal et Héroïque, deux factions) rejouées avec les mêmes graines dans la v0.290 et la v0.291 donnent exactement le même journal, le même or, les mêmes PV et le même rapport, hors le nouveau champ `damage_taken`.
- Paquet Windows vérifié : 1 050 cas et 834 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Le plateau est identique à la v0.290 sur les 360 captures de combat ; les panneaux changent sur 996 captures sur 1 049. Huit captures du paquet regardées.
- Comparaison visuelle sur le jeu exporté : 249 captures changées sur 251 (les panneaux), renouvelées après contrôle du plateau, puis 251 sur 251 au recontrôle.
- 88 écrans et états rendus, une quarantaine regardés (mission, bonus, bilans, accueil, campagne, boutique, ennemis, détail héroïque), deux factions.
- Aucun essai en jeu par le porteur à ce stade.
