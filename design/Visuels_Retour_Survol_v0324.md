# Boutique · Retour à la carte survolée

Maquette du 14 décembre 2026 sur la v0.324. Accord de principe pour intégration.

![Choix](essais/retour_survol_v0324/Choix.png)

![Budget](essais/retour_survol_v0324/Budget.png)

À la perte du focus clavier, rétablir l’aperçu du bouton encore sous le pointeur, puis la situation réelle quand le pointeur quitte la zone.

Complément à [la règle de priorité](Visuels_Priorite_Apercus_v0324.md). La simulation utilise des mouvements envoyés au viewport et le focus des vrais boutons, avec vérification de `is_hovered()`. Les deux sens ont été testés sur chaque page dans l’atelier. Reste à vérifier après intégration.

Atelier Godot isolé en 1280 × 800. Parcours des 20 pages des deux factions sur profils en mémoire, vérification des 40 recrues et du profil inchangé durant la consultation. Régression de la v0.324 sans maquettes intégrées, six suites de boutique et 22 057 contrôles sans échec. Godot signale des objets non libérés à la fermeture de test_shop_page_v324 et test_shop_comparison. Aucun changement dans le jeu.
