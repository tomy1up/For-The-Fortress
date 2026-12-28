# Prototype v0.353 — Fureur et chaman tiennent jusqu'à la fin

**Horde : deux arbres de talents renforcés en fin d'arbre.** Jusqu'ici, la Démolition dominait seule la fin de campagne.
- **Fureur de guerre** : les quatre derniers talents (seuils de 25 et 30 points) valent 1,5 fois plus. Exemple : Seigneur des haches passe de +12 % et +16 % à +18 % et +24 %.
- **Voie des maléfices** : ses quatre derniers talents valent 2 fois plus. Exemple : Voix des ancêtres passe de +14,4 % et +19,2 % à +28,8 % et +38,4 %.
- **Démolition** et l'**Alliance** ne changent pas.

**Les missions de la Horde sont réglées de nouveau**, pour que ces talents ne les rendent pas trop faciles.
- **En Normal**, 96 missions entre la 69 et la 199 : PV ennemis changés dans 58, sangliers sauvages ou éclaireurs elfes ajoutés dans 48.
- **En Héroïque**, 83 coefficients de PV changés.
- La mission 92 envoie désormais 33 sangliers à la vague 3.

**Résultat en Normal, missions 64 à 200.** PV de forteresse restants avec l'armée de chaque arbre :

| | v0.352 | v0.353 |
| --- | --- | --- |
| Voie des maléfices (chaman) | 26 % | 41 % |
| Fureur de guerre | 30 % | 50 % |
| Démolition | 59 % | 49 % |
| Missions où seule la Démolition dépasse 40 % | 70 | 12 |
| Meilleure armée (cible : 40 à 70 %) | 64 % | 66 % |

**L'Héroïque de la Horde devient un peu plus facile** : environ 7 points de plus pour la meilleure armée. Sa moyenne reste dans la cible, à 61 %.

La progression est conservée, et les anciens rapports de partie se rejouent avec leurs talents d'époque.

Décision du porteur du 27 décembre 2026 (« Fureur et chaman »). Les valeurs, les PV et les quantités sont des réglages de prototype à confirmer en jeu. Fiche : `design/Arbres_Horde_fin_campagne_v0347.md`.

## Contrôles

- **Difficulté mesurée sur 30 tirages par mission** : missions 64 à 200 en Normal, les 200 missions en Héroïque.
- **Exactitude** : les missions changées en Normal et les 200 missions en Héroïque, rejouées avec les valeurs du jeu, sont identiques aux essais.
- **Défauts volontaires** : 18 sur 18 détectés, témoins sans défaut conformes.
- **Régression complète** : 218 suites sur 218, 2 275 978 contrôles Godot, 22 tests Python.
- **Régression visuelle** : 277 écrans comparés, aucun écart ; les cinq que ce réglage change avaient été regardés puis renouvelés (PV du boss aux missions 87, 165 et 195, nombre d'ennemis à la 105).
- **Paquet** : 1 050 cas réussis sur 1 050, aucun relancé ; 1 298 sources conformes au projet. Face à la v0.352, 120 captures sur 1 049 changent ailleurs que dans le numéro de version : 115 affichent les nouveaux PV ennemis de la Horde, trois ses nouveaux talents, deux quelques pixels d'animation.
- **Regardé en jeu** : arbres de talents de la Horde, vagues renforcées des missions 92, 105 et 171, fiche de la mission 111 et liste des ennemis de la mission 134 en Héroïque.

## Limites

- Ce sont des parties simulées, avec trois défenseurs de base. Aucune partie humaine n'a servi à régler ces valeurs.
- **Unités de boutique de la Fureur** : elles dépassaient déjà la cible et montent encore, à 85–92 % en Normal. Elles ne sont pas réglées ici.
- **Héroïque** : 21 missions restent au-dessus de 70 %, dont trois nettement (27, 37 et 49, de 82 à 87 %). Les durcir n'y laisserait que le chaman jouable. Les missions 94 et 183 restent sous 40 %.
- **Puissance des talents** : la Horde dépasse l'Alliance d'environ 12 %, contre 6 % en v0.347.
- Un joueur qui vise directement les derniers talents peut les avoir avant la mission 64 ; ce cas n'est pas mesuré.
