# Vitesse minimale de combat : ×1,5

**Demande du porteur, 24 décembre 2026** : « en x1 ca saccade TRES légèrement comme si on était sur du 10fps mais je pense que de toute façon le x1 globalement est trop lent et qu'au minimum un x1.5 serait mieux pour la vitesse minimu ».

Publiée dans la v0.341 avec l'accord du porteur (« Oui, publie »), le 24 décembre 2026.

## Ce qui change

- Le bouton de vitesse passe par ×1,5, ×2 et ×10 (débogage). ×1 n'est plus proposé.
- Chaque partie, et chaque nouvel essai, commence à ×1,5.
- Le chevron simple, qui signalait la vitesse normale, signale la vitesse minimale.
- Les infobulles parlent de « secondes de jeu » : une durée écrite dans le jeu (gel, ralentissement, intervalle) passe 1,5 fois plus vite à l'écran.
- L'échelle des apparitions, dans la prévision de vague, s'arrondit à la demi-seconde : « 0–16,5 s » et non « 0–16,67 s ». ×2 et ×10 affichent les mêmes valeurs qu'avant.

## Ce qui ne change pas

- Les règles, l'équilibrage, les gains et les rapports : la simulation donne le même journal à toutes les vitesses (`test_debug_speed.gd`).
- Les 30 secondes réelles de préparation. Construire et améliorer restent impossibles pendant une vague : aucun temps de décision n'est perdu.

## Question ouverte

×2 n'accélère plus que d'un tiers par rapport au minimum. Signalé au porteur, qui a publié avec ×2 ; le remplacer par ×3 reste possible.
