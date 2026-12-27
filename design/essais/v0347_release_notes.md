# Prototype v0.347 — Vingt-huit missions de la Horde moins faciles

**Horde : des ennemis en plus dans vingt-huit missions trop faciles**, en Normal comme en Héroïque
- **Éclaireurs elfes** aux vagues 4, 6 et 8 : un par vague aux missions 36 et 158 ; deux aux missions 5, 6, 8, 9, 10, 30, 31, 37, 64 et 85 ; trois à la mission 20.
- **Sangliers sauvages** aux vagues 3, 5 et 7 : 5 par vague aux missions 176, 192 et 194 ; 7 à la 151 ; 8 aux missions 62, 72, 136 et 155 ; 10 aux missions 117 et 172 ; 16 à la 92.
- **Les deux** : 14 sangliers et 3 éclaireurs à la mission 16 ; 10 et 4 à la 19 ; 10 et 2 à la 91 ; 2 éclaireurs de plus à la 79, qui avait déjà ses 5 sangliers.

**Les PV ennemis baissent un peu là où ces renforts durciraient trop**
- En Normal : missions 16, 19, 37 et 91.
- En Héroïque : missions 5, 6, 8, 9, 10, 16, 19, 20, 30, 72, 79, 91, 92, 117, 176 et 194.

**Résultat** : la meilleure armée finit ces missions avec 63 % des PV de forteresse en Normal, contre 82 % avant, et 52 % en Héroïque, contre 59 %. Les vingt-huit missions sont dans la cible (40 à 70 %).

**L'Alliance ne change pas.** Les missions 1 à 3 restent faciles, pour la prise en main. La progression et les anciens rapports de partie restent valables.

Demandes du porteur des 26 et 27 décembre 2026. Les quantités et les PV sont des réglages de prototype à confirmer en jeu. Fiche : `design/Missions_faciles_Horde.md`.

**Correction des notes de la v0.344.** Elles annonçaient seize missions trop faciles en Normal. Ce compte ne portait que sur les 80 missions mesurées à fond ; les 200 le sont maintenant, et il y en avait davantage.

## Contrôles

- **Difficulté mesurée sur 30 tirages par mission**, dans les deux difficultés, pour les vingt-huit missions ; les 172 autres missions sont mesurées sur 30 tirages en Normal.
- **Exactitude** : plus de 1 800 résultats rejoués avec les valeurs du jeu, tous identiques aux essais.
- **Défauts volontaires** : 13 sur 13 détectés, témoins sans défaut conformes.
- **Régression complète** : 218 suites sur 218, 2 208 099 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 259 écrans comparés, aucun écart ; les deux qui montrent les nouveaux sangliers de la mission 62 avaient été regardés puis renouvelés.
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 282 sources conformes au projet. Face à la v0.346, 15 captures sur 1 049 changent ailleurs que dans le numéro de version : dix pour les renforts et les PV modifiés de la Horde, cinq de quelques pixels d'animation.
- **Regardé en combat** : vagues renforcées de quatorze missions (5, 8, 16, 19, 20, 31, 64, 79, 117, 136, 158, 172, 176 et 194), et l'écran « Voir les ennemis » de la mission 136 en Héroïque, qui compte maintenant dix types d'ennemis.

## Limites

- Ce sont des parties simulées, avec trois défenseurs de base et la première carte de bonus proposée en Normal. Aucune partie humaine n'a servi à régler ces valeurs.
- **À six défenseurs**, quinze des vingt-huit missions restent au-dessus de 70 %, surtout la 30 (92 %).
- **Un seul arbre de talents dépasse 40 % dans seize de ces missions**, contre sept avant. Dans sept missions tardives (117, 151, 158, 172, 176, 192 et 194), c'est la Démolition, et le chaman finit entre 4 et 16 %.
- 21 autres missions de la Horde dépassent 70 % de peu en Normal (71 à 76 %), dans la marge d'erreur. Elles ne sont pas modifiées.
