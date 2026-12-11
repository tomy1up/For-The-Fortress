# Annonce et impulsion du Cor d’alarme

Maquette contrôlée sur la v0.321 et acceptée pour le prototype par le porteur le 11 décembre 2026. À intégrer.

![Comparatif du Cor animé et des pictogrammes du lot 5B dans le bandeau](essais/cor_icones_v0321/Cor_annonce_et_impulsion.png)

[Voir l’impulsion et les boucliers sur le plateau de la mission 104](essais/cor_icones_v0321/Mission_104_impulsion.png)

Les deux pictogrammes du lot 5B reprennent le même emplacement que les autres affixes dans le bandeau. Le dessin d’annonce montre une onde claire. Celui de l’impulsion passe au corail et ajoute des traits sonores. Les boucliers et leurs effets sur le plateau gardent leur animation.

## Pour l’intégration

Associer `cor_warning_24.png` à l’annonce et `cor_active_24.png` à l’impulsion dans le bandeau du Cor d’alarme. Les afficher en 24 × 24 px sur l’ancre actuelle, y compris pour un rappel héroïque. À ce stade, la maquette porte sur le bandeau de combat. Les pictogrammes sont chargés comme textures importées dans l’atelier. L’intégration et les listes d’export relèvent de Claude Code.

## Contrôles de l’atelier

Huit paires de captures en Godot sur les missions 91 en Normal et 104 en Héroïque, annonce et impulsion dans les deux factions. Les différences de pixels restent autour de l’icône du bandeau. Le moteur confirme que les boucliers arrivent à l’impulsion et que les données de partie restent identiques. Les 26 images du lot 5B passent le validateur. La suite ciblée des bandeaux passe sur le jeu actuel (5 271 contrôles Godot et 17 contrôles Python).
