# XP gagnée dans le bilan de campagne

Maquette contrôlée sur la v0.322 et acceptée provisoirement par le porteur le 12 décembre 2026. Branchement à venir.

![Comparatif des gains d’XP dans le bilan](essais/xp_bilan_v0322/Bilan_experience.png)

[Voir le bilan complet quand un point est débloqué](essais/xp_bilan_v0322/Point_debloque.png)

Le pictogramme d’XP du lot 5B précède le gain de la mission. Le total de la faction et la distance jusqu’au prochain point sont présentés à côté. Quand un point est à placer, le bouton d’accès aux talents porte déjà l’invitation. Une mission rejouée affiche un gain nul et garde son indication. Le message de sauvegarde en attente garde sa place.

## Pour l’intégration

Sur l’onglet Essentiel d’une mission de campagne terminée, afficher les repères uniquement si le résultat est enregistré. Poser les cadres de 22 px de haut à l’emplacement de la note actuelle, avec 8 px d’écart. Employer xp_16.png à 16 px dans le cadre du gain, et lire le gain confirmé, le total et les points dans les données du bilan. Garder l’infobulle de progression et les boutons existants. Le parcours hors campagne et le bilan provisoire gardent leur note actuelle.

## Contrôles de l’atelier

Douze paires de captures en Godot sur la première mission, dans les deux factions. L’atelier couvre une première victoire, un point débloqué, le plafond de talents, une mission rejouée, une défaite et un enregistrement en attente. La paire en attente est identique dans chaque faction. Les différences restent dans la ligne de progression. Le rapport et le profil sont identiques avant et après le rendu. Les deux suites ciblées du bilan passent sur le jeu actuel (1 055 contrôles Godot et 17 contrôles Python).
