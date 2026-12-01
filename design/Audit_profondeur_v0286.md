# Audit de la profondeur du plateau (v0.286)

**Statut.** Vérification demandée par le porteur le 1er décembre 2026, après la confirmation de la règle de profondeur (MAJ-142, `AGENTS.md`). Constat seulement : le jeu n'est pas modifié par l'audit. **Corrigé en v0.287** à la demande du porteur (« Oui, corrige tout ») : `Profondeur_plateau_v0287.md`.

**Rectificatif.** La part des impacts (16,6 % des images) est surestimée : l'audit les plaçait au point visé, si bien que l'éclat d'une cible qui avait avancé comptait à tort comme un écart. En v0.287, l'impact suit sa cible.

## Méthode

- Copie de travail où chaque famille d'éléments peut être triée à son appui au sol. Sans tri, la copie donne exactement l'image du jeu : 400 images sur 400, dix missions, deux factions.
- Chaque image du jeu est comparée au pixel à la même image triée. Tout écart visible est un endroit où le jeu ne respecte pas la règle.
- **Statique** : 200 cartes, deux factions, sans unité, avec une foule d'ennemis ordinaires sur toutes les routes, puis avec le plus grand ennemi (1 600 scènes) ; un défenseur sélectionné sur chaque emplacement (1 200 scènes).
- **Combat** : vagues 3 et 8 en Héroïque sur les 200 missions et les deux factions, six défenseurs, héros et unité de boutique compris (20 688 images).
- **Forteresse** : vagues 5 et 10 laissées passer sur les 200 missions et les deux factions (32 000 images).
- **Scènes contrôlées** devant et derrière : forteresse et pièce de décor, missions 100 et 162, deux factions.
- Écart visible : au moins 24 niveaux sur 255, et 8 pixels pour les objets statiques. Mesures : `essais/audit_profondeur_v0286/mesures.csv`.

## Ce qui respecte déjà la règle

- Ennemis, défenseurs et aperçu d'achat, triés entre eux à leur appui, y compris pendant un bond, un vol, un passage sous terre ou un geste d'attaque.
- Effets attachés au corps et dessinés avec l'unité : barre de vie, badges, bouclier, flammes, halo de malédiction.
- Sol, chaussée, rivière, pont, crue, bassins, grille : calques à plat, dessous.
- Forteresse et pièces de décor face à une unité placée **devant** elles.
- Écu compact du Cor d'alarme dans les groupes serrés : dessiné au-dessus des silhouettes, réglage validé en v0.282 ; traité comme un repère d'interface.
- Revente d'un défenseur : aucune planche de revente n'existe aujourd'hui, rien ne se dessine.

## Ce qui ne la respecte pas

| Élément | Écart constaté | Ampleur | Visibilité |
| --- | --- | --- | --- |
| **Forteresse, souverain, drapeau** | dessinés avant les unités : un ennemi ou un défenseur qui passe derrière est peint par-dessus le château et le souverain | 90 missions avec un ennemi ordinaire, 131 avec le plus grand ; 17 avec un défenseur posé (la 180 surtout) | **forte** |
| **Forteresse sous les voiles** | le liseré d'annonce (tempête, brume, drain d'âmes) barre le château ; le voile le ternit, alors que les unités restent nettes. Les arbres et décors dessinés avant le voile sont dans le même cas | liseré : 60 missions en Normal, 66 en Héroïque ; avec les vents contraires : 80 et 103 | **forte** |
| **Ennemis qui tombent** | dès le coup mortel, la silhouette passe devant tout, défenseurs compris, et y reste pendant le vol du projectile et la chute | 23,7 % des images, 200 missions | **forte** |
| **Impacts et cercles d'effet de zone** | dessinés après toutes les unités : l'éclat d'un ennemi éloigné s'affiche sur le défenseur qui est devant | 16,6 % des images, 200 missions | **moyenne** |
| **Cendres d'éruption** | recouvrent aussi le défenseur d'un emplacement situé devant | 13,2 % des images d'éruption, 28 missions | **moyenne** |
| **Alerte d'éruption** | dessinée avant les vapeurs et les unités : un ennemi situé derrière l'emplacement la cache | 2,5 % des images d'éruption, 12 missions | faible |
| **Marques au sol des unités** (ombre, givre, auras) | dessinées avec leur unité : celles d'une unité devant débordent sur les pieds de l'unité derrière | 23,2 % des images, 193 missions, 145 pixels au plus | faible |
| **Décors** | une unité derrière déborde sur la pièce ; l'anneau de portée et le losange passent sur les arbres, rochers et ruines ; le drapeau passe sous une pièce plus éloignée | unité : 47 missions, plus grand ennemi seulement, 96 pixels au plus ; anneau : 42 missions ; drapeau : 77, 101, 158 ; losange : 3 et 13 | faible |
| **Projectiles en vol** | passent devant tout, même devant un défenseur ou un rocher plus proche | 3,1 % des images, 179 missions | faible |
| **Cor d'alarme, âmes, explosions volatiles, remous, éclatement du Golem, amas de l'Éboulement** | passes fixes avant ou après les unités | 22, 3, 5, 16, 4 et 7 missions | faible |
| **Braises** | leur tri compte encore la levée de naissance au lieu de l'appui | aucun écart visible sur 17 images | nulle à ce jour |

