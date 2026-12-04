# Choix de faction

Maquette acceptée pour le prototype par le porteur le 4 décembre 2026, à brancher. Elle a été capturée dans la v0.294 à 1280 × 800. L’Alliance des Royaumes utilise l’écu couronné sur un fond bleu. La Horde des Cendres utilise son emblème sur un fond terre cuite. Les noms assurent l’identification en complément des couleurs.

![Choix de faction proposé](essais/choix_faction_v0294/Choix_faction_proposition.png)

[Voir l’écran actuel](essais/choix_faction_v0294/Choix_faction_actuel.png) · [Voir le focus clavier sur la Horde](essais/choix_faction_v0294/Choix_faction_clavier.png) · [Voir l’alerte de sauvegarde](essais/choix_faction_v0294/Choix_faction_sauvegarde.png)

## Pour le branchement

Dans `_build_faction_selector`, garder les deux boutons, leurs callbacks et les zones existantes. Ajouter derrière chaque colonne un fond de 370 × 359 px, décalé de 10 px à gauche et 9 px au-dessus du bouton. Le fond ignore la souris. Les portraits, la progression et les talents restent aux mêmes emplacements. Le focus est un trait de 2 px.

| Couleur | Alliance | Horde |
| --- | --- | --- |
| Fond de colonne | `#142c34` | `#302722` |
| Contour de colonne | `#355564` | `#65483a` |
| Bouton au repos | `#20445b` | `#4b3027` |
| Bouton survolé | `#2a536d` | `#5f3b2b` |
| Bouton pressé | `#18374a` | `#3b271f` |
| Contour du bouton | `#6087a0` | `#93674e` |
| Contour de focus | `#a5d9fa` | `#ffcfa2` |

Réutiliser `alliance_48.png` et `horde_48.png` dans `assets/ui/icons/`. Les emplacements d’icônes sont alignés à gauche, avec une largeur maximale de 38 px et un retrait de 14 px. Le nom de faction est à 19 px.

## Contrôles

Sur un profil de test isolé, le clic ouvre l’Alliance, la touche Entrée sur le bouton Horde ouvre sa campagne et le bouton Talents fonctionne. La progression du profil est identique après ces interactions. L’état de sauvegarde bloquée reste lisible. Tests de référence de l’accueil et de navigation de campagne réussis, avec 29 et 914 contrôles respectivement. La maquette ne modifie aucun fichier du jeu.
