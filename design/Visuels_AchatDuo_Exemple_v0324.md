# Boutique · déblocage du renfort comparé

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Deux conditions](essais/achatduo_exemple_v0324/Conditions.png)

![Achat possible](essais/achatduo_exemple_v0324/Disponible.png)

[Missions manquantes](essais/achatduo_exemple_v0324/Missions.png) · [PO manquantes](essais/achatduo_exemple_v0324/Solde.png) · [Déjà acquis](essais/achatduo_exemple_v0324/Acquis.png)

## Intégration proposée

Dans la comparaison entre renforts, regrouper les informations de la recrue de droite dans un bandeau de 912 × 66 en (14, 413), fond 213d33, coins de 6 px. À gauche, son portrait de 56 px, son nom et son coût permanent en PO. Garder le coût en or de combat dans le tableau.

Au centre, montrer la progression des missions et à droite les PO manquantes. Réserver les jauges aux conditions restantes. Si seules les missions bloquent, garder le solde actuel. Si l’achat est possible, afficher la coche et le solde après achat. Une fois la recrue acquise, retirer les conditions et le prix, conserver le statut et l’éventuelle amélioration héroïque.

## Contrôles

Atelier Godot isolé en 1280 × 800. Parcours des 760 comparaisons ordonnées. Contrôle du bandeau sur 88 captures et vérification des longueurs des jauges sur les 38 offres avec un solde de 760 PO et 80 missions réussies. Aucun changement dans le jeu.
