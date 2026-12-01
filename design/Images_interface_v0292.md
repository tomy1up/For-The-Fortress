# Lot 4 de la revue de lisibilité : images déjà dans le jeu (v0.292)

**Statut.** Demandé par le porteur le 1er décembre 2026 : « Oui, lot 4 », d'après `Audit_lisibilite_v0290.md` (section 5, lignes sans visuel à créer). Le lot 5 (nouvelles icônes) attend sa décision.

Aucun visuel nouveau : portraits, pictogrammes d'affixe, cor d'alarme, forteresse et crâne de la vague finale sont ceux de Codex, déjà dans le jeu.

**Mission**

- **Recrues** : portrait, nom, prix, et un point par exemplaire (plein : en place ; vide : place restante) au lieu de « (1/2) ». Le portrait s'estompe quand l'achat est impossible.
- **Affixe** : son pictogramme devant la ligne ; en Héroïque, celui du rappel aussi, estompé s'il est scellé.
- **Choix de l'unité de boutique** : un portrait par unité.

**Bonus**

- **Bénéficiaires** en portraits, avec leur niveau, au choix et dans la liste, au lieu de « 6 défenseurs concernés actuellement ».
- **Détail** : un portrait devant chaque défenseur.

**Bilan**

- **Vagues** : une barre par perte de PV, à l'échelle de la forteresse ; la vague du boss est marquée ; la défense est en portraits.
- **Défenseurs** : portrait, niveau, et une barre de PV retirés comparée au meilleur. Un défenseur vendu est estompé.

**Menus**

- **Accueil** : les trois défenseurs de départ de chaque camp.
- **Campagne** : pictogramme de l'affixe et portrait du nouvel attaquant sur la miniature ; rappels de l'Héroïque en images ; types recrutables en portraits, avec une case vide sans option de boutique.
- **Boutique, comparaison** : les deux portraits, et une flèche par ligne (verte si l'unité y gagne, rouge sinon).
- **Talents** : familles concernées, ou forteresse, dans l'encart ; fenêtre de réinitialisation aux couleurs du jeu.

**Corrigé**

- **v0.291** : sur les fiches des chapitres 13 et 17, la ligne de l'affixe descendait d'une ligne sur les récompenses.
- **Compte des bénéficiaires** d'un bonus : il oubliait les unités de boutique, et annonçait « Aucun défenseur actuel concerné » pour des bonus acquis qui en renforçaient.

**Aucune règle ni valeur ne change.**

![Mission et bonus, avant et après](essais/images_interface_v0292/Mission_et_bonus.png)

![Bilan et menus, avant et après](essais/images_interface_v0292/Bilan_et_menus.png)

## À confirmer par le porteur

Habillage de prototype, dessiné par le code : cadre des portraits, case vide pointillée, pastille de niveau (celle du plateau), points d'exemplaires, barres, flèches, place de chaque image.

## Ce qui reste écrit

- Le **prix** et l'**or** : la pièce est à créer (lot 5).
- **Dégâts, cadence, portée, PV, forteresse** : icônes à créer (lot 5).
- L'**effet des bonus et des talents** : icônes à créer (lot 5). Les familles restent nommées dans le texte des talents, avec la règle.
- Les **noms** des défenseurs : le portrait seul ne suffit pas à distinguer deux unités proches à cette taille.

## Cause du défaut de la v0.291

Deux textes étaient écrits sur plusieurs lignes dans le code. Ils gardent les fins de ligne du fichier : converties par Git à l'export de la v0.291, elles ajoutaient une ligne vide à l'écran. Toutes les chaînes de ce genre sont maintenant écrites avec « \n », et un test l'impose.

## Code

- `portraits.gd` (nouveau) : `unit`, `enemy`, `affix`, `fortress`, et les petits dessins `Portrait`, `Copies`, `Gauge`, `Trend`.
- `bonus_beneficiaries` (`valley_model.gd`, lecture seule) : bénéficiaires d'un bonus proposé ou acquis, mesurés sur les statistiques réelles. Le résultat est gardé tant que la défense ne change pas.
- `main.gd`, `campaign_screen.gd`, `shop_screen.gd`, `meta_screen.gd` : intégration.

## Contrôles

- Régression complète : 176 suites sur 176, 678 801 contrôles Godot, 17 tests Python. Nouveau test `test_pictures_v292.gd` (29 015 contrôles) : chaque image est celle du défenseur, de l'attaquant ou de l'affixe concerné, avec son niveau ; points, barres et flèches mesurés sur les données ; images dans leur cadre, hors des textes, des boutons et des emplacements, sur les 200 missions ; bénéficiaires des bonus comparés aux statistiques avant et après, proposés et acquis ; fiches de mission sur deux lignes. 45 défauts introduits exprès, tous détectés. Quatre anciens tests suivent les images.
- **Combat inchangé** : 134 parties (1 290 vagues, Normal et Héroïque, deux factions) rejouées avec les mêmes graines dans la v0.291 et la v0.292 donnent exactement le même journal, le même or, les mêmes PV et le même rapport.
- Paquet Windows vérifié : 1 050 cas et 835 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Le plateau est identique à la v0.291 sur les 360 captures de combat ; 982 captures sur 1 049 changent (panneaux). Huit captures du paquet regardées.
- Comparaison visuelle sur le jeu exporté : 144 captures changées sur 251, renouvelées après contrôle du plateau, puis 251 sur 251 au recontrôle.
- Affichage aussi rapide qu'en v0.291 : mise à jour de l'écran en 0,56 ms en combat (0,64 avant), 2,1 ms avec sept bonus affichés (1,9 avant).
- 63 écrans et états rendus, une cinquantaine regardés, deux factions.
- Aucun essai en jeu par le porteur à ce stade.
