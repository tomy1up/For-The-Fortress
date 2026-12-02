# Icônes de menus du lot 5B

Maquette sur la v0.294 validée pour le prototype par le porteur le 2 décembre 2026. Les 20 motifs couvrent la progression, la boutique, les factions, le Cor d’alarme et les dix biomes. La planche présente des maquettes sur captures à taille native.

![Icônes de menus en situation](essais/icones_interface_lot5/Lot_5B_en_situation.png)

- **Monnaies.** La bourse représente les PO conservés par la faction et la pile de pièces représente l’or de combat. Les nombres restent visibles en permanence.
- **Progression et boutique.** Un livre ouvert indique l’expérience, trois nœuds reliés les talents, un cadenas ouvert l’achat définitif, une coche l’unité prévue pour la mission et une médaille l’amélioration héroïque. Une unité choisie garde son repère d’achat.
- **Factions.** La couronne sur écu bleu reprend le motif des équipements de l’Alliance et le brasier sur écu de cuivre identifie la Horde des Cendres.
- **Biomes.** Un pictogramme de 24 px par paire de chapitres. Il accompagne l’intitulé et l’avancement du chapitre.
- **Cor d’alarme.** L’annonce a un seul trait sonore. L’état actif ajoute des traits et reprend la teinte chaude des alertes actives.

`python prototype/tools/check_icons.py --lot 5B` valide les 26 PNG (0 à revoir). Toutes les images gardent au moins un pixel de marge. Le contraste mesuré sur fond de panneau va de 5,3 à 10,9 selon le motif. Le contrôle du lot 5A passe également sur ses 39 fichiers. Les PNG suivent [l’inventaire et le format](Format_icones_interface.md). Les deux variantes du cor sont rangées avec les [affixes](../prototype/assets/ui/combat/affixes/) et les autres motifs avec les [icônes de l’interface](../prototype/assets/ui/icons/). La vérification interactive relève du branchement.
