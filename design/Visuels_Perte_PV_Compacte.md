# Bulle de perte de PV raccourcie

Maquette du 1er décembre 2026 sur la v0.291. La bulle au-dessus de la forteresse donne la perte réelle de PV. Quand un seul ennemi passe, elle affiche « −1 PV ». Quand plusieurs arrivent ensemble, elle indique aussi leur nombre, par exemple « −3 PV · 2 passés ». L’écu fendu et le contour renforcé du coup fatal restent visibles.

![Une arrivée simple et deux arrivées fatales à taille de jeu](essais/perte_pv_compacte_v0291/Alerte_perte_PV_avant_apres.png)

[Mission 122 en plein écran](essais/perte_pv_compacte_v0291/Mission_122_taille_native.png)

Dans le dessin de la bulle, former « −N PV » avec breach_feedback.damage. Ajouter « · N passés » uniquement si breach_feedback.count est supérieur à un. Mesurer la longueur avec la police existante et réduire la largeur du cadre en conséquence. La pointe, les couleurs du cadre, la durée de 2,5 s et le modèle d’agrégation suivent la v0.291. La jauge au pied de la forteresse est affichée dans les deux variantes du comparatif pour isoler le changement de la bulle.

Vingt-quatre captures sur les missions 2 et 122, dans les deux factions. Le premier ennemi passe pendant la vague ordinaire. Le scénario de groupe place deux Brutes dans la même vague et laisse le modèle résoudre les arrivées. Les dégâts sont plafonnés aux 3 PV restants. La bulle raccourcie expire au même instant et le rendu est identique après expiration. Les deux suites ciblées totalisent 23 361 contrôles réussis avec la maquette activée. Le porteur a accepté la bulle courte pour le prototype le 1er décembre 2026 (d0a23898). Le branchement reste à faire.
