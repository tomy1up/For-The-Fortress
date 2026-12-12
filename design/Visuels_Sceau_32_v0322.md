# Sceau des anciens · netteté du pictogramme des dégâts

Essai du 12 décembre 2026 sur la v0.322. Pictogramme natif à 32 px accepté provisoirement par le porteur le 12 décembre 2026.

![Cadres à taille de jeu et détails agrandis quatre fois](essais/sceau_32_v0322/Comparaison.png)

[Mission 113 en plein écran](essais/sceau_32_v0322/Mission_113.png)

Je recommande le dessin natif à droite. La garde et le pommeau ressortent mieux sur le vert du cadre. Dans `offer_seal.gd`, seule la valeur de `DEFENDERS_ICON` passerait de `degats_24` à `degats_32`. Les autres usages à 24 px gardent leur fichier.

## Vérification

Sur les missions héroïques 31, 32 et 113 des deux factions, ouvrir le détail H-04 avec un défenseur recruté. Comparer la fiche du jeu à la même fiche avec la texture remplacée en mémoire. Les six différences restent dans la case de 32 × 32 px, en deuxième ou troisième position selon les rappels. Avec les règles antérieures à la v0.261 sur la 113, les deux paires sont identiques. Retour du focus clavier et effets du choix contrôlés dans les huit cas. Aucun changement dans le jeu livré.

Les suites test_mock_ups_v322 et test_offer_sheet_v313 passent sur le jeu actuel avec 78 439 contrôles Godot et 17 tests Python.
