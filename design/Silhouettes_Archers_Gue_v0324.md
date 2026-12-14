# Contrôle animé des deux archers au Gué

Atelier Godot du 14 décembre 2026 sur la v0.324. Modèle et vue du Gué pilotés en atelier.

La Sentinelle et l’Archer double retrouvent la garde et restent stables quand le combat est suspendu dans l’atelier. Le filtrage c0a282d0 est conservé.

Sentinelle en haut, Archer double en bas. À gauche E2 à ×1, à droite E1 à ×2. Extrait de 75 images à 50 images par seconde, à partir de la première attaque. La boucle ramène au premier tir. Les angles capturés dépendent de la cible, pas de la vitesse.

Essai de pause séparé en gelant le modèle et le temps ambiant à l’image 13. Pour les quatre scènes, les pixels de la zone de 84 × 86 autour du défenseur restent identiques pendant cinq rendus. Le menu de pause et le jeu exporté ne sont pas testés ici.

![Essai au Gué](essais/silhouettes_v0324/Archers_Gue.gif)
