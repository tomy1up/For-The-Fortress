# Pertes et soins de la forteresse dans le bilan des vagues

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. La colonne « PV forteresse » affiche les pertes en corail avec un signe moins et les soins en vert avec un signe plus. La même échelle est utilisée sur toutes les vagues du bilan. Deux pertes identiques donnent deux traits de même longueur, même si les PV maximum de la forteresse ont changé entre les vagues.

![Comparatif du bilan des vagues à taille de jeu](essais/bilan_pv_v0294/Bilan_PV_avant_apres.png)

[Voir l’écran de bilan complet](essais/bilan_pv_v0294/Bilan_PV_en_jeu.png)

## Pour le branchement

Dans `_populate_run_summary`, reprendre les PV perdus issus de `RunReport.wave_losses`. Quand le relevé contient `damage_taken`, réutiliser le calcul des soins de l’infobulle, soit `hp_after - hp_before + damage_taken` borné à zéro. Un soin obtenu entre les vagues figure déjà dans les PV de départ de la vague suivante. Pour un relevé ancien sans la mesure brute, conserver son traitement existant de l’écart de PV.

Calculer la borne haute une fois pour la grille, en prenant le plus grand mouvement individuel observé parmi pertes et soins, avec un minimum technique de 1. Un trait entier vaut cette borne. La légende et la valeur de l’échelle sont accessibles au survol de l’en-tête. Les traits font 76 × 4 px à x = 31 du début de la cellule, avec une largeur visible minimale de 2 px si la valeur est positive. Au soin, le nombre et le trait vert se placent sous le nombre et le trait de perte. Une vague jouée sans mouvement garde son zéro. Une vague sans relevé garde le tiret et le libellé d’état existants.

## Contrôle

Huit scénarios, 64 relevés et 16 captures à taille de jeu dans les deux factions. Les victoires et défaites proviennent de simulations. Les cas sans perte et avec soins simultanés utilisent des PV de contrôle pour rendre tous les états visibles. Les écarts d’image sont confinés à la colonne PV. La navigation jusqu’à la dernière vague jouée et le retour à la défense finale gardent les relevés, le rapport et les infobulles identiques. Les suites de référence de sélection, de bilan essentiel et de rapport totalisent 507 contrôles réussis. [Mesures](essais/bilan_pv_v0294/Mesures.json)
