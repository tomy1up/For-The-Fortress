# Points à placer sur le bouton Talents

Maquette contrôlée sur la v0.321 et acceptée pour le prototype par le porteur le 11 décembre 2026. À intégrer.

![Comparatif du bouton Talents en quatre états](essais/bouton_talents_v0321/Points_sur_bouton_talents.png)

[Voir l’écran de campagne complet côté Horde](essais/bouton_talents_v0321/Campagne_Horde.png)

La pastille ambrée indique les points à placer, directement sur le bouton qui ouvre les arbres. L’en-tête conserve le total des points débloqués. Le bouton affiche « Préparer les talents » quand tous les points disponibles sont placés et « Consulter les talents » quand la sauvegarde doit être vérifiée. Le pictogramme de talents du lot 5B est affiché à 16 px.

## Pour l’intégration

Sur l’écran de campagne, centrer l’ensemble pictogramme, libellé et pastille sur le bouton existant. La pastille mesure 22 px de haut et au moins 24 px de large. Elle est visible uniquement s’il reste des points à placer et que la progression est disponible. Préserver le libellé complet et le nombre dans le nom accessible du bouton. Conserver son comportement à la souris et au clavier, son ordre de navigation et ses états de focus.

## Contrôles de l’atelier

Douze paires de captures en Godot. Zéro, un, huit et 51 points à placer, sauvegarde à vérifier et profil absent, dans les deux factions. Les différences de pixels restent dans le bouton et le compteur de l’en-tête. Entrée ouvre l’arbre de la bonne faction dans les dix cas où la consultation est disponible. Le profil de test est identique avant et après l’essai. La suite ciblée des menus passe sur le jeu actuel (73 963 contrôles Godot et 17 contrôles Python).
