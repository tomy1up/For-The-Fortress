# Repères du bouton de vitesse

Proposition du 30 novembre 2026, essayée sur une copie de la v0.275 (49a1f83b). Validé pour le prototype le 30 novembre 2026 (6231d875), à brancher.

![Comparaison des trois vitesses à taille de jeu](essais/repere_vitesse_v0275/Vitesses_avant_apres.png)

[Vue complète du combat à ×10](essais/repere_vitesse_v0275/Vitesse_debug_vue_complete.png)

## Images et affichage

Les trois PNG transparents de 24 × 24 px sont dans `prototype/assets/ui/combat/speed/`. Le chevron simple de `x1.png` indique la vitesse normale, les deux chevrons cyan de `x2.png` indiquent l’accélération et l’éclair ambré de `x10.png` signale le mode de débogage temporaire.

Placer l’icône à (13, 8) par rapport à `speed_button`, dans un espace de 24 × 24 px qui ignore la souris. Choisir la texture d’après la valeur de `speed` dans `_update_interface()`. L’opacité proposée pour l’état désactivé est de 42 %. La maquette garde le libellé centré, la mention « debug », l’infobulle et la zone cliquable actuels.

## Contrôles

Seize captures à taille native pour les deux factions. Les quatre cas comparés couvrent ×1 et ×2 en préparation, ×10 en combat et ×10 pendant le décompte de la vague suivante. Le multiplicateur, le libellé, la phase et le temps restant concordent dans les paires. Dans le panneau des commandes, seuls les pixels du pictogramme changent. Les trois suites ciblées totalisent 166 contrôles réussis (vitesse, annonce du décompte et signal de percée). L’état désactivé reste à revoir visuellement au branchement.
