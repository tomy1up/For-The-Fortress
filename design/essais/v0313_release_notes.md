# Prototype v0.313 — Détail d'une offre de bonus : pictogrammes, lignes par défenseur, prix, PV et or de combat

- **Pictogrammes** : dans le détail d'une offre, la bande de pictogrammes de sa carte (effets, conditions, contreparties) suit le titre.
- **Une ligne par défenseur** : chaque défenseur concerné a sa ligne, avec son portrait, son nom et ses valeurs avant → après ; la nouvelle valeur est verte si elle l'avantage, corail sinon (un intervalle de tir plus court est un avantage).
- **Prix des prochains achats** : les offres qui changent les prix les montrent en deux colonnes, recrutement et améliorations, avec un portrait par recrue ; « Achats déjà payés inchangés. » à droite du titre de la zone.
- **PV de la forteresse** : deux jauges sur la même échelle, l'état actuel et celui après le choix.
- **Or de combat** : Trésor de guerre et Fortune royale montrent la réserve, le versement et le solde après le choix ; Fortune royale ajoute les prix.

**Aucune règle ni valeur de jeu ne change.** Hors maquette (habillage de prototype à confirmer) : les sept défenseurs au nom long (Pyromancien humain, Lanceur de javeline troll…) l'écrivent sur deux lignes.

Maquettes de Codex acceptées pour le prototype par le porteur le 5 décembre 2026 (`e7e3fd30`, `d6132c0b`, `6abb1d1b`, `c4c22ce5`, `1d671b4d`), branchement demandé le 7 décembre. Les autres maquettes acceptées du détail des offres suivront. Fiche : `design/Offres_fiche_detail_v0313.md`.

## Contrôles

