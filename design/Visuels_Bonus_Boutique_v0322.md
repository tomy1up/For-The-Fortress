# Boutique · aperçu de l’amélioration héroïque

Maquette du 12 décembre 2026 sur la v0.322. Habillage de prototype à confirmer.

![Avant et après achat de l’amélioration](essais/bonus_boutique_v0322/Comparaison.png)

[Deux recrues côte à côte dans la boutique](essais/bonus_boutique_v0322/Boutique.png)

La carte d’une recrue débloquée indique ce que rapporte l’amélioration avant de dépenser des PO. Le statut du bonus est écrit et coloré. La médaille accompagne les deux états. Le prix, les conditions d’accès et le choix de la recrue restent à leur place.

## Intégration proposée

Conserver la priorité à la sauvegarde bloquée et laisser les recrues à débloquer inchangées. Pour une recrue possédée, conserver possedee_24 et raccourcir le statut à « Débloquée ». À chaque rafraîchissement, masquer le cadre si la carte ne remplit plus les conditions. L’aperçu reste visible quand le bouton est verrouillé ou que le solde est insuffisant. Seul heroic_upgraded autorise la mention « Acquis ».

Dans la carte, placer le cadre en (151, 385) sur 417 × 34 px, rayon 5, filet de 1 px, sans interception de souris. Médaille heroique_24 à sa taille native en (7, 5). Libellé à (37, 6), gain à (99, 6), police de 14 px. Lire le pourcentage dans HEROIC_UPGRADE_BONUS et préciser Héroïque et Mythique. Pour Aperçu utiliser le fond 302e21, filet 726038 et texte f4cb7c. Pour Acquis utiliser 213c31, 507c60 et acdfac. Conserver les infobulles et les boutons.

## Vérification

Quatorze paires Godot à 1280 × 800 sur la première page des deux factions. Achat disponible, acquis, difficulté verrouillée, solde insuffisant, progression bloquée, aucune recrue achetée et deux recrues possédées dont une améliorée. Différences limitées aux lignes de statut concernées. Largeurs de texte, profil, focus, boutons et infobulles contrôlés. Les suites test_shop_interface et test_shop_v302 sur le jeu actuel passent avec 7 009 contrôles Godot et 17 tests Python. Aucun changement dans le jeu livré.
