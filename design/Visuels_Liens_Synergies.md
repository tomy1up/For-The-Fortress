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
