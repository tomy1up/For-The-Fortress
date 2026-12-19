# Les chiffres clés du bilan essentiel

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. Les quatre tuiles reprennent les pictogrammes de l’interface. La pile de pièces désigne l’or gagné pendant le combat et la bourse représente les PO de faction. La tuile Forteresse ajoute une jauge sous le chiffre des PV. La répartition par entrée apparaît lorsque la carte comporte plusieurs chemins d’arrivée.

![Avant-après du bilan essentiel](essais/bilan_essentiel_v0294/Essentiel_avant_apres.png)

[Voir la défaite à trois entrées et les PO en attente](essais/bilan_essentiel_v0294/Essentiel_autres_etats.png) · [Voir l’écran de bilan complet](essais/bilan_essentiel_v0294/Essentiel_en_jeu.png)

## Pour le branchement

Dans les tuiles du bilan, centrer les motifs `forteresse_24`, `ennemis_24`, `or_24` et `po_24` dans un cadre de 36 px en (16, 35). Titres et valeurs partent à x = 64. Réserver 16 px de marge au bord droit dans les tuiles de 222 et 296 px, en ajustant la police du titre au besoin. Les montants, états de sauvegarde et boutons suivent le modèle actuel. Le vert clair est réservé au versement de PO positif et confirmé. Un versement de zéro reçoit une teinte neutre.

La jauge de forteresse fait 8 px de haut, à y = 88, avec 16 px de marge de chaque côté. Sa largeur remplie correspond aux PV restants divisés par les PV maximum, dans l’intervalle de 0 à 100 %. Pleine, elle est verte. Partielle, elle est jaune doux, puis ambrée jusqu’au quart de vie. À zéro, le fond reste vide avec un contour corail. Le chiffre exact reste visible. Sur les cartes à plusieurs entrées, la ligne compacte indique chaque numéro et son total. Le survol donne les libellés complets. Sur une carte à entrée unique, le total de la tuile suffit.

## Contrôle

Dix scénarios de jeu dans les deux factions et 20 captures à 1280 × 800. Les cas couvrent la forteresse pleine, partiellement endommagée et détruite, le bilan sans profil, le premier versement, la mission rejouée, l’enregistrement temporairement indisponible sur un profil de test et une vraie défaite à trois entrées. Les changements de pixels sont confinés aux tuiles et à l’ancienne ligne d’entrées qui débordait. La consultation du bilan et des autres onglets conserve le rapport et le profil d’essai. Les suites d’origine du bilan essentiel, des trois entrées et de l’XP totalisent 1 897 contrôles réussis. [Mesures](essais/bilan_essentiel_v0294/Mesures.json)
