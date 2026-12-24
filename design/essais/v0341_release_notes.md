# Prototype v0.341 — Le Chef de guerre marche avec son vrai dessin, et le combat démarre à ×1,5

**En combat, côté Alliance**
- Le Chef de guerre orc, boss de la Horde, marche avec le dessin peint par Codex : crinière rouge, défenses, épaulières à cornes, brassards cloutés et grande hache viennent directement des peintures de l'unité.
- Il tient sa hache à deux mains, dans les mêmes mains dans les quatre directions, avant comme après un virage. Ses bras suivent le mouvement de son buste.
- Sa cape déchirée couvre tout son dos : de dos, elle passe devant ses jambes ; de face, derrière elles.
- Ses bottes cloutées sont refaites en volume.
- Chaque direction a sa propre peinture.
- Le survol suit son corps, et non plus le cadre de son image.

**Vitesse de combat, dans les deux factions**
- La vitesse minimale est ×1,5, au lieu de ×1. Le bouton passe par ×1,5, ×2, puis ×10 pour le débogage.
- Les durées écrites dans le jeu restent en secondes de jeu : elles passent 1,5 fois plus vite à l'écran.
- Les 30 secondes de préparation entre deux vagues ne changent pas.
- Dans la prévision de vague, l'échelle des apparitions s'arrondit à la demi-seconde.

**Aucune règle ni valeur de jeu ne change** : la simulation donne le même résultat à toutes les vitesses.

Unité et vitesse choisies par le porteur le 24 décembre 2026. Unité faite sans Codex, toujours à court de quota, et adoptée à la seconde présentation, après la correction des bras. Fiches : `design/Decision_animation_3D_2026-12-21.md` et `design/Decision_vitesse_combat_2026-12-24.md`.

**Pour les prochaines unités** : `design/Guide_animation_unites.md` est complété avec les leçons du Chef de guerre (cape sur tout le dos, arme à deux mains, bras lointain, vidéo à l'allure du jeu, poses par seconde). Trois autres unités ont déjà une étude de Codex à quatre orientations.

## Contrôles

- **Animation** : 46 contrôles d'anatomie et 117 contrôles de rendu réussis, sans alerte. Un contrôle est nouveau : il mesure la secousse d'une arme tenue à deux mains. Il relevait 3,6 à 4,4 px avant la correction demandée par le porteur, 0,9 à 1,1 px après.
- **Combat** : missions 41 et 62, vague 10, filmées à 60 images/s côté Alliance, quatre virages, les quatre directions vues, puis regardées dans le jeu exporté.
- **Unités déjà adoptées** : les sept ont été refaites avec la chaîne modifiée, sans un pixel d'écart, sur trois poses par direction.
- **Vitesse** : la première vague donne le même journal, les mêmes gains et la même durée simulée à ×1, ×1,5, ×2 et ×10, dans les deux factions.
- **Défauts volontaires** : 13 sur 13 détectés (survol du Chef de guerre, vitesse de départ, libellé, pictogramme, préparation, échelle de la prévision).
- **Régression visuelle** : 255 captures, dont 243 changées, 14 pour le nouveau Chef de guerre et toutes les autres pour le seul libellé « Vitesse ×1,5 » ; captures regardées, références renouvelées, puis 255 sur 255 sans écart depuis les sources et dans le jeu exporté.
- **Régression complète** : 215 suites sur 215, 2 200 828 contrôles Godot, 17 tests Python.
- **Paquet** : 1 050 cas réussis sur 1 050, 1 049 captures sans erreur, 1 247 sources conformes au projet ; les 23 captures qui changent ailleurs que sur le bouton ont été regardées.

## Limites

- Plusieurs parties du dessin sont de Claude Code, pas de Codex : ourlet et plis de la cape derrière les jambes, manche en bois en sud-est, épaulière en sud-ouest. De dos, le bout du manche ne ressort plus sous le bras. Codex les relira à son retour. Les peintures d'origine sont conservées.
- Les bottes sont plus simples et plus lisses que sur le dessin ; la genouillère à chevron est presque toujours cachée par la jupe.
- Ce boss est lent et fait de grands pas : à ×1,5, il montre 23 poses par seconde, contre 36 et plus pour les autres marches refaites.
- Le Capitaine humain, publié en v0.338, garde dans les bras une secousse semblable à celle corrigée ici.
- Huit unités seulement marchent ainsi : le Guerrier orc, le Fantassin humain, le Colosse troll, le Brise-remparts nain, le Capitaine humain, le Garde royal, le Garde noir et le Chef de guerre orc. Les autres gardent leurs animations dessinées.
