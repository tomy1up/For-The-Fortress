# Composition des dégâts dans le bilan des défenseurs

Maquette du 3 décembre 2026 sur la v0.294, acceptée pour le prototype par le porteur, à brancher. La longueur totale de la barre indique les PV retirés. À l’intérieur, l’or représente les dégâts directs, le bleu les explosions et rebonds, et le violet les dégâts sur la durée. La colonne « Dont boss » garde le chiffre des PV retirés au boss, déjà compris dans le total.

![Avant-après du tableau des défenseurs](essais/bilan_defenseurs_v0294/Defenseurs_avant_apres.png)

[Voir l’onglet entier à taille de jeu](essais/bilan_defenseurs_v0294/Defenseurs_en_jeu.png)

## Pour le branchement

Dans `_populate_performance`, remplacer le remplissage uniforme de la jauge par les trois composantes de `RunReport.performance` dans cet ordre. Utiliser `direct_hp` en #E6C987, `secondary_hp` en #82C9CA et `curse_hp` en #C5A4EC. La barre d’essai mesure 150 × 9 px. Le plus grand total du bilan conserve la longueur de référence pour toutes les lignes, y compris au défilement. Calculer les limites en pixels à partir des cumuls arrondis. Ce principe conserve la longueur totale et laisse le détail au survol quand une composante est trop petite pour être visible à cette échelle. À zéro, le fond de jauge reste vide.

Afficher la légende sous les explications du tableau quand au moins un défenseur a participé. Les chiffres, les portraits, le statut des unités vendues et les détails de ligne suivent les données existantes. Le tri et l’ordre des lignes suivent le relevé actuel.

## Contrôle

Six scénarios et 14 captures à taille de jeu dans les deux factions. Les deux victoires sont des simulations complètes. Les deux historiques de 60 recrues sont des cas de défilement avec valeurs contrôlées et comprennent des lignes à zéro. Les deux défaites sans défenseur vérifient le rendu de la liste vide. Les 126 barres correspondent aux totaux, et les écarts de pixels sont confinés aux barres et à la légende. Les onglets et les infobulles restent consultables sans mutation du rapport. Les suites de référence de mesures, de rapport et de sélection de vague totalisent 544 contrôles réussis. [Mesures](essais/bilan_defenseurs_v0294/Mesures.json)
