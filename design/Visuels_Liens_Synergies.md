# Liens de synergie sur le plateau

Proposition du 30 novembre 2026, essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (67d1aaf2), à brancher.

![Liens actifs et prévus, avant-après à taille de jeu](essais/liens_synergies_v0275/Synergies_avant_apres.png)

[Vue complète de l’aperçu de spécialisation](essais/liens_synergies_v0275/Synergie_specialisation_vue_complete.png)

## Dessin essayé

Dans `_draw_synergy_links()`, conserver les emplacements des extrémités, le décalage vertical de 4 px pour les spécialisations et les couleurs actuelles (or #E1BB70 pour la proximité active, bleu #8CBDE0 pour la spécialisation active, cyan #8BD5E6 pour la prévision).

| Élément | Réglage |
| --- | --- |
| Lien actif | Trait continu de 2 px en couleur pleine sur un trait sombre de 5 px (#122021). |
| Lien prévu | Deux traits de même largeur, tirets de 8 px tous les 14 px. Arrêter le dernier tiret à l’extrémité. |
| Losange médian | 14 × 12 px. Remplissage de la couleur du lien et bordure sombre pour un lien actif. Remplissage sombre et bordure de la couleur du lien pour une prévision. Bordure de 1,5 px. |
| Extrémité côté partenaire | Disque sombre de rayon 7 px et cercle de rayon 5,5 px dans la couleur du lien, trait de 1,5 px. |

Le dessin est antialiasé et suit l’ordre d’affichage actuel des unités, de la portée et des liens. La maquette ne demande aucune texture supplémentaire.

## Contrôles

Douze captures avant-après au Gué, pour les deux factions et trois cas (lien actif de proximité entre E1 et E2, aperçu d’achat entre ces mêmes emplacements, aperçu de spécialisation entre E1 et E6). Le partenaire, le type de lien, les textes, les défenseurs et l’or concordent avant et après. Les suites ciblées des synergies passent avec 123 contrôles du retour visuel et 1 162 contrôles des aperçus. La maquette a été essayée sur une copie locale.

## Cases où recruter un partenaire

Maquette du 1er décembre 2026 sur copie v0.287. En préparation, sélectionner un défenseur fait apparaître un maillon cyan au centre des cases libres assez proches pour compléter une synergie de proximité. Une synergie déjà formée se lit sur son lien plein. Au survol d’une recrue, le trait pointillé montre son futur lien avec un partenaire présent. La ligne courte donne le type de partenaire à recruter. L’infobulle conserve les règles, les conditions de spécialisation et les bonus.

![Comparatif des maillons à taille de jeu](essais/synergies_cases_v0287/Cases_et_liens.png)

[Alliance en plein écran](essais/synergies_cases_v0287/Alliance_preparation.png) · [Horde en plein écran](essais/synergies_cases_v0287/Horde_preparation.png)

Calculer les familles de proximité dont le défenseur sélectionné attend encore un partenaire, à partir de `synergy_partners`. Afficher le repère uniquement lorsque les achats sont ouverts et que le plateau présente la portée réelle de la sélection. Retenir les emplacements vides à 5 cases de distance ou moins selon la mesure du modèle. La maquette indique la compatibilité de l’emplacement. Le prix, les limites de recrutement et les erreurs d’achat restent indiqués au moment du choix d’une recrue. Les branches de spécialisation gardent leurs propres liens.

Tracer le repère juste après le losange de la case, sous les volumes. Il associe deux cercles de rayon 4 px à fond sombre #122021 avec un filet cyan #8BD5E6 de 1,2 px. Leurs centres sont décalés de (−3,5, +1) et (+3,5, −1) px par rapport au centre de la case. Les repères s’effacent pendant les aperçus et le combat.

Seize captures au Gué dans les deux factions couvrent le partenaire manquant, l’aperçu d’achat, les deux liens formés et le combat. La comparaison vérifie que les pixels du repère changent seulement au centre de la case éligible. Les liens, les unités et l’or concordent entre les deux rendus. Les deux suites ciblées totalisent 1 285 contrôles réussis avec la maquette désactivée. Le porteur a accepté le repère pour le prototype le 1er décembre 2026 (62a48555). Le maillon est intégré en v0.290 (7325287b).

## Case compatible en partie masquée

Maquette du 1er décembre 2026 sur la v0.291. Au Jardin des îles (145), le défenseur au premier plan masque presque le maillon cyan de la case libre. Le liseré utilise les bords du même losange, au sol, pour rendre le contour visible même quand le centre est masqué. Le maillon reste centré. La sélection conserve son contour doré.

![La case libre derrière le défenseur dans les deux factions](essais/maillon_liseres_v0291/Case_compatible_derriere_un_defenseur.png)

[Mission 145 en plein écran](essais/maillon_liseres_v0291/Mission_145_taille_native.png)

Dans la boucle des cases de `_draw`, tracer le contour fermé du losange des emplacements renvoyés par `open_synergy_slots()`. Un trait sombre de 4 px (#122021) soutient le trait cyan de 2 px (#8BD5E6), tous deux antialiasés. Dessiner ensuite le maillon. L’ensemble reste sous les volumes. Le liseré suit le maillon quand la sélection change, pendant les aperçus et en combat.

Seize captures des missions 145 et 2 dans les deux factions. En mission 145, la part visible du repère passe de 147 à 641 pixels modifiés côté Alliance et de 112 à 570 côté Horde, mesurés par comparaison à un rendu témoin sans repère. Le liseré apparaît uniquement sur les cases compatibles. Les captures de combat avec et sans maquette sont identiques. Les suites ciblées de synergies et de profondeur donnent 7 934 et 17 130 contrôles réussis, avec le contour expérimental désactivé. Le porteur a accepté le liseré pour le prototype le 1er décembre 2026 (3d0ff098). Le branchement reste à faire.
