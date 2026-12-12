# Boutique · choix de la quatrième recrue

Maquette du 12 décembre 2026 sur la v0.322. Bandeau accepté provisoirement par le porteur le 12 décembre 2026.

![Bandeau à taille native](essais/choix_boutique_v0322/Comparaison.png)

[La recrue de la première page reste visible page 10](essais/choix_boutique_v0322/Page_10.png)

Le bandeau présente les trois unités habituelles et l’option de boutique. Le héros éventuel reste séparé sur l’écran de campagne. La quatrième case reprend le signe +, la coche, la médaille ou le cadenas de campagne. Le nom de la recrue et le rappel du choix fixe restent visibles pendant la navigation.

## Pour le branchement

Dans shop_screen.gd, remplacer visuellement choice_note en gardant son texte accessible. Utiliser quatre Portraits.Portrait de 42 × 44 px à partir de (32, 117), au pas de 46 px. À chaque refresh, lire les trois types de base de la faction et selected_shop_type. Reprendre MenuMarks.ChoiceMark sur la quatrième case. Priorité au blocage du profil, puis à la case vide, puis à la médaille si heroic_upgraded, sinon à la coche. La médaille indique la possession de l’amélioration. Elle ne modifie aucun dégât.

Nom à (230, 115) en 17 px, couleur f1d59d. Pour une case libre, écrire « Aucune recrue supplémentaire ». En dessous, « Choix fixe pendant la mission » à (230, 141) en 14 px, couleur afc8b9. Si la progression est indisponible, afficher cet avertissement seul avec le cadenas. Aucun nouveau contrôle. Conserver les boutons existants et la navigation clavier.

## Contrôles

Quatorze paires Godot à 1280 × 800. Pour chaque faction, case vide, sélection, passage à la page 10, amélioration, remplacement, retrait, progression bloquée. Bandeau identique après changement de page et retour à la case initiale après retrait. Différences limitées à la zone du bandeau, profil et focus inchangés par la présentation. Tests du jeu actuel test_shop_interface, test_shop_pick et test_shop_v302 réussis, 7 039 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
