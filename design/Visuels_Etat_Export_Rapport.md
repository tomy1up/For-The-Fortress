# Message d’export du rapport dans le bilan

Maquette contrôlée sur la v0.298, acceptée pour le prototype par le porteur le 5 décembre 2026.

![Le message d’export passe sous son bouton](essais/etat_export_v0298/Etat_export_rapport.png)

[Voir l’onglet Défenseurs en plein écran](essais/etat_export_v0298/Bilan_Defenseurs.png)

Le message d’export passe sous son bouton. « Rapport enregistré » et « Export impossible » se lisent à l’endroit de l’action. La légende des dégâts conserve sa place. L’infobulle contient le chemin du rapport ou le détail de l’erreur.

## Pour l’intégration

- Conserver les quatre boutons à leurs positions actuelles. Étendre le panneau de 26 px en bas. Placer le message à gauche, 6 px sous le bouton d’export, dans le pied commun aux quatre onglets.
- Après un export réussi, afficher « Rapport enregistré » en vert et conserver le bouton « Ouvrir le dossier du rapport ». En cas d’échec, afficher « Export impossible » en corail. Prévoir « Ouverture impossible » avec le chemin au survol si l’ouverture du dossier échoue.
- L’atelier couvre l’état initial ainsi que l’export réussi ou refusé. L’ouverture du dossier et son retour d’erreur restent à vérifier au branchement.

## Contrôles de l’atelier

48 captures en 1280 × 800, pour les quatre onglets et les trois états testés, dans les deux factions. Deux exports de contrôle ont écrit les fichiers Markdown et JSON dans le dossier d’essai, et deux essais ont échoué sur un chemin occupé par un fichier. Le rapport en mémoire reste identique. Les différences d’image restent dans le pied de panneau. Deux suites ciblées réussies, 2 381 contrôles Godot.
