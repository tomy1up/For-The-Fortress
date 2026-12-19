# Décompte suspendu entre deux vagues

Maquette contrôlée sur la v0.295 et acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Le symbole pause, le numéro de vague et les secondes restantes sont visibles dans la fenêtre qui suspend le décompte. Une indication sous le délai explique la reprise.

![Repère de pause dans la spécialisation et les bonus](essais/pause_vague_v0295/Pause_comparatif.png)

[Voir la spécialisation en entier](essais/pause_vague_v0295/Pause_specialisation.png) · [Voir la liste des bonus en entier](essais/pause_vague_v0295/Pause_bonus.png)

## Pour l’intégration

- Afficher le repère uniquement si la phase est `finished`, qu’il reste du temps et que `_countdown_paused()` est vrai. Reprendre le numéro de la prochaine vague et `ceili(countdown_remaining)`. Garder l’annonce de vague masquée pendant la pause, comme actuellement.
- Pour la spécialisation, placer le repère de 174 × 58 px en (207, 12) dans le dialogue. Pour les bonus, utiliser 200 × 58 px en (852, 20) dans le panneau, ou à gauche de Fermer lorsque ce bouton occupe l’en-tête. Le détail d’un bonus garde le repère car revenir à la liste laisse le délai en pause.
- Utiliser le repère de pause à deux traits et un fond `#22382f` bordé de `#628378`. Le repère n’intercepte aucun clic. Le choix de bonus obligatoire et la sélection de l’unité de boutique avant la première vague restent en dehors de ce décompte.

## Contrôles

20 captures et huit repères dans les deux factions. Le temps reste figé pendant la consultation et reprend à la fermeture des bonus ou à la confirmation ou l’annulation de la spécialisation. Aucun repère avant la première vague ou pendant un choix de bonus obligatoire. Les différences de pixels restent dans le cartouche. Les deux suites de référence passent 183 contrôles. Maquette sans modification du jeu.
