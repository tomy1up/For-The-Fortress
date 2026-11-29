# Habillage de l’encart Héroïque

Habillage validé pour le prototype par le porteur le 29 novembre 2026 (lot 66db8930). L’encart conserve trois blocs de lecture. Les traits possibles gardent leurs pictogrammes de 22 px et leurs infobulles. Le compteur est présenté sous la grille. Les nouveautés et la récompense éventuelle apparaissent dans un bloc teinté, avec un point par entrée. Le bouton « Voir le détail » suit le contenu.

[Comparaison à taille native](essais/encart_heroique_v0272/Encart_heroique_comparaison.png) · [Capture du parcours](essais/encart_heroique_v0272/Encart_heroique_campagne.png)

## Repères pour l’intégration

- Garder l’origine (616, 204) et la largeur de 200 px de l’encart. Fond #132820, bord #78613d, trait haut de 2 px, angles de 8 px.
- Titre doré #f8cb88 en (628, 219) et laurier validé de 20 px en (792, 219), visible selon la règle existante. Titre des traits en (628, 248) et icônes à partir de (628, 272), six par rangée, pas horizontal de 28 px et vertical de 27 px. Conserver le filtrage actuel.
- À la fin de la dernière rangée, ajouter le séparateur #574d34 de 176 px et le compteur « N/15 bonus héroïques ». Sur l’essai, le séparateur est à 272 + 27 × nombre de rangées + 1 et le compteur 7 px en dessous.
- Faire suivre le compteur d’un bloc #242c22 de 176 px de large avec 8 px de marge latérale. « Nouveautés du chapitre » en #fad28f, corps en #f1ead4. Le bloc s’ajuste au texte renvoyé par le jeu. Garder 12 px entre ce bloc et le bouton de 176 × 30 px, puis 12 px entre le bouton et le pied de l’encart.
- Garder la logique de navigation et la fiche plein écran. Masquer tous les éléments de l’encart hors Héroïque.

## Contrôles en copie v0.272

Neuf captures en jeu, dont trois comparaisons avant-après sur les chapitres 3, 11 et 20. Les changements de pixels restent dans l’encart. L’écran Normal est identique avant et après. Le chapitre 20 terminé présente le laurier approuvé et le Seigneur de guerre débloqué côté Horde. Les 80 combinaisons de mise en page (20 chapitres, deux factions, avec et sans achèvement) tiennent dans la zone prévue, avec un pied d’encart au plus à y = 631. Les suites de l’encart Héroïque et de navigation passent (943 contrôles).
