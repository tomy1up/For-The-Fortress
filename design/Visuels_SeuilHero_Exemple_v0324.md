# Boutique · conditions de l’amélioration héroïque

Maquette du 14 décembre 2026 sur la v0.324. Accord de principe du 14 décembre 2026 pour intégration.

![Deux conditions](essais/seuilhero_exemple_v0324/Deux.png)

[Missions restantes](essais/seuilhero_exemple_v0324/Missions.png) · [PO manquantes](essais/seuilhero_exemple_v0324/Solde.png)

## Intégration proposée

Pour les recrues possédées et encore améliorables, reprendre les emplacements des jauges de déblocage. Vérifier difficulty_open pour l’Héroïque. Tant que ce mode est fermé, afficher la progression first_hundred de la faction en Normal sur INFINITE_REQUIREMENT avec heroique_16 et la teinte d9b6ff. Afficher la jauge dorée si le solde de la faction est inférieur au coût de l’amélioration.

Si une seule condition manque, la placer à droite et conserver la mention de possession à gauche. Si les deux manquent, placer les missions à gauche et le solde à droite. Conserver les états habituels pour une amélioration disponible ou acquise, un profil bloqué ou une recrue à débloquer.

## Contrôles

Atelier Godot isolé en 1280 × 800. Profils en mémoire des deux factions pour 0, 80, 99, 100 et 200 missions avec 100 ou 2 000 PO. Vérification du bouton sur les recrues possédées, des 40 recrues et des longueurs de jauges sur 56 captures. Aucun changement dans le jeu.
