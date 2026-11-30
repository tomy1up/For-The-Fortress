# Bandeaux d’affixe · essai commun en v0.275

Le porteur confirme le lot commun pour le prototype le 30 novembre 2026 (d8a3fe7f). Les neuf lots d’icônes sont approuvés. Ils ont été essayés ensemble avec les planches animées du Cor d’alarme déjà présentes. Le panneau ci-dessous reprend les bandeaux à taille de jeu, en annonce puis en activité pour les affixes temporaires.

[Les dix bandeaux en combat](essais/bandeaux_ensemble_v0275/Dix_bandeaux_en_combat.png)

## Ressources pour Claude Code

Les noms ci-dessous sont relatifs à `design/essais/`. Les huit paires utilisent les suffixes `_warning_24.png` et `_active_24.png`.

| Affixe | Identifiant | Dossier et préfixe | Lot |
| --- | --- | --- | --- |
| Crue | `flood` | `bandeau_crue_v0274/crue` | `c96cb032` |
| Vents contraires | `headwinds` | `bandeau_vents_v0274/vents_permanent_24.png` | `735aa814` |
| Vapeurs toxiques | `miasma` | `bandeau_vapeurs_v0274/vapeurs` | `cd60deed` |
| Éruptions | `eruptions` | `bandeau_eruptions_v0274/eruption` | `426263a6` |
| Cor d’alarme | `alarm` | Planches animées `effect.alarm` déjà branchées | v0.265 |
| Tempête de sable | `sandstorm` | `bandeau_tempete_v0274/tempete` | `da6ffdb9` |
| Éboulement | `rockfall` | `bandeau_eboulement_v0274/eboulement` | `85e49829` |
| Courants ascendants | `updraft` | `bandeau_courants_v0274/courants` | `d9cf087e` |
| Brume marine | `seamist` | `bandeau_brume_v0274/brume` | `bdd0bb32` |
| Drain d’âmes | `souldrain` | `bandeau_drain_v0274/drain` | `9d65a560` |

Centrer chaque PNG de 24 × 24 px sur l’ancre (20, 17) du bandeau. Ajouter `id` à la réponse permanente de `affix_banner_for` pour les Vents contraires. Dans l’annonce héroïque des Courants ascendants, afficher « bond 1 case », avec le nombre et le pluriel calculés à partir de l’affixe. Conserver l’ordre de priorité actuel et le cor animé.

## Vérification

82 captures comparées sur une copie v0.275, sans accès au profil joueur. Missions 2, 36, 51, 80, 92, 120, 134 et rappels de 175 et 197, dans les deux factions. Les bandeaux comparés laissent libres les étiquettes d’entrée. L’annonce héroïque des Courants tient en entier. La Brume prend le relais des Courants sur le littoral et celui du Drain en Nécropole. Les résultats de combat et de l’affixe concordent dans les paires de captures. Les suites des bandeaux, des affixes et des rappels héroïques passent (8 873 contrôles).

L’essai combine les pictogrammes dans une copie du projet. Claude Code prend en charge leur intégration et l’export.
