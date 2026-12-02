# Portraits cadrés des attaquants

Pilote accepté pour le prototype par le porteur le 2 décembre 2026. Dans la prévision de vague v0.294, la réduction des silhouettes complètes rend certains équipements et visages difficiles à distinguer d’un coup d’œil. Cette proposition reprend les illustrations approuvées en cadrant les signes distinctifs de six attaquants.

![Prévisions de vague et comparaison à 32 × 36 px](essais/portraits_ennemis_v0294/Portraits_avant_apres.png)

![Portraits dans un cadre de 47 × 62 px](essais/portraits_ennemis_v0294/Portraits_inspection.png)

| Identité | Portrait |
| --- | --- |
| `enemy.alliance.guard` | Heaume fermé et écu bleu |
| `enemy.alliance.garrison` | Casque bas et barbe brune |
| `enemy.alliance.marshal` | Cimier doré et barbe blanche |
| `enemy.horde.guard` | Crâne sous la capuche violette |
| `enemy.horde.garrison` | Casque riveté et bouclier rouge |
| `enemy.horde.warchief` | Crête rouge, épaulière à cornes et hache |

Les six [PNG RGBA de 64 × 64 px](../prototype/assets/ui/portraits/enemies/) reprennent les textures déclarées dans `enemy_art.gd`. Centrer le portrait dans le cadre avec un filtre linéaire et garder le nom à côté. Après validation, brancher l’image par identifiant dans les panneaux de prévision, d’inspection et d’annonce du boss, en gardant la silhouette intégrale comme repli pour les autres attaquants. Les illustrations du plateau restent dans leur atlas actuel.

Les fichiers ont un fond transparent et une marge d’au moins un pixel. Les six sorties diffèrent à 32 × 36 px. Les extraits de prévision sont composés sur deux captures du jeu exporté v0.294. La fiche d’inspection est une planche au format du cadre. La lisibilité interactive et l’export des portraits restent à contrôler après branchement.

La suite existante sur les images d’interface passe sur la v0.294 de référence avec 29 015 contrôles et aucune erreur.