- Régression complète : 197 suites sur 197, 1 966 433 contrôles Godot, 17 tests Python. Nouveau test `test_offer_sheet_v313.gd` (38 799 contrôles), qui écrit tels quels les couleurs, tailles, places et textes des cinq maquettes, dans les deux factions.
  - **Toutes les offres** : les 75 bonus dans chaque faction, sans défenseur, avec trois défenseurs de niveau 1 et avec six défenseurs de niveaux 1 à 4, à 2 et 12 PV de forteresse : présentation attendue (texte seul, lignes, prix, or, jauges), titre de la zone, rappel des achats, texte de l'aperçu gardé et caché, chaque ligne relue contre le texte (mêmes valeurs, même ordre), vert ou corail selon le sens favorable (intervalle plus court en vert), valeurs dans leur case, « Niveau » en tête, hauteur de la fiche, souris laissée au défilement ; l'aperçu ne change rien à la partie.
  - **Pictogrammes** : la bande de chacune des 75 offres, mêmes pictogrammes que sa carte, 20 px après le titre, dans la fiche, cachée au retour (focus rendu à la carte) et sur les bonus acquis.
  - **Noms** : les 50 défenseurs dans leur cadre : 43 sur une ligne, 7 sur deux lignes, jamais sur les valeurs.
  - **Prix** : les six offres de prix avec chaque unité de boutique de la faction et l'unité héroïque (cinq recrues) ; prix appliqués après le choix égaux à ceux de la fiche ; cas fabriqués d'un prix inchangé (encre neutre) et d'une colonne qui ne fait que monter.
  - **Or** : Trésor de guerre et Fortune royale avec 0, 85, 1 234 567 et 999 999 999 or ; solde après le choix égal à celui du cartouche.
  - **PV** : les offres qui changent les PV ou le maximum, à 1, 2, 12 et 20 PV, sans défenseur et avec deux ; PV après le choix égaux à ceux des jauges ; texte de plusieurs lignes sous les jauges.
  - **Fiche gardée, refaite, retirée** : gardée tant que rien ne change, refaite quand les PV changent ou après une relance (l'ancienne retirée et libérée), retirée sur les bonus acquis ; la molette au-dessus d'une ligne fait défiler la zone.
  - `test_pictures_v292.gd` lit désormais les portraits dans les lignes de la fiche.
- **Texte de l'aperçu inchangé** : 750 cas (75 offres, deux factions, cinq défenses) donnent le même texte en v0.312 et en v0.313.
- **Défauts introduits exprès** : 169. 167 sont détectés. Exemples : bande à 18 px du titre ou au niveau du titre, titre « Or », rappel en 15 px, lignes de 60 px, fonds non alternés, portrait 44 × 44, nom de 160 px ou sans retour à la ligne, six valeurs par rangée, flèche sans espaces doubles, vert et corail inversés, intervalle plus long en vert, « Niveau » en dernier ; colonnes au pas de 497 px, prix au pas de 36 px, pictogrammes des colonnes échangés, « Spécialité », prix inchangé en corail, hausses de prix ignorées, recrues sans portrait ; cartouche de 34 px, versement égal au nouveau solde, « = » au lieu de « → » ; jauges de 63 px, échelle du maximum d'après, perte de PV en vert, « 10/20 PV » ; fiche jamais construite, texte gardé sous la fiche, ancienne fiche laissée ou jamais libérée, fiche gardée sur un bonus acquis, rappel sur toutes les offres, bande de la première offre ou sur les bonus acquis, défenseurs de l'aperçu précédent gardés ; tout élément de la fiche qui capterait la souris.
  - Un premier passage en a laissé huit sans effet sur le test. Six n'étaient pas isolés par les cas d'essai : le test a été renforcé (paragraphe de deux lignes, prix inchangé dans une colonne qui change, colonne qui ne fait que monter, largeur de la nouvelle valeur, « Niveau » en tête, fiches d'offre retirées sur les bonus acquis) et les six sont détectés.
  - Les deux derniers n'ont aucun effet observable : arrondir la largeur du titre au pixel supérieur ne change rien (le moteur mesure des largeurs entières), et poser la police du nom avant ou après sa taille donne le même cadre.
  - L'outil de mutation applique désormais la règle de la régression : une erreur de script compte comme une détection. Un témoin sans défaut passe avec le même nombre de contrôles que le dépôt.
- **Comparaison aux images de Codex** : ses cinq ateliers rejoués avec le jeu branché, dans les deux factions, avec les mêmes contrôles (150, 76, 70, 8 et 48). Sur 50 images, 36 sont identiques au pixel près à ses maquettes rejouées sur la v0.312 (seul le numéro de version change). Les 14 autres réunissent deux maquettes, zone du titre identique :
  - 8 détails à pictogrammes montrent les lignes par défenseur au lieu du texte ;
  - Fortune royale (2) montre le cartouche de l'or au lieu de l'en-tête « +150 or » de la maquette des prix, comme dans la maquette de l'or ;
  - Pari risqué et Forteresse blindée (4) montrent les jauges, puis les lignes par défenseur.
- **Combat inchangé** : 134 parties rejouées (1 290 vagues) donnent la même empreinte en v0.312 et en v0.313.
- **Paquet Windows vérifié** : 1 050 cas sans erreur et 1 213 contrôles de sources (un de plus : `offer_sheet.gd`), sur bureau caché. Sur 1 049 captures, 562 changent : 556 par le seul numéro de version, 2 par le détail de l'offre (Armes affûtées dans les deux factions : pictogramme à côté du titre, une ligne par défenseur), 4 par des variations d'animation déjà connues (poussière aux pieds, souverain touché). Aucune capture du paquet ne montre les prix, l'or ou les jauges : ils sont comparés aux images de Codex par ses ateliers rejoués (ci-dessus).
- **Comparaison visuelle sur le jeu exporté** : 251 captures de combat comparées aux références, toutes inchangées.
- **Captures regardées** : les 50 images rejouées, avec la bande des pictogrammes visible, et les deux défenses aux noms longs. Dans le paquet, les deux détails d'Armes affûtées et les quatre petits écarts d'animation ont été regardés. Planches dans `design/essais/offres_v0313/`.
- Aucun essai en jeu par le porteur à ce stade ; vérifié en 1280 × 800 seulement.
