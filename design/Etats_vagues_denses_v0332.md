# États des renforts dans les vagues denses (v0.332)

**Statut.** Maquettes `3d3e1d25` et `f3182274` de Codex (16 décembre 2026), intégration demandée par le porteur le 20 décembre 2026 (« Oui, les vagues denses »). Elles remplacent la rangée compacte de la v0.242, que le porteur avait validée le 22 novembre 2026. Dimensions et seuils : réglages de prototype à confirmer.

**Aucune règle ni valeur de jeu ne change.**

## Le problème

Marque, pillage et volatilité s'affichent au-dessus des ennemis. Quand ils se suivent à une vingtaine de pixels, la rangée d'un ennemi recouvrait celle de son voisin, et des états disparaissaient.

## Ce qui change à l'écran

À gauche la v0.331, à droite la v0.332, en agrandissement ×3. Les états sont imposés pour éprouver le cumul.

![Vague serrée, Alliance puis Horde](essais/etats_v0332/Vague_serree.png)

- **Rangée resserrée** : elle se place contre la barre de vie de son ennemi, avec un fond de 10 px de haut au lieu de 16. Trois états occupent 31 px au lieu de 50.
- **Signes simplifiés** : losange rose pour la marque, pièce dorée pour le pillage, éclat orange pour la volatilité. Ce sont ceux de la maquette. Les grands symboles, réduits à cette taille, perdaient leurs détails.
- **Cible isolée** : ses grands cercles ne changent pas. Le passage reste progressif entre 64 et 40 px, avec un fondu entre les grands symboles et les signes.

![Survol, vague serrée puis mission 70](essais/etats_v0332/Survol.png)

- **Survol dans un groupe** : les états de l'ennemi inspecté s'affichent dans un cadre doré de 36 × 14 px, relié à sa barre par le chevron. Seuls les voisins dont la rangée toucherait le cadre s'effacent ; ils reviennent dès la fin du survol.

![Champions à bouclier](essais/etats_v0332/Boucliers.png)

- **Bouclier** : la rangée remonte pour laisser visible la jauge de bouclier, ou l'écu doré des missions au Cor d'alarme. Cas absent de la maquette, ajouté à l'intégration.

## Écarts avec la maquette

- Les signes ont une largeur impaire (9 × 7 px au plus) pour rester centrés, à un pixel près du dessin de Codex.
- L'effacement des voisins suit le recouvrement réel des cadres, comme Codex le recommandait, et non la distance de 32 px de son essai.
- La profondeur ne change pas : chaque rangée suit toujours son ennemi.

## Limites

- Deux ennemis presque superposés au croisement de deux voies peuvent encore se masquer. Le survol les départage.
- Les signes sont petits : à juger en jeu par le porteur, notamment la différence entre le rose et l'orange.
- Aucun essai en jeu par le porteur à ce stade.