![Forteresse](essais/audit_profondeur_v0286/Forteresse.png)

![Devant et derrière](essais/audit_profondeur_v0286/Forteresse_devant_derriere.png)

![Éliminations](essais/audit_profondeur_v0286/Eliminations.png)

![Impacts](essais/audit_profondeur_v0286/Impacts.png)

![Éruptions](essais/audit_profondeur_v0286/Eruptions.png)

![Décors](essais/audit_profondeur_v0286/Decors.png)

![Projectiles](essais/audit_profondeur_v0286/Projectiles.png)

![Autres effets](essais/audit_profondeur_v0286/Autres_effets.png)

## À garder à plat

Les vapeurs toxiques et les volutes du Drain d'âmes sont des nappes posées sous les silhouettes (habillages validés le 24 novembre). Les trier les ferait passer sur les unités placées derrière et brouillerait le combat : proposition de les garder en calques au sol, à confirmer par le porteur. [Planche](essais/audit_profondeur_v0286/Nappes_et_marques.png).

## Ce que la correction changerait à l'écran

- **Lisibilité près de la forteresse** : calcul sur les silhouettes, deux factions. Un ennemi ordinaire n'est jamais caché entièrement ; il l'est à moitié au plus sur 0,4 case, dans 24 missions. Les plus petits (Braises) peuvent l'être presque entièrement sur 0,5 case au plus, dans 34 missions. Leur barre de vie suit. Un défenseur est caché à 24 % au plus (119 et 180).
- **Forteresse** nette pendant la tempête, la brume, le drain d'âmes et les vents, comme les unités.
- **Projectiles** : une flèche passerait derrière un défenseur ou un rocher plus proche.
- Aucune règle de combat, aucune valeur ne change : rendu seulement.

## Hors de la règle, remarqué

- Les mots « ENTRÉE » (86 cartes à une seule entrée) et « FORTERESSE » sont dessinés sous les unités, alors que les étiquettes d'entrée des autres cartes sont au-dessus.

## Limites

- Les écarts du combat sont relevés toutes les 0,83 s, sur une seule graine et une seule composition par mission et par faction. Une situation rare peut manquer ; les âmes (44 images), le Golem (66) et les Braises (17) sont peu représentés.
- La foule et le plus grand ennemi sont placés par l'audit sur toute la route : c'est une borne haute, plus grande que ce qu'une vague montre.
- Toutes les images ont été comparées au pixel ; seules les plus écartées de chaque famille ont été regardées une par une.
- Écrans hors du plateau (menus, miniatures, atelier des routes) non contrôlés.
- Aucun essai en jeu par le porteur à ce stade.
- Scripts de l'audit : `C:/Projet/.tools/copieprof/` (hors dépôt).
