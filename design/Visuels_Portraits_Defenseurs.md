# Portraits cadrés des défenseurs

Maquette sur la v0.294 acceptée pour le prototype par le porteur le 2 décembre 2026. Les petits cadres de recrutement et de bilan peuvent donner plus de place au visage et à l’équipement distinctif. Cette proposition couvre cinq défenseurs par faction. Les cadrages proviennent des poses approuvées sur le plateau.

![Comparaison dans les boutons de recrutement et dans des vignettes de 30 px](essais/portraits_defenseurs_v0294/Defenses_portraits_natifs.png)

| Type | Défenseur | Repère |
| --- | --- | --- |
| 0 | Archer elfe | Cheveux blonds, cape verte |
| 6 | Rôdeur elfe | Capuche bleu pétrole |
| 10 | Sentinelle elfe | Capuche ivoire et tresse |
| 11 | Tireur d’élite elfe | Cheveux roux et tenue rouge |
| 23 | Archer double | Mèche blanche et épaulière dorée |
| 3 | Lanceur de haches | Crête rouge sur peau turquoise |
| 8 | Traqueur troll | Crinière bleue et fourrure claire |
| 16 | Veilleur des cendres | Bandeau et écharpe orange |
| 17 | Lanceur de javeline troll | Tresse claire et étoffe jaune |
| 27 | Lanceur double troll | Cheveux blancs sur peau verte |

## Branchement proposé

Les [PNG RGBA de 64 × 64 px](../prototype/assets/ui/portraits/defenders/) sont nommés selon le type de combat avec deux chiffres. Utiliser les cadrages dans les petits cadres, conserver les noms, les prix et les pastilles de niveau. Les cadres d’illustration de boutique, les poses de guet et les sprites du plateau continuent d’utiliser leurs images actuelles. La silhouette entière sert de repli pour un type sans portrait cadré.

## Contrôle effectué

Dix PNG transparents avec une marge d’au moins un pixel et dix rendus distincts à la taille intérieure des cadres de 30 px. Douze captures de recrutement dans Godot, en préparation, avec la Sentinelle, le Tireur d’élite, le Veilleur et le Lanceur double comme choix supplémentaires. Le Tireur d’élite et le Lanceur double ont aussi été contrôlés avec or insuffisant, dans l’état grisé actuel de l’interface. Les écarts avant-après sont entièrement contenus dans les deux zones de portrait des boutons modifiés. [Relevé des écarts](essais/portraits_defenseurs_v0294/Mesures.json)

Les vignettes de 30 px sont une planche de comparaison en dimensions natives. Le branchement de production, le bilan et l’export restent à vérifier après l’avis du porteur.
