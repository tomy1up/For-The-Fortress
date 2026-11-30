# Habillage du panneau du boss

Proposition pour le prototype. Le panneau reprend le portrait du Chef de guerre orc face à l’Alliance ou celui du Maréchal de l’Alliance face à la Horde. Si son arrivée suffit à détruire la forteresse, le fond et le contour prennent une teinte rouge sombre en complément du mot « Défaite ».

[Avant-après à taille de jeu](essais/panneau_boss_v0275/Boss_panneau_avant_apres.png) · [Combat avec la fiche de survol ouverte](essais/panneau_boss_v0275/Boss_avec_inspection.png)

## Branchement proposé

Conserver le panneau de 460 × 72 px en (460, 82). Réutiliser le portrait de la prévision de vague pour le profil 7 de la faction adverse, ajusté dans un cadre de 36 × 54 px en (9, 9), avec une marge intérieure de 3 px. Afficher le nom à x = 51 à 18 px, les PV alignés à droite dans une zone de 146 px à partir de x = 302, puis la barre de 397 px et la conséquence écrite à partir de x = 51. Ces coordonnées sont relatives au panneau.

Fond et contour ordinaires `#192a25` et `#596b55`. Fond et contour si l’arrivée est fatale `#2b201e` et `#a56354`. Le choix repose sur la comparaison existante entre les dégâts à la forteresse et ses PV. Le portrait et son cadre laissent passer la souris.

## Vérification

Dix captures en copie v0.275. Le scénario de contrôle fixe la forteresse à 20 ou 24 PV pour un boss qui en retire 20, puis vérifie à nouveau le panneau avec la fiche de survol ouverte. Les PV du boss, le texte de conséquence et l’état d’affichage concordent entre les comparaisons. Les changements observés dans le haut de l’écran restent dans le cadre. Le nom le plus long tient à côté des PV et le panneau laisse libre la ligne d’affixe. Les suites du panneau du boss, du rapport et des bandeaux d’affixe passent (5 473 contrôles). Le porteur valide le visuel pour le prototype le 30 novembre 2026 (eeae4992).
