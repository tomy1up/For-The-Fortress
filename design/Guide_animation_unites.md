# Guide d'animation des unités

Document de travail commun à **Claude Code** et à **Codex**, demandé par le porteur le 22 décembre 2026. Il rassemble l'expérience de la marche du Guerrier orc, première unité animée et adoptée (« Oui, on garde »), pour que les suivantes aillent vite et sans accroc.

**Règle de vie de ce fichier.** C'est le seul endroit où cette expérience est consignée. Chaque nouvelle unité y ajoute une ligne au [journal](#9-journal-des-unités). Chaque problème inconnu entre dans le [registre](#6-registre-des-problèmes), avec sa cause et son remède, avant de passer à l'unité suivante. Un remède qui peut être fait par l'outil va dans l'outil, et le registre le dit. Claude Code et Codex peuvent tous deux le compléter ; Codex le fait dans sa branche.

![Peinture à gauche, marche en jeu à droite, dans les quatre directions](unites_3d/enemy.horde.warrior/dessin_et_marche.jpg)

*L'étalon : à gauche, les peintures ; à droite, quatre poses de la marche, à la même échelle. De haut en bas : sud-est, sud-ouest, nord-est, nord-ouest.*

## 1. La méthode en bref

**Le dessin vient des peintures de Codex. La 3D ne fournit que le mouvement.** C'est la leçon principale : un modèle 3D rendu n'a jamais redonné la peinture, malgré quatre tentatives.

1. Codex peint l'unité dans ses quatre vues de jeu : sud-est et sud-ouest (de face), nord-est et nord-ouest (de dos).
2. Tripo fabrique un modèle 3D à partir des vues de face, de profil et de dos. Il donne les proportions du squelette et le relief du tronc.
3. Une marche de référence, libre de droits, fait bouger ce squelette.
4. Les peintures sont découpées en pièces (tête, buste, jupe, bras, avant-bras, mains, arme). Chaque pièce est portée par son os.
5. Les jambes sont refaites en volume, avec hanche, genou, cheville et orteils, puis peintes aux couleurs relevées dans la peinture.
6. Le contour et les traits entre les pièces sont retracés à épaisseur constante.
7. Le même pied se pose au même moment dans les quatre directions : le pas continue dans les virages.

**Cohérence physique : règle du porteur, 22 décembre 2026.** « Mon orc qui a une hache en main droite ne doit pas l'avoir en main gauche après un virage, il doit garder sa cohérence physique intégrale durant toute sa présence. » Aucune vue n'est donc le miroir d'une autre. L'arme, le bouclier, les sangles, les cicatrices et l'attitude restent du même côté du corps dans les quatre directions.

**Un corps organique : règle du porteur, 22 décembre 2026.** « Les unités sont organiques, elles doivent donc répondre à un cahier des charges logique, tel qu'une structure "humaine" […] prends du recul sur la structure de l'unité que tu régénères afin de challenger le résultat. » **`ANATOMIE ok=True` ne veut pas dire que le bras est juste.** L'outil vérifie l'ordre et la place des pièces, pas leur forme : il a accepté un poing de face vissé sur un brassard de profil. Seul le regard, en gros plan et à côté du modèle 3D (`modele_VUE.png`), en juge. Avant d'animer, et avant de montrer, chaque vue passe ce [cahier des charges](#cahier-des-charges-du-corps) en entier, pas seulement l'endroit signalé.

**La chaîne tient en quelques commandes**, dans `prototype/tools/animation_3d/` :

| Commande | Ce qu'elle fait | Temps mesuré |
| --- | --- | --- |
| `python unite.py nouvelle ID "Nom"` | Crée le dossier de l'unité | immédiat |
| `python unite.py modele ID SOURCE.glb` | Allège le modèle de Tripo, rend ses vues quadrillées | 10 s |
| `python unite.py jambes ID SOURCE.glb` | Prend la jambe entière de l'unité dans son modèle de Tripo (facultatif, étape 4 bis) | 10 s |
| `python unite.py pieces ID` | Fabrique la carte des pièces à partir de points, si Codex ne l'a pas livrée | 2 s |
| `python unite.py pose ID` | Squelette, découpe, pose fixe comparée à la peinture | 10 s |
| `python unite.py essai ID` | Huit poses par vue, pour régler | 37 s |
| `python unite.py tout ID` | Quarante-huit poses, planches, contrôles, images et vidéo | 195 s |
| `python unite.py foulee ID` | Refait les jambes seules sur un corps déjà rendu par `tout`, puis planches et contrôles ; `marche` et les peintures ne doivent pas avoir changé | 3 min |
| `python unite.py installer ID` | Copie dans le jeu, importe, valide | 19 s |
| `python unite.py combat ID` | Trois secondes de combat à 60 images/s, bureau caché | 57 s |

L'identifiant est celui du jeu, par exemple `enemy.horde.warrior`. Les réglages propres à une unité sont dans `design/unites_3d/ID/unite.json` ; tout ce qui n'y figure pas vient de `defauts.json`, c'est-à-dire de l'orc. Les rendus vont dans `C:\Projet\.tools\animation_3d\ID\`, hors dépôt.

**Preuve de fidélité** (22 décembre 2026) : la chaîne a été réécrite, puis rejouée sur l'orc. Elle recouvre la version adoptée à 99,2 % (minimum 99,0 % sur 96 images), avec la même foulée, le même appui et la même taille. Dans le jeu, les planches sud-est et nord-est sont celles que le porteur a adoptées ; la sud-ouest (peinture de Codex) et la nord-ouest sortent de cette chaîne.

### Cahier des charges du corps

Valable pour Codex quand il peint, pour Claude Code quand il découpe, compose ou anime. « Outil » : vérifié par `anatomie.py` à chaque `pose`. « Œil » : à regarder sur `anatomie.png`, le squelette posé sur les quatre peintures.

| Règle | Vérifié par |
| --- | --- |
| **La chaîne du bras est continue** : épaule, biceps, coude, avant-bras, poignet, main. Aucune pièce détachée, aucun saut | Outil |
| **La main est au bout de l'avant-bras**, dans son prolongement, jamais à côté ni en arrière | Outil |
| **La main est vue sous le même angle que son avant-bras.** Avant-bras de profil : on voit la paume ou le dos de la main, et le poignet. Avant-bras de face : le poing cache tout | Œil |
| **Le poignet se voit** entre le brassard et les doigts ; le brassard ne sort jamais du pouce | Œil |
| **Le coude se lit** : un pli en dedans, une pointe en dehors, le brassard dans l'axe de l'avant-bras | Œil, à côté du modèle 3D |
| **Ce qui est plus près de l'œil passe devant.** Avant-bras qui vient vers l'œil : la main cache le poignet. Avant-bras qui s'éloigne : le poignet cache la main | Outil |
| **Une vue opposée donne la silhouette, pas la profondeur.** Ce qui était derrière de dos passe devant de face | Outil, œil |
| Les doigts passent devant le manche, le pouce du côté du poignet | Outil pour les doigts, œil pour le pouce |
| **Le bras garde la même attitude dans l'espace** quelle que soit la direction : levé devant, il reste levé devant | Outil |
| Coude et poignet restent dans une flexion possible (150° et 70° au plus) | Outil |
| L'arme est dans la même main partout | Outil |
| **L'épaule est accrochée au tronc, au bon endroit** : même bord extérieur et même hauteur que l'épaule lointaine peinte par Codex dans la vue voisine, à 6 px près, et au même endroit du buste dans toutes les poses | Mesure à la main, œil |
| L'épaule est ronde ; le biceps et l'avant-bras ont un muscle, pas un tube | Œil |
| Les deux bras ont la même longueur et la même épaisseur, en tenant compte du raccourci | Œil |
| Une main gauche ne devient pas une main droite : jamais de main retournée seule | Œil |
| Le brassard entoure l'avant-bras : ses bandes sont en travers de l'os | Œil |
| Les genoux plient vers l'avant, les pieds pointent dans le sens de la marche | Contrôles des jambes, œil |

## 2. Qui fait quoi

**Le porteur** choisit l'unité, juge le rendu et décide de l'adopter. Il a donné un **accord permanent pour Tripo** (28 décembre 2026, voir l'étape 2).

**Codex** fournit les peintures, les vues de construction et, si possible, la carte des pièces. Il juge la ressemblance.

**Claude Code** fait le modèle, le squelette, la découpe, les jambes, les réglages, les contrôles, l'intégration et la publication.

### Pratiques de Codex

- **Les quatre peintures sont la source, pas une référence.** Chaque pixel visible du haut du corps en vient. Un défaut de peinture se verra 48 fois.
- **Le même corps dans les quatre vues.** Ne jamais retourner une vue pour en faire une autre. Pour passer de sud-est à sud-ouest, tourner autour du personnage : l'arme reste dans la même main, qui passe derrière le corps ; la sangle part de la même épaule ; les bras gardent la même attitude. Le bras de l'arme se lit en entier : épaule, coude, brassard, poing, même quand le corps en cache une partie. La tête, si elle est symétrique, peut être retournée.
- **Un corps possible.** Suivre le [cahier des charges du corps](#cahier-des-charges-du-corps) dans chaque vue : main au bout de l'avant-bras, devant le poignet quand l'avant-bras vient vers l'œil, derrière quand il s'éloigne.
- **Mêmes teintes dans toutes les vues.** Reprendre les mêmes couleurs de base pour chaque matière. Le dos de l'orc était plus clair que la face (rouge 153, 52, 47 contre 126, 40, 37) et il a fallu le corriger après coup.
- **Attitude naturelle, membres détachés.** Bras écartés du buste, main et arme entières, tête qui ne couvre pas l'épaule plus que nécessaire. Un membre caché par un autre doit être inventé.
- **Une arme rigide est droite.** Manche, bague, fer et pointe sont sur un seul axe, même quand une main cache la jonction. Poser une règle du talon à la pointe dans chaque vue.
- **Contour noir continu** autour de chaque pièce : c'est lui qui rend la découpe automatique possible.
- **Une matière par pièce** quand c'est possible, surtout pour les cuisses et les bottes, dont la palette est relevée automatiquement.
- **Ne rien animer.** Pas de poses de marche, pas de planches : le mouvement vient du squelette.
- **Juger le rendu à côté de la peinture**, même hauteur et gros plan, et nommer la pièce fautive (« avant-bras gauche, vue de dos »).

### Pratiques de Claude Code

- **Comparer à la peinture avant de montrer quoi que ce soit.** Ouvrir `dessin.png`, puis les `poses_VUE.png`, `jambes.png` et la vidéo. Si l'écart saute aux yeux, corriger sans demander de valider. Comparer deux de ses propres essais entre eux ne prouve rien.
- **Regarder chaque pose en se demandant si ce corps est possible.** Les mesures ne voient ni une cuisse tordue ni une botte qui sort de la jupe.
- **Ne pas corriger seulement l'endroit entouré.** Un retour du porteur montre un symptôme. Reprendre tout le membre, puis tout le corps, dans les quatre vues, avec le cahier des charges, avant de montrer à nouveau.
- **Image fixe d'abord, animation ensuite.** Une pose fixe ratée ne se rattrape pas en mouvement.
- **Ne pas retoucher ce que le porteur a validé.** Pour l'orc, le haut du corps validé est resté identique pendant toute la reprise des jambes.
- **Remettre la méthode en cause après deux refus du même ordre**, au lieu d'enchaîner les corrections. Trois tours de dessin pose par pose ont été perdus ainsi.
- **Montrer peu, au bon moment** : une planche comparée à la peinture, puis une vidéo en jeu. Dire ce qui n'est pas vérifié.
- **Changer de nom de sortie** (`--sortie essai2`) pour garder l'essai précédent, et vérifier que l'image a vraiment changé après un réglage.

## 3. Dérouler une nouvelle unité

### Fiche de contrôle : ce qu'il faut couvrir

Tirée des retours du porteur sur l'orc. À recopier dans la passation au début d'une unité, puis à cocher. Une case qui ne peut pas être cochée arrête l'étape ; elle ne se reporte pas à la suivante.

**Avant de commencer**
- [ ] La morphologie est couverte (étape 0) ; sinon, dire au porteur ce qui sera essayé pour la première fois.
- [ ] Les **quatre** vues sont commandées à Codex, avec les cartes des pièces et les trois vues de construction. Aucune vue n'est laissée « à composer ».

**À la livraison de Codex, avant tout réglage**
- [ ] Même hauteur de personnage et semelles sur la même ligne dans les quatre vues (orc : 493 px, à 1 px près).
- [ ] Mêmes teintes par matière que la vue sud-est ; même façon de peindre les ombres, sans facettes dans une vue et dégradés dans une autre.
- [ ] Arme, sangles, boucles et accessoires du même côté du corps dans les quatre vues ; rien ne disparaît sans raison d'une vue à l'autre.
- [ ] **La tête de l'arme tourne avec le corps** : une arme à deux faces (marteau, hache) ne présente pas la même face à l'écran quand le personnage change de direction (Brise-remparts : même face en sud-est et en sud-ouest). Placer dans les quatre vues la direction de l'avant du personnage et celle de la tête de l'arme : l'écart entre les deux doit être le même partout. Sinon, faire repeindre la vue par Codex avant de rendre la marche ; le porteur l'a refusé deux fois sur le Brise-remparts (nord-est le 24 décembre 2026, sud-est le 26). Pour calculer l'angle attendu, prendre la caméra de la chaîne (8° de plongée, personnages peints presque de face), pas les 30° du plateau.
- [ ] **L'arme garde son sens par rapport à la marche.** Noter dans chaque vue vers où elle pointe : une épée qui pointe devant pointe à droite en sud-est et en nord-est, à gauche en sud-ouest et en nord-ouest. Deux vues opposées (sud-est et nord-ouest, sud-ouest et nord-est) montrent toujours des sens opposés à l'écran (Garde royal, sud-ouest : lame vers l'arrière). Une arme tenue droite vers le haut n'a pas ce problème.
- [ ] **Bouclier et arme gardent leur taille** d'une vue à l'autre : mesurer leur hauteur, rapportée à celle du corps (Garde royal : bouclier 20 % plus petit de dos en nord-est, 10 % en nord-ouest).
- [ ] **L'arme est droite** : mesurer la pente du manche et celle du fer **séparément**, dans chaque vue ; elles sont égales à 3° près. Mesurer d'un bout à l'autre cache la cassure (Capitaine humain : manche à 3°, fer à 20°, vu par le porteur).
- [ ] **Le buste entier est tourné comme la tête** : l'épaulière lointaine est nettement plus petite que la proche, dans les quatre vues (Capitaine humain, sud-ouest : presque égales).
- [ ] **Le bassin est tourné comme la tête, du même angle dans les deux vues de face.** Mesurer sur la peinture l'écart entre la boucle de ceinture et le milieu de la jupe : il doit être le même en sud-est et en sud-ouest, de signe opposé (Brise-remparts : 52 px contre 18, relevé par le porteur). Même contrôle de dos avec le pan arrière.
- [ ] **Les pieds tombent sous le buste**, en moyenne sur le cycle, dans chaque vue. Viser moins de 10 px d'écart, sur la case de 1024 px, entre le milieu des pieds et celui de la jupe ; se règle avec `vues.VUE.decale`, écart signé mesuré sur les images de rendu (Capitaine : 8, −14, −16 et −28). `controles.py` alerte au-delà de 32 px, le plus grand écart d'une unité adoptée (Colosse, nord-ouest, 31 px).
- [ ] **Aucun jour dans le corps, dans les 48 poses de chaque vue** : le décor ne se voit jamais entre la barbe, le flanc et le bras. Regarder surtout les poses où le bras lointain s'écarte le plus.
- [ ] **Le trait des jambes rejoint le tissu** : regarder, agrandies cinq fois, les poses où une jambe passe derrière la jupe ou le tabard, dans les quatre vues. Ni entaille, ni miette de couleur isolée (Capitaine humain, relevé par le porteur).
- [ ] **Le genou levé reste rond** : regarder les poses où chaque genou est au plus haut, **de dos surtout**. Aucun bord droit ni en biseau sur la cuisse, la genouillère ou le bout de la botte (Capitaine humain, relevé par le porteur).
- [ ] **Aucune miette de fond là où deux membres se frôlent** : `poches.py UNITE SORTIE` liste les petites poches enfermées dans le personnage. Regarder celles de moins de 150 px, dans la **planche du jeu** agrandie onze fois : l'image de 1024 les montre nettes, la planche en fait un pixel verdâtre qui clignote. Une poche entre les jambes qui se croisent est normale si elle a son contour complet.
- [ ] **Aucun membre coupé net quand il balance** : `python decouverts.py UNITE SORTIE` (environ 20 s) mesure ce que chaque pièce découvre de sa partie inventée, et écrit `decouverts.png`. Regarder toute la planche, pas seulement les lignes « A REGARDER » : une grande surface découverte à l'intérieur du corps ne donne pas sur le vide et peut être laide (Colosse, relevé par le porteur). Une pièce signalée peut être bonne : le Colosse garde un avant-bras à 16 px, avec son contour.
- [ ] Chaque bras se suit de l'épaule au poing : épaule ronde qui sort du torse, emmanchure, biceps, coude, brassard, poignet, main.
- [ ] **Chaque pied est vu du bon côté** : de dos, le pied avancé montre son talon et sa pointe s'éloigne ; la semelle ne se voit que sur le pied arrière, talon levé. De face, c'est l'inverse. Un pied faux ne passe pas dans le jeu, car les jambes sont refaites en volume, mais il se signale au porteur et à Codex (Colosse, nord-ouest).
- [ ] La carte des pièces couvre exactement la silhouette, en aplats, avec les seules couleurs du tableau.
- [ ] Un défaut trouvé ici est renvoyé à Codex tout de suite, en nommant la pièce et la vue.

**Pose fixe**
- [ ] `place` : ceinture et jupe calées sur le squelette, dans **chaque** vue. Une vue nouvelle n'hérite pas du calage de sa voisine.
- [ ] `statique` : chaque os passe dans son membre peint, coude et poignet compris (`orientation.py`).
- [ ] `ANATOMIE ok=True`, et `fixe/VUE/image_01.png` redonne la peinture.

**Marche**
- [ ] Huit poses regardées en gros plan, une articulation à la fois : épaule, coude, poignet, hanche, genou, cheville. Découper le même carré dans la peinture et dans les huit poses, côte à côte, pour **chaque bras de chaque vue** : une planche entière ne montre pas ces défauts.
- [ ] L'épaule reste au même endroit du buste ; aucun trou, aucune bosse, aucun trait noir à l'intérieur d'un membre.
- [ ] Jambes possibles, talon puis pied à plat puis pointe, pas égaux.
- [ ] Au passage, quand une botte recouvre l'autre, les deux pieds se distinguent encore : bordure, ombre ou contraste (réserve de Codex sur le Fantassin, nord-ouest).
- [ ] **Les quarante-huit poses regardées une par une, dans les quatre vues, jambes agrandies** (demande du porteur, 25 décembre 2026 : « par pitié vérifie bien la cohérence physique des démarche frame par frame »). `python cycle.py IMAGE.png ID:SORTIE VUE 270,520,780,900 0.58 8` met les 48 poses côte à côte ; agrandir tout doute avec le même outil. Suivre chaque jambe de la jupe au pied : la cuisse sort par le **bas** de la jupe, jamais sur le côté ; aucun morceau isolé contre le vide ; chaque reste de cuisse a son contour ; l'anneau de cheville garde sa largeur quand le talon se lève ; aucun pli ne tache le dessus du pied. Des poses choisies ne suffisent pas : six présentations ont été refusées ainsi.
- [ ] `python coupes.py ID SORTIE` : débord de la cuisse à côté de la jupe, et filets isolés. Il oriente le regard, il ne le remplace pas : il n'a vu ni l'anneau avalé ni le reste sans contour. Puis `CONTROLES ok=True`.
- [ ] Les 48 poses regardées une dernière fois, corps entier, sur les **planches installées** (`cycle.py` sans SORTIE).

**En jeu**
- [ ] Combat filmé avant et après un virage, dans les **quatre** directions (missions 41 et 62) : même main, même épaule, même taille, même teinte.
- [ ] Lisible à la taille du jeu et au zoom ×2, à vitesse ×1 et ×2.
- [ ] Dans un groupe serré, le survol désigne la bonne unité : l'animée et ses voisines.

**Avant de montrer au porteur**
- [ ] La planche place le rendu à côté de la peinture, à la même hauteur, avec un gros plan de l'endroit délicat.
- [ ] Le corps entier a été revu, pas seulement l'endroit signalé la fois précédente.
- [ ] Le message dit ce qui n'est pas vérifié, et n'appelle rien « juste » sur la seule foi des chiffres.

### Essai non retenu : tirer les quatre vues du modèle Tripo

**Non retenu par le porteur** pour le Bouquetin, le 28 décembre 2026, sur les dessins à l'arrêt : « Non, attendre Codex ». Il n'a pas donné de raison. **Quand il manque une vue, on attend la peinture de Codex** ; le modèle Tripo reste un repère d'angle et de volume, jamais le dessin du jeu. Ne pas reproposer cette méthode sans élément nouveau ou demande du porteur.

Ce qui avait été essayé, Codex n'ayant plus de quota : tirer les vues d'un seul modèle fait à partir de l'illustration. Un rendu du même genre avait déjà été refusé pour l'orc (section 7). Planches : `design/unites_3d/enemy.neutral.ibex/references/essai_*.png`.

1. **Modèle** : une image, H3.5, 300 000 polygones, deux textures (avec et sans « Supprimer l'éclairage »).
2. **Trait peint retiré** : sombre sur la texture peinte et clair sur l'autre, c'est un trait. Il n'est juste que sous l'angle de l'illustration : tourné, il raye l'échine et les cornes. Les plis dessinés sur les flancs et le visage restent.
3. **Tête redressée** : le modèle regarde de côté, comme l'illustration. Rotation progressive du cou, 26°.
4. **Trait retracé** à chaque vue, au contour et aux ruptures de profondeur, **surtout vers l'intérieur** : Tripo modèle l'animal trait compris, un trait ajouté dehors épaissit les pattes et les sabots.
5. **Teintes** ramenées à la moyenne et à l'écart de l'illustration, cornes et robe séparément.
6. **Caméra** : hauteur 19,7°, tour 35°, soit la pente de 13,3° des autres unités sans raccourcir le corps.

Mesures dans la pose de l'illustration, à la même hauteur (802 px) : largeur 766 contre 752, sabots 88 à 92 px contre 81 à 84, bas des pattes 1 à 16 % plus large selon l'endroit. Restaient à finir : dos de l'oreille gauche trop sombre au nord-ouest, quelques bords de mèches irréguliers. La marche n'a pas été essayée. Scripts : `C:/Projet/.tools/animation_3d/enemy.neutral.ibex/` (`prepare.py`, `nettoie.py`, `finition.py`, `moteur.py`, `montre.py`).

### Quand Codex n'est pas disponible

Demande du porteur, 23 décembre 2026 : « si tu peux faire sans lui fait, sinon mets de cote dans le document pour lui transmettre les instructions », puis « si tu bloques sur une unité et que c'est finalement que Codex qui pourrait résoudre ce problème, ne fait pas de forcing et passe sur une autre unité ».

- **Faisable par Claude Code**, dans `references/retouches.py`, à partir des peintures de Codex : déplacer, tourner ou agrandir un objet déjà peint, refaire son trait, compléter une matière unie, dessiner une partie cachée, une bande dorée ou un petit poing.
- **À laisser à Codex** : un visage, un buste vu sous un autre angle, un bras entier, une vue manquante, une arme à refaire.
- Garder les originaux dans `references/peinture_VUE_codex.png`, sans jamais les modifier. Le script repart toujours d'eux.
- Après deux essais sans résultat propre en gros plan, arrêter, écrire la commande dans `ECHANGES_CLAUDE_VERS_CODEX.md` et passer à une autre unité.
- Dire au porteur ce qui est retouché, et le faire relire par Codex à son retour.

**Retoucher une peinture.** Les fonctions sont dans `prototype/tools/animation_3d/retouche.py` ; `design/unites_3d/enemy.horde.guard/references/retouches.py` est l'exemple à copier (`python retouches.py se` ne refait qu'une vue).

| Besoin | Fonction |
| --- | --- |
| Isoler un objet peint, zone par zone | `region(peinture, points, seuil)` : seuil 66 pour une unité claire, 42 pour une unité sombre, 30 à 34 pour un bois ou un cuir presque noir |
| Le retirer sans laisser son contour | `sans(peinture, masque, trait, seuil)` |
| Le remettre ailleurs, tourné, agrandi | `axe(de, vers, long, (direction, rotation), miroir, taille)` puis `deplace(peinture, masque, matrice)` : le trait est refait à l'épaisseur des autres |
| Continuer une matière sous un autre objet | `etend(peinture, masque, sigma)` |
| Dessiner un bord, un pli, une planche | `Morceau` : `plein`, `trait`, `image` |

- **Prendre la main d'une autre vue** plutôt que d'en dessiner une : la main droite vue côté paume en nord-ouest sert en sud-ouest, tournée et agrandie, jamais retournée (Garde noir). Seul un objet symétrique, comme une épée, peut être mis en miroir.
- **Sens des rotations** : un angle positif tourne dans le sens des aiguilles d'une montre à l'écran. Après `miroir`, contrôler sur l'arme entière que pommeau, garde et lame sont sur la même ligne (Garde noir : 26° d'écart au premier essai, vu en gros plan).

### Ce que le porteur regarde

Ses remarques sur l'orc, dans l'ordre où elles sont tombées. Se les poser à sa place évite un aller-retour.

| Ce qu'il a dit | Ce qu'il faut vérifier avant lui |
| --- | --- |
| « clairement pas fluide » | Vidéo à 60 images/s, raccord compris ; ce qui ne bouge pas reste identique d'une pose à l'autre |
| « je veux le mien », « compare TOUJOURS avec le modèle initial » | Peinture et rendu côte à côte : visage, carrure, traits, matières |
| « manque clairement de trait marqué » | Contour et traits intérieurs aussi forts que sur la peinture |
| « être bien plus propre dans les finitions » | Bords de tissu, sangles, bottes, en gros plan |
| « regarde toi-même, ça n'est pas possible » | Jambes : chaque pose est-elle celle d'un corps réel ? |
| « une hache en main droite ne doit pas l'avoir en main gauche après un virage » | Les quatre directions, avant et après le virage |
| « le bras n'a pas une structure naturelle » | Bras suivi de l'épaule à la main, à côté du modèle 3D |
| « ta main est derrière le poignet » | Ordre des pièces selon que l'avant-bras vient ou s'éloigne |
| « sa jonction buste/épaule me paraît éloignée de son axe » | Attache de l'épaule, fixe et en marche |
| « le pied gauche en montée est déjà pas cohérent » (Colosse, sur la peinture) | Chaque pied, un par un, dans les quatre peintures : talon ou semelle visible du bon côté |
| « attention la hache est tordue » (Capitaine, sur la peinture) | Une règle du talon à la pointe : manche et fer sur le même axe, dans chaque vue |
| « bof toujours pas parfait » | Plusieurs refus au même endroit : la source est en cause, pas le réglage. La redemander |

### Étape 0 : vérifier que la méthode convient

| Morphologie | État |
| --- | --- |
| Humanoïde à deux jambes, avec jupe, tunique courte ou pantalon | Couvert. Éprouvé sur l'orc, le Fantassin et le Colosse (massif, armure à pointes, bottes d'acier) ; variantes sans jupe, sans arme et sans revers de botte essayées techniquement le 22 décembre |
| Bouclier au bras gauche | Pièce `bouclier`, réglage `bras_bouclier` (étape 6), bouclier peint en entier pour les vues de dos. Éprouvé sur le Garde royal, adopté par le porteur le 23 décembre |
| Arme dans la main gauche | Prévu par l'outil (réglage `attaches`), pas encore éprouvé |
| Arme à deux mains | Prévu par l'outil depuis le Capitaine humain : réglage `deux_mains` (étape 6) |
| Arc | Non éprouvé : la corde et la main qui la tire bougent l'une par rapport à l'autre |
| Cape | Pièce `cape` : derrière les jambes (Garde noir), ou devant elles et sur tout le dos (`cape_devant`, Chef de guerre orc) (étape 6) |
| Robe longue | Non éprouvé : la jupe suit les cuisses, une robe les cacherait |
| Quadrupède | Autre outil, `quadrupede.py` (étape 0 bis). Éprouvé sur le Sanglier sauvage : trot, quatre vues, adopté par le porteur le 26 décembre 2026 (« Oui, on le garde ») après un refus et trois reprises de l'arrière-train |
| Crabe, golem, engins | Non couvert |

### Étape 0 bis : un animal à quatre pattes

**Commande à Codex : une vue d'abord, jugée à l'arrêt par le porteur.** Les deux marches de l'Ours ont été refusées le 26 décembre 2026, la seconde avec ces mots : « je pense que c'est le modèle de Codex qui ne va pas ». Le corps avait perdu 24 à 32 % de sa longueur par rapport à l'illustration, le pied arrière environ 40 %. Aucun réglage de marche ne rattrape cela : dix rendus ont été faits sur un dessin que le porteur n'avait jamais vu seul.
1. Commander `peinture_se` seule, **à partir de l'illustration du jeu**, inclinée selon la pente (`references/correction_ours.png` montre le gabarit, à refaire pour chaque animal). Ne changer que l'angle et la place des pattes.
2. La mesurer contre l'illustration, à la même hauteur : longueur du corps, longueur du pied, épaisseur de la patte au-dessus du pied, part de la tête. Au-delà de 10 % d'écart, la renvoyer sans l'animer.
3. **La montrer au porteur à côté de l'illustration.** Les autres vues, les dessous et l'animation attendent son accord. Ours : accepté du premier coup le 26 décembre 2026 (« Oui, c'est lui »), à 1 % près sur la longueur et le pied.
4. Comparer aussi les teintes. Codex avait tiré le pelage vers le roux ; une seule transformation linéaire des couleurs, calée sur les huit teintes appariées des deux dessins, l'a corrigé sans toucher au trait. Une correction par clarté seule tache le museau et les griffes.
5. Essayer les pattes proches en huit poses, sur un corps provisoire, avant de commander la suite. Une patte peinte au bout de son pas convient si le coude ou le genou reste plié : `decal` recentre la foulée (Ours : avant -150, arrière 70 à l'essai) et l'extension reste à 0,93 au plus.
6. Commander alors `dessous_*` (**corps seul, sans aucune patte**) et `loin_*` (pattes éloignées entières) pour cette vue, l'animer, et la montrer en mouvement. Les trois autres vues viennent après.
7. **Commander les trois autres vues d'après la vue acceptée**, jamais d'après un autre animal ni un ancien dessin. `enemy.neutral.bear/references/reperes_trois_vues.png` sert de modèle : les quatre appuis de la vue acceptée, tournés vers chaque direction, et la place du corps en gris. Contrôle : le même calcul redonne la vue acceptée (18 px d'écart au plus sur l'Ours). Script : `C:/Projet/.tools/animation_3d/enemy.neutral.bear/reperes_trois_vues.py`.
   - **Une échelle qui tient dans la toile.** De dos, l'animal monte vers le fond : au calibre du sud-est, l'Ours frôlerait le haut et le bas de la toile, et le peintre le tasserait. Demander ces deux vues à 90 %, avec les longueurs déjà réduites, puis les remettre à l'échelle au découpage.
   - Les trois peintures d'abord, montrées à l'arrêt au porteur à côté de la vue acceptée ; les parties cachées ensuite.
   - **Essayer aussi ces vues en huit poses avant de commander leurs parties cachées.** De dos, le pied qui avance monte à l'écran : la patte arrière se tasse sous la croupe et l'animal a l'air assis (Ours, vu à l'essai). Remèdes, sans repeindre : cuisse tendue par `retient.corde`, corps relevé d'une trentaine de px, patte arrière reculée (`decal`), et corps caché refermé plus haut que la croupe peinte. Le demander dans la commande du `dessous`.

**Ne plus demander** de pattes d'aplomb ni séparées par du vide, et ne plus donner un autre animal comme repère d'angle : c'est ce qui a tassé l'Ours. Demander des coudes et des genoux pliés, qui gardent de la longueur pour le pas, et les pattes éloignées entières dans une image à part (`loin_*`). Restent valables, d'après les corrections du porteur sur le Sanglier : croupe et cuisse d'une seule masse, patte éloignée derrière la croupe, ventre d'un seul trait. Un modèle Tripo n'est pas nécessaire. Les vues `dessous_*` (la même peinture sans les pattes proches) ont servi pour la première fois sur l'Ours : **elles remplacent presque tout le travail de complément** (`pieces`, `aplats`, `traits`, `bas`). Trois points à préciser dans la prochaine commande, chacun a coûté des reprises :
- le dessous ne garde **aucun reste de contour** des pattes proches, ni ombre portée à leur emplacement : la fourrure et sa teinte continuent, sans marche au bord de l'ancienne patte ;
- sous la queue, les deux cuisses se touchent **sans trait ni jour** ;
- menton et collerette restent entiers.

Les étapes 4 à 8 ne s'appliquent pas. La peinture entière reste à l'écran : elle est découpée en couches (queue, pattes éloignées, tronc, pattes proches, tête), et chaque patte est une peau continue tirée par un squelette calculé. Ni jambes en volume, ni modèle 3D dans le rendu.

1. **Peintures** : quatre vues réelles, regard vers le chemin, les **quatre pattes entières, écartées et à plat**, contour fermé. Une patte presque cachée oblige à la composer (Sanglier, nord-est : avant éloignée). Les vues de gauche sont travaillées retournées par l'outil, puis remises à l'endroit : ce n'est pas un miroir de la vue de droite. Dans ces deux vues, les coordonnées de `unite.json` sont celles de la peinture retournée, et la patte **proche est la gauche** (`avant.L`, `arriere.L`).
   - **Comparer la posture des vues entre elles, dès les peintures reçues**, avec un mannequin 3D. Reporter les points de la vue de face (pieds, garrot, croupe, oreilles, museau, queue) en avance, côté et hauteur, avec la `camera` de `unite.json` ; y poser des volumes simples, vérifier leur contour sur la vue de face, puis les tourner de dos. Superposer la peinture de dos : tout écart de plus de 50 px se règle avant de commander les calques. Comparer chaque vue à sa seule peinture ne montre rien (Loup, 27 décembre 2026 : garrot 200 px trop bas de dos, tête 200 px trop loin). Script : `C:/Projet/.tools/animation_3d/enemy.neutral.wolf/gabarit_dos/mannequin.py`.
   - **Contrôler les appuis avant tout le reste.** Relever les quatre pieds de chaque vue : 1 avant proche, 2 avant éloignée, 3 arrière proche, 4 arrière éloignée. Ils forment un parallélogramme : l'écart 1→2 a la longueur et la direction de l'écart 3→4, et l'écart 3→1 a la même longueur en nord-est et en nord-ouest, comme en sud-est et en sud-ouest. Une vue qui s'en écarte montre une patte en plein pas, ou un corps vu sous un autre angle. **De dos, l'avant éloignée se voit sous le ventre, entre l'avant proche et l'arrière proche, jamais devant le poitrail** (Loup, première livraison, 26 décembre 2026 : 290 px d'écart en nord-est ; Sanglier en nord-est, jamais relevé). Dessiner le cadre reçu et le cadre voulu pour Codex : `enemy.neutral.wolf/references/appuis_dos.png` sert de modèle.
2. **`unite.json`**, bloc `quadrupede` ; copier celui du Sanglier. `python quadrupede.py zones ID` numérote les aplats, `loupe` donne les coordonnées. Par vue : `pieces` (zones, `contour` de la patte dans la fourrure, `coupe` au-dessous de laquelle elle quitte le tronc, `fondu_y`), `os` (cinq points par patte : épaule ou hanche, coude ou genou, poignet ou jarret, boulet, sabot), `attache` (haut de patte solidaire du tronc), `dessous`, `traits` et `aplats` (parties cachées, à compléter), `bas`, `retient`, `derriere_contour` (point 3), `camera`, `gains` (teintes ramenées au sud-est). Au besoin : `efface` (un contour par pièce, ou une liste), `retouches` (teinte d'une zone d'une pièce, sans toucher à sa forme), `decal` (avance ou recule une patte d'une vue pour garder l'extension sous 1,1), `jours` (jour minuscule entre deux touffes repliées, rempli d'encre au-dessous de cette surface).
   - **Poser les os au milieu de la patte dessinée**, relevé à la `loupe` à chaque hauteur. Quinze pixels d'écart au genou couchent le canon et cassent la patte en angle vif quand elle part en arrière. Comparer les angles à ceux de la vue déjà acceptée, au même moment du pas.
3. **Le corps d'abord** : la croupe et la cuisse forment **une seule masse**, comme l'épaule et l'encolure. La patte n'est pas un volet posé sur un corps complet. C'est ce que le porteur a refusé au premier essai.
   - **Ordre du dessin** : la patte arrière éloignée passe **derrière** la croupe, dans toutes les vues, de dos aussi.
   - **Pas de fesses** (retour du porteur, 26 décembre 2026) : de dos, la cuisse descend en biais de la base de la queue et **s'affine jusqu'au jarret**. L'entrejambe est un V renversé, jamais un trait horizontal sous deux boules. Juger la silhouette seule, patte avancée et patte reculée, à côté de la peinture.
   - **`retient`** : de dos, `corde` tend l'arrière de la cuisse de la queue au jarret quand la patte avance (`galbe` 0,65 ; vers 0, la cuisse est tendue comme une corde ; au-dessus de 1, elle redevient une fesse). De face, `courbe` trace une croupe ronde de la queue au jarret : le virage est réparti sur toute la longueur, comme dans la peinture. `fin` (25°) règle l'angle d'arrivée au jarret : plus il est grand, plus la cuisse reste pleine. `ligne` garde un bord avec le corps, puis le laisse suivre vers le bas : pour le poitrail seulement. Sur la croupe, elle donne une capsule.
   - **Départ de la courbe** : juste sous l'attache de la queue, avec `attache` et le premier point de `derriere_contour` au même endroit. Plus haut, un jour s'ouvre entre la queue et la croupe ; plus bas, l'attache retient le haut de la cuisse et fait un angle.
   - **Trait au départ** : `contour_vivant` redessine l'encre, centrée sur le trait peint et de même largeur (17 à 18 px sur le Sanglier) ; `pointe` (22) la fait finir en pointe dans le trait peint, sans ressaut.
   - **Pas des pattes arrière, de face** : une patte qui passe loin sous le ventre étire l'arrière de la cuisse. La reculer (`decal` négatif) et raccourcir sa foulée (`foulee` 0,87, à la même vitesse au sol), en gardant l'extension sous 1,1.
   - **Ventre découvert** : après ce recul, regarder ce que la cuisse cachait et y prolonger les ombres peintes (`retouches` du tronc).
   - **`contour_vivant`** : à un pli serré, l'encre peinte se froisse en traits noirs. Elle est ôtée de la peau, puis redessinée après la déformation, d'une épaisseur constante. À utiliser sur la patte éloignée, et au jarret d'une patte arrière proche. `depuis` et `ote` : premier et dernier points où l'encre peinte est ôtée ; faire partir la ligne plus tôt, sous le trait peint, évite un trou clair au raccord. `encre` : la couleur du trait de Codex (relevée : 9, 6, 9 pour le Loup). `net` : zone à désencrer en plus ; `dehors` : bout de peau à effacer hors du contour ; `marge` : 5 s'il reste des points gris.
   - **`pliee` (par patte, facultatif, ajouté pour le Loup)** : une seconde peinture de la patte, coude plié (`pliee_source`). `os` : ses cinq articulations ; `bras` : la part du bras qui suit le squelette ; `poses` : première et dernière poses où elle sert ; `fondu` : durée de chaque bascule. `reperes` : les mêmes points du contour sur la peinture tendue et sur la pliée (seize pour le Loup : coude, avant-bras, talon, orteils, griffes). La faire servir dès que le coude se plie de force, pas seulement pendant le levé.
   - **`derriere_contour`** : le tronc est coupé le long du bord de la patte proche, à chaque pose. Rien ne dépasse derrière la cuisse.
   - **`bas`** : le ventre et le poitrail sont **un seul trait continu**, retracé d'un bout à l'autre sur l'encre mesurée, jamais des morceaux raccordés.
   - **`aplats`** : la fourrure cachée sous une patte ou sous la tête prolonge les teintes voisines, avec un bord courbe. Un aplat rectangulaire se voit dès que la patte s'écarte.
   - Un trait de patte qui se découvre naît en pointe dans la fourrure, comme le trait peint de la cuisse (`complements`, `devant`, `bout`).
4. **`camera`** : `F` est l'avancée à l'écran d'un pas d'une unité, `Z` la hauteur. Se mesure sur les sabots de la peinture, ou se lit sur un modèle Tripo tourné jusqu'à lui ressembler.
5. **Essayer l'allure sur le squelette avant de découper** : seuls `os`, `camera` et `allure` sont nécessaires, et `Patte.tendu` donne l'extension. Une vue de trois quarts raccourcit le pas à l'écran (`F` 0,607 pour le Loup) : à vitesse égale, la foulée réelle est plus longue que de profil. **Mais ne pas changer d'allure pour gagner quelques pour cent** : voir la ligne suivante.
   - **Une démarche déjà approuvée par le porteur est la référence.** Pour le Loup, la marche en jeu, approuvée le 2 novembre 2026, avait été remplacée par un trot, plus facile à calculer. Refus du porteur le 26 décembre 2026 : « la démarche fait moins naturel que la précédente démarche ». Remède : relever l'ancienne marche dans le fichier du jeu et la rejouer sur la nouvelle peinture (`allure.releve`, plus bas), puis montrer les deux côte à côte, à la même vitesse.
   - **Plier la patte de profil, puis remettre la pente du chemin.** Calculée à plat sur l'écran, la patte avant du Loup gardait l'avant-bras vertical et reculait avec le coude, au lieu de s'incliner vers l'arrière. Le calcul de profil et le recentrage des pieds sous le corps ont ramené l'étirement de 1,36 à 1,06.
   **`allure`** : `demi_pas` et `appui` (part du cycle au sol) donnent la foulée. Régler d'abord le rythme : environ 2,7 cycles par seconde à ×1,5 pour le Sanglier ; à 3,4, les pattes battaient trop vite. Garder l'extension sous 1,1.
   **Le corps doit vivre : à régler avant les raccords.** Première marche de l'Ours refusée par le porteur le 26 décembre 2026 : « ca fait pas naturel, on dirait qu'il est coincé, le buste ne parait pas vivant et les pattes arrieres donnent une impression d'être un chouillat trop petite pour un ours ». Les raccords étaient propres, mais la hanche ne bougeait que de 0,5 px à taille de jeu. Mesurer le trajet de l'épaule, du dos, de la hanche et de la tête sur un cycle : moins d'un pixel de jeu ne se voit pas. Réglage de l'Ours : 1 à 3 px pour chacun.
   - `tronc.onde` (px de peinture) : le corps passe d'un côté sur la patte qui porte, du bassin vers les épaules. Ours : 20.
   - `souple` par vue, gestes `epaule` et `hanche` : elles montent quand leur patte porte. `epaule_avance`, `hanche_avance` : elles avancent avec le pas. `ventre` : il suit avec retard. Chaque geste accepte une `phase` et un `va` propres à la vue ; dans les vues de gauche, la patte proche est l'autre : ajouter 0,5 à la phase.
   - L'épaule qui descend pendant que la patte se lève s'ajoute au pli du coude : de dos, 74 px à eux deux déchirent la peau, 53 laissent une encoche, 46 sont propres. Baisser `leve` d'abord.
   - Pied arrière en vol : `pointe` 21 et `pli_sabot` 10. À 30 et 20, l'Ours marchait sur des pointes.
   **Comparer les proportions à l'illustration en jeu avant de découper**, pièce par pièce, à la même hauteur : largeur du pied, masse de la cuisse. `grossit` (par vue et par patte : `large`, `long`) épaissit une patte autour de son axe et l'allonge depuis la hanche, sans repeindre. Ours : 1,24 et 1,12 de face, 1,14 et 1,02 de dos. Après un agrandissement, le `haut` de la patte ne doit plus toucher un contour (il en sortirait en voile) ; `net` arrête ce fondu au bord de la patte.
   **Marche lente d'un animal à pieds plats : réglage de l'Ours**, deuxième version. Le porteur a refusé la marche à cause du dessin ; il n'a rien dit du rythme, donc rien de ce réglage n'est validé. Pattes de 900 px de haut : `demi_pas` 152, `appui` 0,6, `phase` arrière droite 0, avant droite 0,75, arrière gauche 0,5, avant gauche 0,25 : chaque arrière se pose, puis l'avant du même côté, avec toujours deux pattes au sol au moins. Avec `demi_pas` 130 et `appui` 0,66, il faisait 2 pas complets par seconde à ×1,5, trop pour un animal lourd ; à 1,57, la foulée est posée.
   **Réglage de l'Ours sur son nouveau dessin (sud-est), marche acceptée en vidéo par le porteur le 27 décembre 2026 (« Oui, on continue »), puis essayée en combat dans les quatre directions.** `demi_pas` 150, `appui` 0,6, mêmes phases : 1,23 cycle par seconde à ×1,5. Une longue foulée ralentit le pas et suffit à donner du poids. Avant : `leve` 20, `canon` 8, `pli` 8, `pointe` 8, `epaule` 0,35. Arrière : `leve` 34, `canon` 8, `pli` 14, `pointe` 16, `epaule` 0,22. Tronc : `rebond` 6, `bas` -6, sans `onde`. Le corps bouge de 1 à 3 px à taille de jeu : épaule 1,9, hanche 1,7, museau 2,8. Les pattes sont peintes au bout de leur pas : `decal` les recentre (avant proche -130, arrière proche 110).
   - **Croupe de face, dessin à poils longs** : `retient.corde` avec `galbe` 0,75 et `derriere_contour` donnent une cuisse qui tombe droit quand la patte avance. Avec `ligne`, la croupe faisait une boule, puis une bosse : le défaut déjà connu de la capsule. Contrôler les poses où la patte arrière est le plus en avant.
   - **Coude replié vers le corps** : l'encre de l'aisselle et celle de l'avant-bras se croisent en double trait. Deux lignes de `contour_vivant`, une par bord, qui se rejoignent dans le pli ; placer l'os du coude au milieu du dessin.
   - Avant : `leve` 38, `canon` 10, `pli` 20, `pointe` 24, `epaule` 0,42 (l'omoplate avance avec le pas ; sans elle, la patte s'étire). Arrière : `leve` 46, `canon` 10, `pli` 20, `pointe` 21, `epaule` 0,24. Tronc : `rebond` 7, `bas` 19. Tête : `souple`, deux hochements par cycle, 2,6°.
   **Les trois autres vues, une fois la première acceptée (Ours, 27 décembre 2026).** L'allure reste commune ; ces réglages se font par vue.
   - `echelle` 0,9 : une vue peinte à 90 % est agrandie à la lecture. Tous les relevés se font ensuite à l'échelle commune.
   - `hauteur_corps` : hauteur du corps propre à la vue. De dos, -34 au lieu de -6 : sans cela, la croupe s'assoit sur la patte qui avance.
   - `ordre` de dos : pattes éloignées, corps, avant proche, **puis arrière proche**, la plus près de l'œil.
   - **Tête de dos** : elle regarde devant elle. Demander le museau de profil et la truffe, la tête portée comme de face et tournée d'environ 25° vers nous, jamais « la nuque seule ». Quand la tête change de taille ou de place, élargir sa zone `souple` jusqu'à la truffe et aux deux oreilles : trop courte, l'oreille montait de 36 px et la truffe de 9 (image de 1024), la tête se tordait. Comparer les courses à celles d'une vue acceptée. Dans l'axe exact, le crâne cache presque tout le museau. Avant de citer une autre unité en exemple, vérifier que le porteur l'a acceptée : le Loup de dos cité ici avait été refusé. Repère : `references/tete_de_dos.png` de l'Ours.
   - `foulee` 0,8 sur l'arrière éloignée, de dos, avec un `decal` plus en avant (-40 et -50) : partie loin en arrière, cette patte sombre ressemble à une grosse queue. La vitesse au sol ne change pas. `retouches` (`forme`, `teinte_de`) y efface aussi une bande d'ombre peinte en travers du mollet, qui faisait des rayures de raton laveur.
   - **Arrière proche, de dos : recentrer la foulée** (`decal` -90 et -70). Trop en avant, la cuisse se tasse, l'animal a l'air assis et ses griffes touchent la patte avant ; trop en arrière (-120 et -100), la jambe s'étire. Se juge sur la vidéo des quatre vues, pas sur les planches.
   - `phase` 0,5 sur les gestes `epaule` et `hanche` des vues de gauche : la patte proche y est la gauche. De dos, l'avancée de l'épaule et de la hanche s'inverse en hauteur.
   - Croupe : `corde` convient de dos. En sud-ouest, elle faisait un angle ; `courbe` (rayon 40, fin 25) la garde ronde.
   **Découpe avec un « dessous »** (`dessous_source`, copier l'Ours) : la patte proche est ce qui change d'une peinture à l'autre, le corps est le dessous.
   - `proches` : `zone` borne la patte, `haut` la fond dans l'épaule ou la hanche, `bord` y ramène un trait oublié sur le corps. La `zone` s'arrête **avant** le contour de la tête : un éclat de ce contour partait avec la patte.
   - `loin` : `coupe` est la ligne où la patte éloignée entre sous le corps ; au-dessus, elle est prolongée derrière lui, dans `cache` seulement.
   - `loin_source` et `queue_source` (facultatifs, ajoutés pour le Loup) : les deux pattes éloignées seules et la queue seule, peintes entières par Codex, à la même place. Avec `loin_source`, chaque patte de `loin` prend `entiere` (contour de sa zone dans cette image) au lieu de `coupe`, `marge` et `cache` : rien n'est prolongé. Avec `queue_source`, ajouter `queue` à `ordre` et `"queue": {"pivot": [x, y]}` à la vue : elle se balance par `allure.queue`. Vérifié sur le Loup sud-est : aucun raccord visible.
   - `pres_source` (facultatif, ajouté pour le Loup) : les deux pattes proches seules, entières, avec l'épaule et la hanche peintes sous le corps. `zone` prend toute la patte, `haut` l'estompe dans la fourrure. **À demander pour chaque animal à crinière ou à poil long** : découpée dans la peinture, la patte n'a pas de haut, et une coupe droite apparaît dès qu'elle recule. La crinière repasse devant grâce à `tete.contour`.
   - `allure.releve` (facultatif, ajouté pour le Loup) : fichier `.json` d'une démarche existante, à côté de `unite.json`. Il donne le pas, puis, en 48 valeurs, l'avancée, la hauteur et l'angle du canon de chaque patte, et les mouvements de hanche, d'épaule, de tête et de queue. Il remplace `demi_pas`, `appui` et `phase`. Restent à régler : `decal` par patte (place du pied sous le corps, le premier réglage à faire), `tronc.bas`, `epaule`, `canon`, `pli` (1 ou −1, sens du genou) ; un geste `souple` peut suivre une `courbe` relevée.
   - **Essayer la démarche en squelette sur les quatre peintures avant de commander les calques**, et joindre à la commande une planche des hauts de pattes avec leurs coordonnées (`references/hauts_de_pattes.png` du Loup) : le peintre sait jusqu'où aller, et aucune peinture n'est reprise après coup.
   - `sans_trait` (par vue, facultatif, ajouté pour le Loup) : contour du coude dont le trait noir s'efface quand il passe devant le ventre, et reste ailleurs. Sans lui, la patte qui recule a l'air posée sur le corps.
   - **Vues de dos : le genou monte trop** (`geste`, par vue et par patte, facultatif, ajouté pour le Loup). La pente du chemin monte vers l'avant ; appliquée telle quelle au genou, elle met la cuisse à l'horizontale et l'enroule. `genou` dit quelle part de cette pente le genou garde (1 par défaut ; −0,1 à l'arrière et 0,2 à −0,8 à l'avant pour le Loup). `leve`, `canon` et `epaule` règlent la même patte pour cette seule vue, et `hauteur_corps` (par vue) la hauteur du corps. Regarder les poses où la patte proche est la plus avancée.
   - **`demarche_de` (par vue de dos, facultatif, ajouté pour le Loup) : à préférer aux réglages `geste` ci-dessus.** Il reprend la démarche réussie d'une vue de face, articulation par articulation, la pose en 3D (avancée, côté, hauteur) et la montre de dos. `vue` : la vue source, celle que le porteur a validée. `origine` et `ici` : le même point du sol, sous le corps, dans chacune des deux toiles. `cotes` : pour chaque patte, l'écart des cinq articulations à l'axe du corps, positif vers nous. `squelette` : patte visible de face qui prête ses longueurs à une patte cachée. `cotes_source` : à donner quand on change de côté (nord-ouest tiré du sud-est). `pentes` : par type de patte, de la hanche au pied ; le pied garde 0,5, la pente du chemin, la cuisse arrière moins, sinon elle dépasse la ligne du dos. Ne pas y ajouter `geste`, `decal` ni `hauteur_corps`.
   - **`ordre`, de dos** : l'arrière du corps est plus près de nous que l'avant. La patte arrière proche se dessine **après** la patte avant proche, à l'inverse des vues de face.
   - `teinte` (par vue, facultatif) : bande claire laissée au bord du dessous, qui prend la couleur de la fourrure de `de`. `jours` (par vue) : les trous enfermés dans une patte repliée, plus petits que cette surface, sont remplis d'encre.
   - `queue.garde`, `queue.fondu`, `queue.racine` (vues de dos) : la racine de la queue se fond dans la croupe, et le tronc caché ne dépasse pas de la peinture au-dessus d'elle.
   - `toile` (à côté de `hauteur_jeu`, [1400, 1080] par défaut) : largeur du rendu et hauteur du sol. Un animal plus long que l'Ours sort du cadre, la queue d'abord : [1700, 1250] pour le Loup.
   - **Le dessous doit être identique au pixel à la peinture hors des pattes ôtées.** Celui du Loup avait été repeint à moitié : couture verticale dans la crinière, ventre 55 px trop bas. À mesurer dès la réception.
   - `glisse` [x, y], dans une patte de `loin` : déplace en entier une patte éloignée peinte trop haut ou trop bas, image, os et attache ensemble. Ours, avant éloignée : [0, -32].
   - `bavure` (seuil de clarté, 22 sur l'Ours), dans une patte de `proches` : la `zone` peut alors passer 4 à 5 px au-delà du trait. La fourrure du corps prise entre le trait et le bord de la zone est ôtée, sans liseré ni trait mordu. Trop large, la zone prend un bout de l'encre du corps, qui fait des ergots le long de la patte : la garder au plus près du bord extérieur du trait, points lissés sur les longues courbes.
   - `sain` : si le dessous garde le trait ou l'ombre de la patte ôtée, ce trait est rempli avec la fourrure du **côté voisin** seulement, puis la teinte du voisin s'estompe sous la patte. `doux` 7 quand la bande est large : sinon elle fait un rectangle.
   - **Sous la queue, de dos** (`fesse`, `fourche`) : quand la cuisse éloignée avance, sa peau se replie en boule. Une fesse **fixe** la remplace, en deux couches : son contour derrière la patte, sa fourrure devant le haut de la patte. Son trait remonte vers la cuisse proche ; arrêté avant, il laisse un bord coupé net, et trop long, un bâton.
   - `comble` 13 (allure) : ferme à l'encre les dents de scie du pli au poignet et au jarret.
   - `gomme` (liste, par vue) : ôte du corps ce que le dessous a gardé de la patte proche, qui ferait un second contour dès qu'elle s'écarte. Un contour de points efface l'encre, remplacée par la fourrure voisine. `{zone, pris, fondu}` recolore toute la zone avec la seule fourrure de `pris` : à préférer quand le trait sépare une teinte claire d'une teinte sombre, sinon la claire déborde en tache. `pris` ne contient qu'un aplat ; avec deux, le remplissage fait un rectangle. Une mèche ou un trait coupé finit en pointe, jamais au carré.
   - `garde` (contours, par vue) : remet la peinture d'origine dans le corps, par exemple la touffe de la queue.
   - **`zone`, `haut` et `bord` se chevauchent** : un vide entre eux laisse une ligne en travers du bras ou une tache au jarret.
   - **`contour_vivant` sur une patte proche** : prolonger la ligne d'un point à chaque bout sous l'encre restante, et n'effacer que l'intérieur (`"ote": [1, -1]`), sinon le trait paraît coupé. `seuil` avec `net` emporte aussi les bruns sombres au bord de l'ancien trait. `efface` [part de la ligne, 16, côté] coupe la fourrure tirée hors du nouveau trait, qui fait des miettes orangées au talon et au mollet ; l'arrêter avant le pied.
   - **Livraison en plusieurs fois : accorder les teintes par clarté**, comme pour les peintures. Les parties cachées de l'Ours (`7ccb1d58`) étaient justes de dessin, mais plus orangées, avec des griffes brunes. Une table clarté vers couleur du pelage, mesurée sur la peinture, les ramène sans déplacer un trait.
   - **Chercher d'où vient une bavure** : rendre la pose avec chaque couche dans une couleur unie. Deux minutes, là où deviner a coûté des essais.
6. `decoupe`, `anime ID SORTIE`, `planche`, `film` : environ deux minutes et demie en tout pour quatre vues. Le film montre les vues de dos en haut, celles de face en bas.
7. **Mettre en jeu**, une fois le trot adopté : `python quadrupede.py jeu ID SORTIE` (planches et `animation.json`), puis `python unite.py installer ID --sortie quadrupede/SORTIE`. L'étape 10 s'applique ensuite.
   - `hauteur_jeu` est la hauteur **affichée**, celle de l'ancien dessin (sa hauteur dans `enemy_art.gd` × l'échelle du type dans `_enemy_scale` de `valley_view.gd`), et `echelle_jeu` cette échelle. Le Sanglier : 29 px et 0,85.
   - `centre` est le milieu des quatre sabots de la peinture, dans chaque vue : c'est lui qui se pose sur la route. Le poitrail peut dépasser plus d'un côté que de l'autre ; le recentrer sur le corps ferait glisser les sabots au virage.
   - Rien à déclarer pour l'export : les trois listes prennent `assets/animations/` en entier.

**Contrôles** : la pose au repos redonne la peinture ; les 48 poses de chaque vue, regardées une à une à **480 px de large au moins**, et une pose sur six à 900 px : les planches à 320 px ont laissé passer une croupe en double et une patte devant le corps. Gros plan ×4 sur la queue, la croupe, l'épaule contre la joue, les paturons et le ventre découvert, aux poses où la patte est le plus en avant et le plus en arrière. Sabot à plat sans glissement.

### Étape 1 : chercher les quatre vues déjà peintes, puis commander ce qui manque

**Avant de proposer une unité au porteur, vérifier son état** dans `prototype/assets/animations/ID/animation.json` : `"directions": "four"` veut dire quatre vues réelles. L'Ours lui a été présenté à tort comme une image fixe, alors qu'il a une marche depuis la v0.247.

**Ce qui reste dessiné avec un miroir, au 28 décembre 2026.** Un miroir n'a pas partout le même coût : regarder les planches `walk` et `walk_up` avant de commander.

| Créature | Dessins en jeu | Défaut visible | Suite |
| --- | --- | --- | --- |
| Tortue gardienne | un | visage montré de dos | En cours, `feature/unite-tortue` |
| Bouquetin des crêtes | un | visage montré de dos | Sud-est commandé |
| Gueule-de-Vase | un, en grand format | visage montré de dos, feuille qui change d'épaule | Nord-est commandé ; l'illustration sert de sud-est |
| Revenant | un, 311 px de haut | visage montré de dos, bras tendu qui change de côté | Sud-est au propre et nord-est commandés |
| Aigle des cimes | un, 274 px de large | visage montré de dos | Sud-est au propre et nord-est commandés ; vol jamais essayé |
| Golem de magma | face et dos | longue fissure de lave sur le mauvais bras au nord-est et au sud-ouest | Nord-est et sud-ouest à retoucher, nord-ouest commandé |
| Braise | face et dos | coques de pierre retournées, environ 22 px de haut en jeu | Sud-ouest et nord-ouest commandés |
| Scorpion | face et dos | lumière retournée ; une plaque tachée de dos, unie de face | Sud-ouest et nord-ouest commandés, dos à retoucher |
| Taupe | face et dos | lumière retournée ; patte avant gauche à trois griffes de face, quatre de dos | Sud-ouest et nord-ouest commandés, dos à retoucher |

**Côtés du corps dans l'image** : de face, la droite du personnage est à gauche de l'image ; de dos, elle est à droite. Numéroter les éléments sur le dessin validé et donner leur côté dans la vue à peindre, **sans dessiner un dos soi-même** : pour la Tortue, un croquis faux a été suivi à la lettre. Script : `C:/Projet/.tools/animation_3d/commandes_creatures/reperes.py`.

**Avant de commander les vues qui manquent, compter les détails sur celles qui existent** : griffes, plaques, fissures, coques, pattes. Trois paires validées en novembre se contredisaient (Golem, Scorpion, Taupe), et une nouvelle vue aurait copié l'une ou l'autre. L'illustration de face fait référence ; le dos se retouche.

**Quand le miroir peut servir de repère** : seulement pour un animal symétrique, réduit à son contour gris, sans teintes ni ombres. La flèche de lumière garde la même direction dans les quatre vues. Pour un corps asymétrique (Braise), laisser la toile vide avec les numéros.

**Avant toute commande, regarder les études « quatre orientations fixes » de Codex** (`design/Visuels_*_angles_v0325.md` et `_v0326.md`). Celle du Fantassin humain a suffi, sans nouvelle peinture ni carte des pièces. Il en existe pour :

| Unité | Image | À prévoir, d'après un simple coup d'œil |
| --- | --- | --- |
| Brise-remparts nain | `design/essais/siege_v0326/` | Fait le 23 décembre, squelette de l'orc. Barbe avec la tête, épaulières au buste pour le bras lointain |
| Garde royal | `design/essais/gardes_v0325/` | Fait le 23 décembre, squelette de l'orc. Épée, bouclier de dos et bracelets retouchés par Claude Code, Codex étant sans quota ; à relire par Codex |
| Garde noir | `design/essais/gardes_v0325/` | Fait le 23 décembre, squelette de l'orc. Épée, bouclier de dos et cape retouchés par Claude Code, Codex étant sans quota ; à relire par Codex |
| Éclaireurs elfe et gobelin | `design/essais/eclaireurs_v0326/` | Deux armes, une par main ; course penchée, jamais éprouvée ; cape courte de l'elfe. Elfe : la lame levée passe de la main gauche (sud-est) à la main droite (sud-ouest). Marches faites : gobelin le 24 décembre, elfe le 25. L'inversion de la lame levée de l'elfe **reste dans la marche** ; à reprendre par une peinture si le porteur le souhaite |
| Capitaine humain | `design/essais/gardes_v0325/` | Choisi le 23 décembre. Arme à deux mains. Fait le 23 décembre, squelette de l'orc, après une livraison de Codex : vue sud-ouest repeinte, hallebarde redressée |
| Chef de guerre orc | `design/essais/chefs_v0326/` | Marche faite le 24 décembre, squelette de l'orc, cape longue comprise. Bout de hache de dos, pointe d'épaulière, bague du manche et capes retouchés par Claude Code, Codex étant sans quota ; à relire par Codex |
| Maréchal | `design/essais/chefs_v0326/` | Même cape longue que le Chef de guerre : reprendre ses réglages. Arme du même côté du corps dans les quatre vues. La main droite est en acier en sud-ouest, en cuir en nord-est, à moitié des deux en sud-est, à accorder. Marche faite le 24 décembre, squelette de l'orc ; la matière de la main droite n'est pas accordée |
| Guerrier orc | `design/essais/infanterie_v0326/infanterie_guerrier.png` | Contient une vraie vue nord-ouest, alors que celle en jeu est composée |

Séparer les quatre personnages, un fichier `peinture_VUE.png` chacun, même taille d'image, semelles sur la même ligne, sans les redimensionner. Vérifier la « Fiche de contrôle », puis passer à l'étape 4. **Ne commander que ce qui manque.**


Message prêt à copier, à compléter, si les quatre vues n'existent pas :

> Animation de **[NOM]** (`[ID]`), selon `design/Guide_animation_unites.md`. Dépose tout dans `design/unites_3d/[ID]/`, sur fond transparent :
>
> 1. `peinture_se.png`, `peinture_sw.png`, `peinture_ne.png` et `peinture_nw.png` : l'unité dans ses quatre vues de jeu, sud-est (de face, trois quarts vers la droite), sud-ouest (de face, vers la gauche), nord-est (de dos, vers la droite) et nord-ouest (de dos, vers la gauche). Aucune vue n'est le miroir d'une autre : arme dans la même main, sangles et accessoires du même côté du corps, même attitude. Personnage d'environ 500 px de haut, contour noir de 7 px continu autour de chaque partie, mêmes teintes de base, même façon de peindre les ombres et même échelle dans les quatre vues, semelles sur la même ligne. Buste, épaules et bassin tournés comme la tête, du même angle à gauche et à droite. Arme rigide parfaitement droite, du talon à la pointe. Bras écartés du buste, arme et mains entières, jambes écartées, rien de coupé par le bord. Corps conforme au « cahier des charges du corps » du guide : on suit chaque bras de l'épaule à la main, et la main passe devant le poignet quand l'avant-bras vient vers l'œil. La vue sud-est est l'illustration actuelle du jeu, agrandie proprement ; les trois autres montrent le même personnage.
> 2. `pieces_se.png`, `pieces_sw.png`, `pieces_ne.png` et `pieces_nw.png` : mêmes dimensions que les peintures. Chaque pièce remplie d'un aplat, sans dégradé ni lissage, avec les couleurs du tableau du guide.
> 3. `references/` : face, profil (côté droit, visage vers la droite) et dos, en 1 280 × 1 280 px, personnage de 1 200 px, semelles à la même hauteur, pose en A, **sans arme**. Plus l'arme seule.
>
> Ne prépare aucune pose de marche. Signale-moi toute partie que tu as dû inventer.

Couleurs de la carte des pièces. « Droite » (`.R`) et « gauche » (`.L`) sont celles du personnage, pas de l'image, dans les quatre vues.

| Pièce | Couleur | Pièce | Couleur |
| --- | --- | --- | --- |
| `tete` (avec cou, coiffe, oreilles) | 230, 25, 75 | `avant.L` | 70, 240, 240 |
| `buste` (avec ceinture et sangles) | 60, 180, 75 | `main.L` | 0, 0, 128 |
| `jupe` (tissu sous la ceinture) | 145, 30, 180 | `cuisse.R` | 240, 50, 230 |
| `bras.R` (de l'épaule au bracelet) | 245, 130, 48 | `cuisse.L` | 250, 190, 212 |
| `avant.R` (bracelet ou avant-bras) | 255, 225, 25 | `botte.R` | 128, 0, 0 |
| `main.R` | 128, 128, 0 | `botte.L` | 170, 110, 40 |
| `bras.L` | 0, 130, 200 | `arme` (sauf le manche) | 128, 128, 128 |
| `bouclier` | 170, 255, 195 | `manche` de l'arme | 255, 255, 255 |

**Recevoir le lot.** Ouvrir les fichiers et vérifier : même personnage dans les quatre vues, cahier des charges du corps respecté, arme dans la même main, sangles du même côté, teintes, contour fermé, rien de coupé, profil tourné vers la droite. Un défaut se renvoie tout de suite ; il coûte plus cher après.

**Remplacer une seule vue plus tard** est rapide : poser la peinture et sa carte, recaler `place` et `statique`, relancer `pose`, `essai`, puis `tout`. Pour la vue sud-ouest de l'orc, moins d'une demi-heure, contrôles et vidéos compris. Garder une copie de l'ancienne vue, et vérifier que les planches des autres vues restent identiques.

### Étapes 2 et 3 : seulement si le modèle de l'orc ne convient pas

Le modèle 3D n'est jamais montré : il donne la place des articulations et le relief du tronc. **Pour un humanoïde trapu, copier `modele.glb` de l'orc** et resserrer les épaules dans `modele.articulations` : c'est ce qui a été fait pour le Fantassin. Rien n'est alors envoyé à Tripo. Un nouveau modèle se justifie dans deux cas : la pose fixe ne tombe pas dans les bons membres (étape 6), ou les jambes en volume ne ressemblent pas à la peinture (étape 4 bis).

### Étape 2 : Tripo, sans demander

**Décision du porteur, 28 décembre 2026** : « tu l'utilise QUAND TU VEUX et quand c'est nécessaire, je n'ai pas à t'autoriser ». Créer un modèle dès qu'un angle ou un volume manque, surtout quand Codex n'est pas disponible. L'accord couvre l'envoi des dessins du jeu et les crédits de l'abonnement, pas un achat ni un changement d'abonnement.

### Étape 3 : créer le modèle dans Tripo

- **Abonnement** Max du porteur, résilié, **actif jusqu'au 21 janvier 2027**. D'après les conditions de Tripo, les modèles créés pendant l'abonnement restent la propriété du porteur et ne servent pas à l'entraînement. Exporter chaque modèle dès sa création. Après cette date, tout nouveau modèle demandera une autre solution : **mieux vaut commander les vues de plusieurs unités à l'avance.**
- **Navigateur** : Chrome avec l'extension Claude. Le navigateur intégré refuse la connexion Google, et Opera n'est pas pris en charge. Le porteur se connecte lui-même.
- Copier d'abord les images dans le dossier temporaire de la session : l'extension refuse d'envoyer depuis `Téléchargements`.
- Mode **« Images multi-vues vers 3D »** : face dans « Avant », profil dans « Droite », dos dans « Retour », « Gauche » vide.
- **Un animal : une seule image suffit**, le trois-quarts avant qui montre les quatre pattes (mode image simple). En multi-vues, une vue « gauche » qui n'est pas un vrai profil a donné un sanglier à **deux têtes**. Sans la vue de gauche, ce côté de la tête peut sortir taché : le modèle sert de repère de pose, pas de couleur.
- **« Supprimer l'éclairage » change tout.** Activé, la texture sort douce et sans trait : c'est le bon réglage pour un simple repère. **Désactivé**, elle reprend les aplats, les mèches et le trait noir de l'illustration (Bouquetin, 28 décembre 2026). Une nouvelle texture sur le même modèle coûte 30 crédits (menu « Texture »). Garder les deux : leur comparaison dit où est le trait peint.
- **Privé**. Modèle H3.5, maillage Ultra, 300 000 polygones, texture 8K, sans PBR, « Supprimer l'éclairage ».
- 75 crédits affichés, environ 4 minutes. Export GLB, environ 14 Mo.

### Étape 4 : préparer l'unité

0. **Vérifier que personne d'autre n'anime cette unité.** Plusieurs sessions peuvent travailler en même temps, chacune dans sa copie (`git worktree list`). Chercher l'identifiant dans les noms de branche, dans `design/unites_3d/` de chaque copie et dans `C:\Projet\.tools\animation_3d\` : ce dossier de rendu est commun à toutes les copies, et deux sessions sur la même unité s'y écrasent leurs fichiers (collision sur l'Éclaireur gobelin, 24 décembre 2026). En cas de doute, demander au porteur.
1. `python unite.py nouvelle ID "Nom" --taille 34`. La taille est la hauteur du personnage en jeu avant l'échelle de son type : pour un ennemi, le jeu multiplie ensuite par 0,55 à 1,7 (`_enemy_scale`, dans `prototype/scripts/valley_view.gd`). Partir de la hauteur du sprite actuel, sans ses marges.
2. Modèle de l'orc : copier `design/unites_3d/enemy.horde.warrior/modele.glb` dans le dossier de l'unité et passer à l'étape 5. Nouveau modèle : `python unite.py modele ID CHEMIN.glb`. Le modèle passe de 14 à 1,3 Mo ; c'est cette version qui va dans le dépôt.
3. Ouvrir `modele/articulations.png` et replacer les points dans `unite.json`, `modele.articulations`. Seul le côté droit est à donner. Le personnage doit regarder vers l'avant ; sinon régler `modele.rot_z`.

### Étape 4 bis : prendre la jambe entière dans le modèle (facultatif)

À utiliser quand les jambes de `jambes.py`, dessinées par des formules, ne donnent pas la jambe peinte : proportions, genou, revers retourné, tige plissée, pied chaussé. Fait pour l'Éclaireur elfe le 25 décembre 2026, **à partir de la seule peinture sud-est** (mode « une image » de Tripo, 75 crédits, 4 minutes). Le `modele.glb` de l'orc peut rester pour le squelette et le tronc.

1. Rendre le modèle de face et de profil avec une grille en coordonnées du modèle, et relever hanche, genou, cheville et orteils de **la jambe la mieux formée**, souvent celle de devant. Le pied doit être à plat.
2. Dans `unite.json` : `"jambes_maillage": {"cote": "L", "points": {"hanche": [x, y, z], "genou": …, "cheville": …, "orteil": …}}`. La jambe « cote » sert aux deux côtés, en miroir ; à n'employer que si les deux jambes sont pareilles.
3. `python unite.py jambes ID CHEMIN.glb`. La ligne `JAMBES_MAILLAGE` donne la longueur de la cuisse et du tibia dans le modèle (hauteur du personnage = 1).
4. **Garder ces proportions** dans `jambes.commun` : la longueur totale du modèle, à l'échelle de la hauteur peinte ; le partage entre cuisse et tibia se mesure sur la peinture (elfe : 1,95 et 1,92). `"maillage"` active cette jambe. Seule la **botte** vient du modèle ; le pantalon est un tube d'un seul tenant qui se plie en arrondi au genou : `rayons` [hanche, mi-cuisse, genou, entrée du revers] en pixels du rendu, mesurés sur la peinture ; `botte` descend la botte vers la cheville jusqu'à retrouver la distance peinte entre le genou et le revers ; `rotule` et `arrondi` règlent la rondeur. `encre` règle les plis dessinés au trait, `fond` assombrit la jambe éloignée, `sous_tunique` dit jusqu'où la cuisse est cachée par le tissu. `trait.semelle` donne un trait plus fin à la semelle.

La trajectoire, les teintes prises sur la peinture, le contour et les contrôles restent ceux de `jambes.py`. Limite actuelle : l'outil sépare tige, revers et cuisse par leur teinte brune et leur place ; une jambe d'une autre couleur demandera d'adapter ce tri.

### Étape 5 : obtenir la carte des pièces

Si Codex l'a livrée, passer à la suite. Sinon :

1. `python unite.py pieces ID` écrit une image `zones_VUE.png` par vue : chaque zone de couleur entourée de noir y porte un numéro.
2. Donner ces numéros à leurs pièces dans `unite.json`, `vues.VUE.zones` : `"zones": {"tete": [2, 21], "botte.R": [7]}`. L'outil signale les numéros en double, inconnus ou oubliés : **chaque zone doit avoir sa pièce** (rivet, doigt, mèche, pan de tissu).
3. Relancer et regarder les `carte_VUE.png`. Si deux pièces se touchent sans trait noir entre elles, les séparer par des points : `"points": {"tete": [[230, 90]]}`, en pixels de la peinture, lus sur `grille_VUE.png`.
4. Épaulière du bras lointain : la donner à `buste`, pas à `bras`.
5. Tissu qui pend devant une jambe et part avec elle (pan de jupe isolé) : le donner à la jambe, pas à la jupe ; il disparaît avec elle au lieu de laisser un éperon sous l'ourlet.

Sur l'orc, une première passe à l'œil donne 95 % de bonne découpe, une seconde 97 à 99 %.

### Étape 6 : régler la pose fixe

`python unite.py pose ID`, puis regarder `anatomie.png` (bras droit en rose, bras gauche en bleu, sur les quatre peintures) et les `pose_VUE.png` (le squelette en rose et la silhouette du modèle en jaune).

**Point d'arrêt.** La ligne `ANATOMIE` doit être `ok=True`, puis comparer chaque bras en gros plan à `modele_VUE.png`, et le [cahier des charges du corps](#cahier-des-charges-du-corps) relu ligne par ligne sur les quatre vues.

- **Vues sud-ouest et nord-ouest.** L'outil les travaille retournées, regard à droite, puis les remet à l'endroit. Elles partent des réglages de sud-est et de nord-est, bras échangés. **Une vue vraiment peinte a son propre dessin : recaler sa place et ses bras.** Pour la vue sud-ouest de l'orc, le corps était décalé de 13 px et le coude du squelette tombait dans le brassard. Dans `vues.sw` ou `vues.nw`, `.R` désigne le bras proche de l'œil, donc le bras gauche du personnage.

- Le squelette n'a pas besoin de tomber juste. Chez l'orc, les articulations sont à 20 à 80 px de celles du dessin, et le résultat est bon. Il suffit que chaque os soit dans le bon membre et dans la bonne direction.
- Si un bras part ailleurs, changer sa direction dans `vues.VUE.statique` : `[vers sa gauche, vers l'arrière, vers le haut]`. Pour ne pas chercher à tâtons, lire les articulations peintes sur `pose_VUE.png` et lancer `python -X utf8 orientation.py ID VUE bras.L=x1,y1,x2,y2 avantbras.L=…` : l'outil donne les lignes à copier.
- **Avant-bras vu en raccourci** (poing devant le coude) : ajouter `,avant` si l'os vient vers l'œil, `,arriere` s'il s'éloigne : `avantbras.R=480,738,428,722,avant`. L'outil respecte alors la longueur peinte et en déduit la profondeur.
- **Même taille dans les quatre vues.** Le calage automatique donne une échelle par vue (de 0,997 à 1,042 pour le Fantassin), et l'unité grossirait en tournant. Si les quatre peintures sont à la même échelle, imposer le même `place.ech` partout et régler `place.tr` pour que la ceinture soit à la même hauteur.
- **Arme tenue à deux mains** : `"deux_mains": {"retard": 2, "rebond": 0}`. L'arme et les deux mains deviennent un seul objet rigide, porté par la poitrine ; chaque bras suit de l'épaule au poignet. `retard` ne concerne que le balancement des épaules, une fois par cycle. `rebond` : 0 donne à l'arme le même rebond que le buste, au même moment. **Toujours l'écrire** : sans lui, l'arme reçoit le rebond brut du squelette en retard, et les bras tremblent deux fois par pas (retour du porteur sur le Chef de guerre). Le manche ne peut donc ni plier ni glisser. Placer d'abord les os de main **sur le manche**, y compris les mains cachées de dos : c'est de là que l'outil calcule le mouvement. Dans `couches`, l'arme passe devant le buste et derrière les mains de face ; de dos, elle est tout au fond.
- **Bouclier** : l'avant-bras, la main et le bouclier forment un seul bloc, comme avec de vraies sangles ; seuls l'épaule et le coude jouent. Réglage commun `"bras_bouclier": {"bras": 0.5, "incline": 0.12}` : part du balancement du bras, et part de cette rotation transmise au bouclier. Il s'applique dès qu'une pièce `bouclier` existe. Ordre des `couches` à fixer dans chaque vue : de face, le bouclier passe devant tout ; de dos, derrière le bras qui le porte (il est tout au fond en nord-est). Placer l'os de l'avant-bras gauche plié devant le ventre, la main vers la poignée.
- **Traits qui traversent deux pièces** (plis d'une écharpe, sangle sous un manche) : `"trait": {"suite": 12}`. Les traits de la pièce de derrière continuent jusque sous la voisine ; sans lui, une bande unie de quelques pixels borde la pièce de devant. À mettre pour toute nouvelle unité.
- **Jambe qui passe derrière un tissu** : `"trait": {"raccord": true}`. Le contour de la jambe, de la genouillère et de la botte continue jusque derrière la jupe ou le tabard ; sans lui, il s'arrête avant de les toucher. À mettre pour toute nouvelle unité au trait peint.
- **Genou levé plus haut que le bord de la jupe** : `"jambes": {"commun": {"genou": 0.75}}`. L'outil cache la hanche qui dépasserait le long de la ceinture ; sans ce réglage, il la coupe selon une ligne droite qui tranche aussi le genou. Avec lui, la botte n'est jamais coupée et la cuisse se voit entière au-delà des trois quarts de sa longueur, terminée par un arrondi. Plus bas (0,4 à 0,6), une bande de hanche ressort à côté de la ceinture ; à 0,8, une petite bosse apparaît au coin de la jupe. À mettre pour toute nouvelle unité, puis à regarder de dos. Le même réglage remplit d'encre, peu à peu, le creux qui se resserre entre le genou levé, la ceinture et l'avant-bras.

  Choisir `genou` (réglé et regardé sur neuf unités le 25 décembre 2026) :

  | Jambe | Réglage | Unités |
  | --- | --- | --- |
  | Jupe longue ou tabard qui couvre la cuisse, genouillère, armure | `"genou": 9, "genou_fin": 21` dans `jambes.commun` : botte et genouillère entières, aucune cuisse ajoutée, éclats cachés | Brise-remparts, Capitaine orc, Chef de guerre (`genou_fin` 41 de face), Garde royal (`genou_fin` 9 : à 21, le bord doré de la botte était rogné aux poses 26 à 28 en sud-est, puis ressortait d'un coup) |
  | **Jupe courte, cuisse nue visible entre la jupe et la botte**, de dos | `"genou": 0.6` et `"comble": false` dans `jambes.ne` : cuisse d'un seul tenant de la jupe à la botte. Garder 9 et 21 dans `commun` pour les vues de face | Colosse (`genou_fin` 9 : sans lui, une pointe noire dépasse de la jupe quand la cuisse commence à sortir), Éclaireur gobelin (`genou_fin` 15 et `"sous_jupe": true`) |
  | Genou nu ou en tissu, jupe courte | `"genou": 0.75` dans `jambes.ne`, sans `genou_fin` : genou rond de dos ; ne rien mettre de face si la coupe n'y fait rien | Fantassin, Guerrier orc (`vues.nw.genou_fin` 21, à cause du poing) |
  | Genou entre les deux | `"genou": 0.75` dans `jambes.commun` | Capitaine humain |

  `genou: 9` sur une jupe courte coupe la cuisse en triangle et vide le haut de la botte : le porteur l'a entouré sur le Colosse et l'Éclaireur gobelin. `sous_jupe` : la peau ne passe jamais par-dessus la jupe, contre la ceinture ; sans lui, un morceau de cuisse y surgissait à une pose et disparaissait huit poses plus tard. `comble: false` : pas d'encre dans le creux du genou, elle y laissait une ombre grise.

  **Avant de régler la découpe, regarder la hauteur du genou.** De dos, si le haut de la botte monte au-dessus du bord de la jupe, aucune découpe n'est bonne : la cuisse n'a plus de place, la botte touche la ceinture ou l'avant-bras. Baisser alors le genou par le geste, dans `jambes.commun` pour que les quatre directions marchent pareil : d'abord `tangage` (le pied pointé vers le bas pendant le passage pousse le genou en l'air : le redresser plus tôt), puis `leve`. `leve` seul change peu. Ne pas toucher à `recul_px`, qui fait glisser les pieds. Essai en mémoire : `essai_jambes.py`. Éclaireur gobelin : pointe de −62° ramenée à −56° puis à plat dès 0,75 du cycle, `leve` 0,4 → 0,1. Colosse : −44° ramenée à −32°, `leve` 0,16 → 0,06.

  **Puis regarder la forme de la jambe, dans les quatre vues.** Signes, genou levé : de dos, la cuisse forme une corne, une bosse ou une boule à côté de la jupe, posée sur la botte ; de face, son dessus est coupé à plat à côté de la jupe, ou un bout de cuisse pend sur le côté sans rejoindre sa botte. Cause : jambe trop pliée, cuisse presque horizontale. Ne pas raboter la bosse dans la découpe, le genou paraît alors écrasé (essayé sur le Colosse, refusé par le porteur). Changer les proportions de la jambe dans `jambes.ne` et `jambes.se`, pieds presque en place :
  - `hanche_u` plus grand : hanche plus haute, jambe plus tendue ;
  - `tibia` plus court et `cuisse` plus longue : genou plus bas, sous le bord de la jupe ;
  - `voie` et `avant` plus petits : le pied avant revient sous la jupe au lieu de sortir sur le côté.

  | Vue | Unité | `hanche_u` | `cuisse` | `tibia` | `voie` | `avant` |
  |---|---|---|---|---|---|---|
  | `ne` | Défaut | 3,52 | 1,32 | 1,2 | 1,45 | 1,45 |
  | `ne` | Guerrier orc, Fantassin | 4,7 | 1,9 | 1,25 | 1,2 | 1,25 |
  | `ne` | Colosse | 5,0 | 1,9 | 1,3 | 1,1 | 1,2 |
  | `ne` | Éclaireur gobelin | 4,6 | 1,8 | 1,15 | 1,0 | 0,95 |
  | `se` | Défaut | 3,15 | 1,32 | 1,2 | 1,45 | 1,1 |
  | `se` | Guerrier orc, Fantassin | 4,0 | 1,4 | 1,25 | 1,2 | 0,95 |
  | `se` | Colosse | 4,0 | 1,35 | 1,38 | 1,4 | 0,85 |
  | `se` | Éclaireur gobelin | 4,6 | 1,9 | 1,15 | 1,1 | 1,0 |

  Capitaine humain, réglages adoptés par le porteur le 25 décembre 2026 (`ne`) : 4,8 / 2,05 / 1,25 / 1,0 / 0,95, avec `hanches` 0,5, `r_cuisse` 0,7, `galbe` −0,12 et l'anneau de cheville suivi à 1. Une jupe à plaques laisse voir le défaut autant qu'une jupe courte.

  Une botte raccourcie peut cacher un clou sous sa bande : remonter `clous` dans la même vue (Colosse). Essayer avec `essai_jambes.py`, qui montre aussi `sw` et `nw` : la jupe n'y a pas la même forme.

  **De dos, sous une jupe courte, rapprocher aussi les hanches et affiner le haut de la cuisse.** Avec les hanches écartées de la marche commune, le fémur part du bord de la jupe et sort sur le côté, même genou baissé. Dans `jambes.ne` : `hanches` 0,3 (Guerrier orc, Fantassin) ou 0,5 (Colosse, Éclaireur gobelin), `r_cuisse` 0,62 à 0,75, `galbe` −0,12 (−0,25 sur l'Éclaireur gobelin). La hanche est au bassin, sous le tissu : la cuisse doit en descendre.

  **De face aussi, dès que la cuisse nue se voit sous une jupe courte.** Une boule de peau à côté de la jupe, au-dessus de la botte levée, a la même cause et le même remède, dans `jambes.se` : Éclaireur gobelin, `hanches` 0,5, `r_cuisse` 0,82, `galbe` −0,1. S'il reste un trait de peau le long de la jupe, contre le vide, sur la jambe la plus éloignée : `filet` dans `vues.VUE`, épaisseur en px (11). Ne l'activer que dans la vue concernée : ailleurs, il peut couper un genou qui passe normalement devant.

  Résultat attendu, comme sur la peinture : la cuisse descend de la jupe à la botte sans dépasser sur le côté. Vérifier ensuite le centrage dans `controles.py` : `avant` et `voie` déplacent les pieds de quelques pixels.

  **Anneau de cheville** : cinquième valeur de `bande`, le suivi du pied. À 0, valeur par défaut, l'anneau ne suit que le tibia, et la botte l'avale quand le talon se lève ; à 1, il bascule avec elle. De dos : 1 (Garde royal, Capitaine orc), 1,2 (Garde noir), 0,7 (Chef de guerre). **Reste de cuisse sans contour** au bord de la jupe, sur les unités sans `trait.peint` : `"trait": {"cuisse": true}`. **Bosse isolée** contre le vide : `ilot` dans `jambes.VUE` ou `vues.VUE`, épaisseur en px sous laquelle le morceau coupé du reste est caché (7 à 11). **Coin de bouclier ou de cape** qui réapparaît derrière une jambe : `vues.VUE.bout`, surface en px (2 500 pour le Capitaine orc).

  `galbe` (0,08 par défaut, −0,12 ou −0,25 de dos sous une jupe courte) : creux du haut de la cuisse. De dos, sous une jupe courte, ce creux forme un goulot entre la jupe et le genou ; une valeur négative remplit la cuisse. À garder par défaut de face, où elle se voit en entier et ferait une double bosse.

  Essayer sur les poses où la jambe est au plus haut, puis sur **toutes les poses voisines, une par une** : le genou doit apparaître et disparaître peu à peu. Deux poses bonnes, choisies de part et d'autre d'un saut, ne le montrent pas.
- **Médaillon ou boucle à cheval sur deux pièces** : le donner à la pièce de devant, avec son contour. Sinon son cercle noir est coupé en deux.
- **Bras lointain dont on ne voit qu'un bout** (manche et coude, de dos) : une seule pièce `bras`, sans `avant`. Deux petites pièces s'écartent en marchant et découvrent du noir entre elles. **S'il tient une arme à deux mains**, tout donner à `main` : poing, brassard et bout de coude suivent alors l'arme d'un seul bloc, et leur bout caché glisse sous l'épaule (Chef de guerre, nord-est).
- **Avant-bras presque caché derrière le poing** : ne pas en faire une pièce. Un croissant de quelques pixels se salit en marchant ; le donner à `main`.
- Si tout le corps est décalé par rapport au squelette, régler `vues.VUE.place.tr`. Repère : la jupe et la boucle de ceinture, pas la tête, que chaque peinture incline un peu autrement.
- Si une partie cachée ressort mal pendant la marche (épaule sous la tête, par exemple), fournir la pièce peinte en entier : `entiere_VUE_PIECE.png`, par exemple `entiere_sw_bras.R.png`, mêmes dimensions que la peinture, le reste transparent. La chaîne montre alors cette peinture au lieu d'un remplissage. Pour `arme` et `bouclier`, objets rigides, la pièce entière remplace tout, visible compris : elle doit se superposer au pixel près à la peinture. Pour tout autre membre, l'ajouter à `vues.VUE.entieres` (`"entieres": ["bras.L"]`) donne le même effet ; sans cela, la peinture ne peut qu'ajouter, jamais retirer un reste de contour. Dans les vues de gauche (`sw`, `nw`), le fichier porte le vrai côté du personnage, `entieres` et `coupe` celui du repère de travail : `entiere_nw_bras.R.png` va avec `"entieres": ["bras.L"]`. Quand un objet levé cache la même chose dans une seule des deux vues de face, reprendre l'autre vue plutôt que redessiner (exemple : `references/caches.py` du Maréchal).
- **Un membre qui passe sous le torse se peint jusqu'à l'épaule.** À demander dans la commande à Codex, pour chaque bras et chaque vue.
- **Après une retouche de peinture**, même minime, les numéros de zones changent (Chef de guerre : la pièce rouge et la plaque ont échangé leurs numéros après l'effacement d'une petite pointe). Les reprendre par recouvrement avec l'ancienne peinture, puis relire une à une les zones couvertes à moins de 80 %.
- **Trait peint gardé** : `"trait": {"peint": 8.4}` garde le contour de Codex au lieu de l'effacer et de le retracer. À utiliser dès qu'une unité a des pointes, des piquants ou du tissu en dents : retracé, un angle vif devient rond. La valeur est l'épaisseur du trait dans la peinture (8,4 px chez l'orc, le Fantassin et le Colosse). L'orc et le Fantassin gardent l'ancien réglage, validé. **Mesurer le trait, ne pas recopier la valeur** : celui du Brise-remparts est plus fin (7 px).
- **Jonctions** : `"trait": {"jonction": 4}` garde aussi le trait propre à la pièce de derrière quand le noir entre deux pièces est épais. À mettre pour toute nouvelle unité au trait peint gardé.
- **Armure de plaques** : `"armure": true` rend le buste et la jupe presque rigides. Sans lui, un liseré droit ondule quand le buste tourne. À mettre pour une unité en plates ; pas pour un torse nu ou du tissu.
- **Tissu peint derrière une jambe** (pan arrière aperçu entre la jambe et le bouclier) : la jupe est dessinée devant les jambes, il les cacherait. Le retirer avec `vues.VUE.coupe` : `"coupe": {"jupe": [[[430, 499], [462, 474], …]]}`, polygones en pixels de la peinture. Ce réglage reste propre à sa vue.
- **Cape ou pans qui pendent derrière les deux jambes** (Garde noir) : ne pas les couper, en faire une pièce `cape`, première dans `couches`. Elle passe derrière les jambes, tout le reste devant. Fournir `entiere_VUE_cape.png` : la cape complète, y compris ce que les jambes et le corps cachent, sinon le décor se voit quand une jambe s'écarte. Son ourlet balance avec un temps de retard : `"cape_balance": [6, 3]`, en pixels du rendu, une fois par cycle et une fois par pas.
- **Cape longue vue de dos** (Chef de guerre orc) : elle couvre le dos **et** l'arrière des jambes. Mettre `"cape_devant": true` dans la vue de dos : la cape passe alors devant les jambes, comme une jupe, et sa place dans `couches` est libre (après `jupe`, avant `buste`). Les deux vues de face gardent l'ordre habituel, cape au fond. Le réglage est propre à chaque vue ; `decoupe.py`, `assemble.py` et `controles.py` le suivent.
- **Cape de face peinte en entier** : ajouter `"trait": {"cape_seule": true}`. Sans lui, l'outil prolonge en plus la partie visible, et des lambeaux sans contour dépassent sous l'ourlet peint.
- **Tête nue** : `"trait": {"tete_nue": true}`. L'ombre que l'outil pose au bas d'un casque laissait un filet sombre dans la peau claire de la nuque et de l'oreille.
- **Unité sombre** : `"trait": {"clarte": 1.7}`. L'outil sépare la couleur du trait à la luminosité 58 à 78 ; une armure presque noire passait tout entière pour du trait. Ce réglage relève la luminosité lue, sans changer une couleur. Le choisir pour que l'aplat le plus sombre du dessin, multiplié par lui, dépasse 75 (Garde noir : bouclier à 44, armure à 60).
- `fixe/VUE/image_01.png` doit redonner le haut du corps de la peinture. **Point d'arrêt : si ce n'est pas le cas, ne pas animer.**

### Étape 7 : régler la marche sur huit poses

`python unite.py essai ID`, puis ouvrir `essai.png` à côté de la peinture. Réglages utiles, dans l'ordre où ils servent :

| Ce qu'on voit | Réglage |
| --- | --- |
| Jambes trop courtes ou trop longues, orc accroupi | `jambes.commun.hanche_u`, `cuisse`, `tibia` |
| Jambes trop fines ou trop épaisses | `epais` |
| Pieds trop serrés ou trop écartés | `voie`, `hanches` |
| Jambe arrière toujours cachée | `cap` plus petit (marche plus de profil), **dans `jambes.se` et `jambes.ne`** : `defauts.json` le fixe pour chaque vue, un `cap` posé dans `jambes.commun` reste sans effet |
| Jambes décalées sous le corps | `jambes.VUE.x0`, `y0` |
| Pas trop grand ou trop petit | `recul_px` (longueur), `avant` (part devant le corps) |
| Pas traînant ou trop levé | `leve` |
| Genou qui claque | `pli_doux`, `lissage` |
| Pas de botte à revers | `revers: null` ; matière de la tige dans `matieres.tige` |
| Botte d'armure (Colosse) | `bande` à la cheville, `clous`, `r_tige`, `r_pied` (largeur et hauteur du pied), `veines` et `reflet` du métal, `fondu` 0,5 pour un dégradé sans paliers, `eclat` par partie, `plis` 0 |
| Semelle trop sombre pour recevoir un numéro de zone | Donner ses teintes dans `teintes`, du sombre au clair : `"semelle": [[34, 24, 18], [58, 41, 31], [74, 53, 40]]` (Capitaine) |
| Pied plus long que sur la peinture, surtout de dos | `pied` dans `jambes.commun`, et une valeur propre dans `jambes.ne` ; écrit ailleurs, il est ignoré sans alerte (Capitaine : 0,66 et 0,62) |
| Botte d'acier à bandes d'or (Capitaine) | `revers` pour la bande du genou, `bande` pour celle de la cheville (son 4e nombre l'incline vers le cou-de-pied), `coque` avec un 4e nombre très négatif pour un liseré qui fait tout le tour du pied, `r_tige` plus étroit en bas |
| Genouillère à rebord clair et plaque foncée (Garde noir) | `ecusson` [demi-largeur en degrés, marge] : plaque à cinq pans, pointe en haut, au milieu du `revers` ; sa teinte dans `matieres.ecusson` |
| Bosses noires au genou et au bord de la tige, de dos (Chef de guerre) | Genouillère et clous vus par la tranche : `"ecusson": null` et `"clous": [[82, 0.66, 0.12], …]` dans `jambes.ne`, sur le côté de la jambe comme sur la peinture |
| Métal des bottes plus sombre de dos | La peinture de dos ne montre que le talon à l'ombre : donner en `teintes` de `vues.ne` trois teintes de la vue de face, assombries de 5 % |
| Bande de cuisse visible sous le revers, de dos | Le mollet dépasse de la tige : allonger `revers` ou élargir le haut de `r_tige` |
| Botte de plusieurs matières (Brise-remparts) | `coque` découpe le pied en semelle, liseré, talon et coque d'orteils ; `matieres` donne la teinte de chaque partie ; `vues.se.teintes` et `vues.ne.teintes` relèvent ces teintes dans les zones numérotées (`{"or": [17, 24]}`) ; `metal` dit lesquelles brillent |
| Personnage court sur pattes (Brise-remparts) | Garder `place.tr` sur la ceinture pour que les épaules tombent juste, puis baisser `hanche_u`, `cuisse`, `tibia`, `recul_px`, et remonter le sol avec `jambes.VUE.y0` |
| Jambes trop sombres ou trop claires | `lumiere_matiere`, par matière |
| Épaule qui se décroche du buste en marchant | `vues.VUE.epaule`, par exemple `{"bras.L": 0}` |
| Corps trop raide ou trop agité | `marche.ampl` (`buste`, `bras.L`, `bras.R`, `tete`, `roulis`) |
| Pièce devant au lieu de derrière | ordre de `vues.VUE.couches`, du fond vers l'avant |
| Dos d'une autre teinte | `teintes_dos`, ou redemander la peinture |

### Étape 8 : rendre et contrôler

`python unite.py tout ID`. Les contrôles chiffrés doivent tous être `ok`. Puis regarder, dans cet ordre : `dessin.png`, les quatre `poses_VUE.png`, `jambes.png`, `gros_plan.webm`.

**Allure de la vidéo.** Écrire dans `unite.json` `"jeu": {"vitesse": …, "taille": …}` : la vitesse du profil en cases par seconde (`ENEMY_TYPES` de `valley_model.gd`, ou le fichier `*_encounters.gd` de l'unité) et sa taille (`_enemy_scale` de `valley_view.gd`). `gros_plan.webm` tourne alors à l'allure du jeu à vitesse ×1 : un cycle dure 0,6 s pour le Guerrier orc et 3,1 s pour le Chef de guerre. Un mouvement se juge à cette allure, puis à ×2.

**Poses par seconde.** Calculer `48 × vitesse × 30,19 / (foulée × taille)` : c'est le nombre de poses visibles par seconde à ×1. Sous 20, le porteur voit une légère saccade (Chef de guerre : 15 ; Colosse, accepté : 24). La vitesse minimale du jeu est ×1,5 depuis le 24 décembre 2026 : multiplier ce nombre par 1,5.

**Accord des gestes.** Regarder un bras à la fois, par rapport à son épaule, puis à la jambe opposée : un seul balancement par cycle, au rythme des épaules, et le même rebond que le buste.

**Point d'arrêt.** Se poser les questions du porteur : est-ce bien le même personnage ? Sa main droite est-elle la même dans les quatre directions ? Peut-on suivre chaque bras de l'épaule au poing, sans trou ni saut, dans chaque pose ? Les tissus, sangles et bottes sont-ils propres ? Cette jambe est-elle possible ? Le mouvement est-il naturel, pas robotique ?

### Étape 9 : montrer au porteur

`python unite.py installer ID`, puis `python unite.py combat ID` et `python presentation.py ID`. Montrer `dessin.png`, la marche en grand (`marche/marche_en_grand.mp4` : quatre directions côte à côte, ×1, ×0,5 et ×0,25) et un combat d'au moins 8 s d'affilée, recadré sur l'unité et agrandi ×2 (`--secondes` en suite continue, par exemple `12.9,13.9,…,19.9`). Filmer aussi aux vitesses du jeu : `--vitesse 1.5 --secondes 10,11.5,13` et `--vitesse 2 --secondes 10,12,14` (les secondes sont celles du combat, à espacer d'autant). La vidéo de combat seule, plateau entier pendant une seconde, ne permet pas de juger le mouvement (porteur, 24 décembre 2026). Si l'unité n'apparaît pas dans les premières vagues, ajouter `--vague 6` (Colosse, mission 62) ; capitaines de garnison, `--vague 5` : `garrison95play` montre sud-est, nord-est et sud-ouest, `garrison99play` sud-est, sud-ouest et nord-ouest. Pour le nord-ouest, ajouter `--campagne volcano62play --secondes 14,15,16` : la mission 41 ne montre pas cette direction, et la mission 62 ne la montre qu'à partir de 13 s.

La planche remplacée n'est retirée qu'avec l'accord du porteur, en donnant la liste et la taille des fichiers.

### Corriger une marche déjà publiée

Seulement avec l'accord du porteur. Fait pour la première fois sur le Capitaine humain (24 décembre 2026).

1. `python unite.py tout ID --sortie NOM` : un nouveau nom de sortie garde le rendu publié, qui sert de référence et de témoin.
2. Ne changer qu'un réglage. Comparer les pièces des images `id_*.png` des deux rendus : rien ne doit bouger en dehors de la partie corrigée (Capitaine : 0 pixel hors des bras et de l'arme).
3. `python avant_apres.py ID AVANT/planches APRES/planches SORTIE.webm` : les deux marches l'une sous l'autre, à l'allure du jeu à ×1,5, puis au ralenti.
   **Unité déjà adoptée** : ne pas toucher à son `unite.json`. Poser les réglages d'essai en mémoire et calculer une sortie séparée (modèle : `genoux_scripts/capitaine.py` et `avec.py`, hors dépôt), puis montrer l'ancienne et la nouvelle côte à côte.
4. `python unite.py installer ID --sortie NOM`, puis `python film_long.py DOSSIER CAMPAGNE FACTION VAGUE DEBUT SECONDES` : un combat d'affilée à ×1,5, à recadrer sur l'unité. Repérer les virages sur une planche d'images avant de choisir la fenêtre.
5. Le rendu adopté remplace ensuite `marche/`, référence des témoins.
6. **Avant de refaire une unité, vérifier que le rendu de travail est bien celui du jeu** : comparer ses planches à celles de `prototype/assets/animations/`. Le 25 décembre, `marche/` du Fantassin, du Colosse et du Brise-remparts avait été refait par une autre session, et les vues de droite du Guerrier orc venaient de la première chaîne. `python rapiecer.py ID AVANT APRES` reporte alors sur la planche du jeu la seule zone que la correction change (zone pleine, prolongée le long des contours décalés qu'elle touche : sinon points noirs, ou double trait au bas de la jupe) ; il annonce les pixels où la planche vient d'un autre rendu : regarder là le raccord en gros plan.
7. Passer les 48 poses des quatre vues en revue avec `cycle.py`, **sur toutes les unités qui partagent la cause**, et chercher les taches vues sur une seule pose : elles clignotent en jeu.

### Étape 10 : vérifier et publier

0. **Choisir la mission à filmer** : une route qui prend les quatre directions et une vague où l'unité arrive en nombre. Pour une unité neutre, la mission 62 (`volcano62play`) : quatre virages, vue nord-ouest comprise.
1. **Ajouter l'unité au test du survol** : une ligne `verify_body_of_unit("ID", faction du joueur, "Nom")` dans `test_animation_library.gd`. Il ne contrôle que les unités nommées ; le Fantassin n'y était pas au départ.
2. Suites ciblées : `test_animation_library`, `test_enemy_art`, `test_enemy_walk`, `test_elimination_signal`, `test_visuals_v331`.
3. Régression visuelle par lots en parallèle (`design/Regression_visuelle.md`), écarts regardés un par un : seule l'unité animée doit changer. Découper chaque zone modifiée dans la capture pleine taille, sinon on ne voit pas ce qu'elle contient. Renouveler les références des séries concernées, puis les recontrôler (écart 0,00). **Zéro écart pour une unité redessinée veut dire qu'aucune capture ne la montre** : c'était le cas du Colosse, qui n'arrive qu'à la vague 6. Une armée complète élimine les unités fragiles avant les virages : pour le Sanglier, la série `boar_*` ne pose que deux défenseurs. Ajouter alors une mission à `ATTACKER_VARIANTS` dans `visual_regression.py`, et la jouer avec le jeu publié (`--exe`) : elle doit signaler l'ancienne marche.
4. Régression complète (10 à 20 minutes selon ce qui tourne sur le PC), export et publication selon `.claude/skills/publier-version/SKILL.md`.
   Ne modifier **aucun** script, test, asset ni le GDD pendant la régression : elle refuse alors de conclure et il faut tout relancer. Les autres documents ne la gênent pas.

### Étape 11 : consolider

Ajouter la ligne du journal, compléter le registre, et remonter dans `defauts.json` ou dans les scripts ce qui servira à toutes les unités.

## 4. Fichiers

**Dans le dépôt**, `design/unites_3d/ID/` : `unite.json`, `peinture_{se,sw,ne,nw}.png`, `pieces_{se,sw,ne,nw}.png`, `entiere_VUE_PIECE.png` au besoin, `modele.glb` allégé, `references/`. Environ 4 Mo pour l'orc. Ces fichiers suffisent à tout refaire.

**Cas de l'orc.** Codex a peint les vues sud-est, nord-est, puis sud-ouest. La vue nord-ouest est encore composée par Claude Code avec les pièces de la vue nord-est : tête et jupe retournées, bras gardés du bon côté, sangle repeinte. Son script est dans `composition/`. C'est un dépannage, pas la méthode : composer aussi la vue sud-ouest a coûté sept retours du porteur, alors que la peinture de Codex a donné un bras juste du premier coup. Pour une nouvelle unité, Codex peint les quatre vues.

**Dans le jeu**, `prototype/assets/animations/ID/` : `walk_{se,sw,ne,nw}.png` et `animation.json`, au format de [Format_animations.md](Format_animations.md) (`directions: four`, mode `distance`, `body` pour la zone de survol). Les planches sont trouvées automatiquement à l'export ; aucune liste à modifier.

**Les scripts** de `prototype/tools/animation_3d/` :

| Script | Rôle |
| --- | --- |
| `unite.py` | Commande unique |
| `commun.py`, `defauts.json` | Chemins, couleurs des pièces, réglages communs |
| `b_modele.py`, `b_squelette.py`, `b_corps.py` | Étapes Blender 4.5.18 |
| `marche48.json` | Marche de référence, 48 poses (orc de Quaternius, CC0) |
| `cellules.py`, `decoupe.py` | Carte des pièces, découpe et palettes |
| `b_jambes_maillage.py` | Jambe entière prise dans un modèle de Tripo, pliée et peinte par `jambes.py` |
| `jambes.py` | Jambes en volume |
| `assemble.py`, `planches.py` | Traits et contour, planches du jeu. `assemble.py ID SORTIE 1,7,13` ne refait que ces poses, pour un essai |
| `orientation.py` | Oriente les os d'un bras sur la peinture |
| `anatomie.py` | Cahier des charges du corps, squelette posé sur les quatre peintures |
| `essai_jambes.py` | Comparer plusieurs réglages de `jambes` ou de `trait`, en gros plan, sans toucher à `unite.json` ni recalculer la marche |
| `cycle.py` | Les 48 poses d'une vue côte à côte, agrandies, depuis un rendu ou depuis la planche du jeu : contrôle à l'œil obligatoire |
| `coupes.py` | Cuisse qui sort à côté de la jupe, filets isolés : mesure sur les 48 poses des quatre vues |
| `controles.py`, `video.py` | Contrôles, images et gros plan |
| `decouverts.py` (et `b_places.py`) | Parties cachées qui se découvrent pendant la marche : mesure par pièce et planche `decouverts.png` |
| `rapiecer.py` | Reporter sur une planche déjà publiée la seule zone qu'une correction change |
| `etude.py` | Examiner une marche : `grand` (peinture et poses, même échelle), `zoom`, `trous`, `mouvement`, `centre` |
| `retouche.py` | Déplacer, effacer ou compléter un objet peint |

Valeurs de référence de l'orc : 48 poses, cases de 256 px, `display_height` 63,32, appui (128 ; 208,8), foulée 17,466 px de jeu, 5,3 Mo pour quatre planches, 34 px de haut en jeu.

## 5. Contrôles et seuils

Les seuils viennent de l'orc adopté. Ils signalent un problème ; ils ne valident pas un rendu.

| Contrôle | Seuil | Orc |
| --- | --- | --- |
| Pose fixe et peinture, surface commune du haut du corps | au moins 0,95 | 0,97 |
| Pieds sous le buste, écart moyen sur le cycle | au plus 32 px du rendu, viser 10 | 2 à 22 px |
| Genou, plus grand écart entre deux poses | au plus 11° | 10,2° de face, 5,5° de dos |
| Genou, pli maximal | au plus 100° | 72° |
| Pied, plus grand écart entre deux poses | au plus 7° | 6,2° |
| Glissement du pied à plat | au plus 0,6 px en jeu | 0,26 à 0,32 |
| Pire saut entre deux poses, par rapport à la médiane | au plus ×2 | ×1,6 et ×1,75 |
| Raccord de la dernière à la première pose | au plus ×1,5 | ×0,8 |
| Mains, arme, bouclier : pire pas d'une pose à la suivante, raccord compris, par rapport aux deux poses de chaque côté (1 px de tolérance) | au plus ×1,6 | ×0,8 à ×1,2 (Gardes, Chef de guerre) ; ×2 à ×2,6 au raccord avant correction (Fantassin, Brise-remparts, Colosse) |
| Marge au bord de la case | au moins 3 px | 38 px |
| Hauteur en jeu | taille visée ± 4 px | 33,6 et 36,7 |
| Écart de teinte entre les vues, par matière | au plus 16 sur 255 | 1 à 8 |
| Personnage livré : hauteur et ligne des semelles, d'une vue à l'autre | au plus 2 px de peinture | identiques entre sud-est et sud-ouest |
| Main qui tient l'arme, dans les quatre cartes des pièces | toujours la même | main droite |
| Arme à deux mains : écart entre les mains, variation sur le cycle | au plus 2 px du rendu | sans objet (Capitaine : 0,2) |
| Arme à deux mains : angle entre les mains et le manche, variation sur le cycle | au plus 1° | sans objet (Capitaine : 0,16°) |
| Arme à deux mains : main gauche plus près du fer que la droite, dans les quatre cartes | plus de 40 px de peinture | sans objet (Capitaine : 230 à 264) |
| Arme à deux mains : plus forte secousse verticale de l'arme, d'une pose à l'autre | au plus 2 px du rendu | sans objet (Chef de guerre : 0,9 à 1,1, contre 3,6 à 4,4 avant réglage) |
| Écart entre deux pièces voisines d'un bras | au plus 16 px de peinture | 1 px |
| Main au-delà du brassard, dans l'axe de l'avant-bras | plus de 10 px de peinture | 31 à 63 px |
| Main devant le poignet si l'avant-bras vient vers l'œil, derrière s'il s'éloigne | toujours | oui |
| Attitude d'un même os entre deux vues | au plus 50° | 44° à droite, 32° à gauche |
| Flexion du coude ; du poignet | au plus 150° ; 70° | 109° ; 32° |
| Poids des quatre planches | au plus 8 Mo | 5,3 Mo |

## 6. Registre des problèmes

« Réglé » : l'outil s'en charge. « À surveiller » : il faut regarder.

### Peintures et découpe

| Problème | Cause | Remède | État |
| --- | --- | --- | --- |
| Le rendu n'est « pas mon orc » : visage pauvre, corps maigre, traits absents | Le modèle 3D rendu perd la peinture, quels que soient teintes, traits ou ombrage | Animer la peinture elle-même | Réglé par la méthode |
| Jupe déchiquetée, lanières et bottes sales | Peinture étirée sur un relief dont les bords ne suivent pas le dessin | Découper en pièces, ne jamais étirer de biais | Réglé |
| Trou ou liseré entre deux pièces en mouvement | La partie cachée n'existe pas dans la peinture | Pièces prolongées sous leurs voisines | Réglé |
| « Doigt » qui ressort à côté du visage | Membre prolongé trop loin derrière la tête | Prolongement limité à 26 px | Réglé |
| **Pointes arrondies** (masse, épaulières, jupe, défenses) | Contour effacé puis retracé : un angle vif devient un arc | Trait peint gardé, `trait.peint` (Colosse) | Réglé |
| Épaulière lointaine qui bave en gris, sans ses traits | Attachée au bras, elle perdait son contour au profit du buste, du manche et du menton, qui passent devant | Donner l'épaulière **lointaine** au `buste` dans les quatre vues : elle tient au torse et garde ses traits. L'épaulière proche reste au bras (Colosse) | Réglé |
| Petit point noir rond qui apparaît dans certaines poses, à la jointure de deux pièces | Trou d'un ou deux pixels dans le rendu : il était contourné comme le bord du personnage | Trous bouchés avec la matière voisine **avant** de tracer (`assemble.py`). Pour trouver ce genre de cause, regarder `peint_NN.png` et `id_NN.png` avant de corriger (Colosse) | Réglé |
| Taches claires au bas du casque, contre le col | Les reflets du casque étaient prolongés dans la partie que le col découvre en marchant | Cette partie est peinte à l'ombre, sans reflet (`decoupe.py`, Colosse) | Réglé |
| Ergots noirs qui dépassent d'un bras ou d'un pommeau en marchant | Coin du contour de la voisine, resté collé à la pièce | Coins retirés près des voisines, sans toucher aux vraies pointes ; petits trous rebouchés (Colosse) | Réglé |
| Contour de la jupe deux fois trop épais, avec un filet de couleur | La cuisse cachée dessous dessinait aussi son contour | Contour des jambes dessiné seulement là où elles se voient (trait peint) | Réglé |
| Traits en pointillés, jour ou bavure entre deux pièces | Avec le trait peint, des pixels sombres restaient à la pièce de derrière, et rien ne se trouvait sous le trait de devant | Le trait va à la pièce de devant ; celle de derrière continue dessous, avec sa propre teinte (Colosse) | Réglé |
| **Pied peint du mauvais côté** : semelle vers nous sur un personnage de dos | Erreur de la peinture (Colosse, nord-ouest, pied gauche), trouvée par le porteur et non par l'agent | Sans effet dans le jeu : les jambes sont refaites en volume. Vérifier chaque pied à la livraison et le signaler | À surveiller |
| Filet de couleur le long d'un trait noir, là où deux pièces se touchent | Le noir épais d'une jonction contient deux traits, un par pièce ; celui de la pièce de derrière était recoloré | `trait.jonction` : ce trait est gardé, et prolongé un peu sous la voisine (Brise-remparts). Le Colosse garde l'ancien réglage, validé | Réglé |
| Liserés d'armure et traits droits qui ondulent quand le buste tourne (Brise-remparts) | Le relief et les poids du modèle, arrondi, déforment des plaques qui devraient rester rigides | `armure: true` : relief et poids très adoucis. Compléter par une amplitude plus faible (`marche.ampl.buste` 0,52, `bras.L` 0,36, `bras.R` 0,18) | Réglé |
| Trou entre le bras et le flanc quand le bras s'écarte | La partie cachée du buste s'arrêtait trop près du bras | Avec `jonction`, le buste se prolonge jusqu'à 40 px sous les bras | Réglé |
| Le décor se voit entre la barbe et le bras lointain, sur une vingtaine de poses (Brise-remparts, relevé par le porteur) | La peinture ne montre pas ce flanc, caché au repos ; la partie cachée calculée s'arrêtait sous la barbe | Peindre le morceau caché : `entiere_VUE_buste.png` et `entiere_VUE_jupe.png` (même taille que la peinture, transparents ailleurs). Avec `jonction`, ils s'ajoutent sous les pièces voisines. L'avant-bras lointain passe alors devant le buste dans `couches`. Exemple : `design/unites_3d/enemy.alliance.siegebreaker/references/retouches.py` | Réglé |
| Buste vu de face alors que le personnage marche de côté (Brise-remparts, sud-ouest, relevé par le porteur) | Bassin peint presque de face ; tête et épaules, elles, étaient tournées | Rotation du bas du buste, de la ceinture et de la jupe dans la peinture (`references/retouches.py`), peinture de Codex gardée dans `references/`. À vérifier à la livraison pour l'éviter | Réglé, adopté par le porteur |
| **Arme tordue** : le fer ne prolonge pas le manche (Capitaine humain, relevé par le porteur) | Manche et fer peints séparément de chaque côté de la main, 17 à 19° d'écart de face, 7° de dos | Peinture à reprendre par Codex avant toute découpe : l'arme est une pièce rigide, l'outil garderait la cassure dans les 48 poses. Livré droit du premier coup, avec la règle talon → pointe demandée à Codex | Réglé |
| Épée qui pointe vers l'arrière dans une seule vue (Garde royal, sud-ouest) | Vue peinte comme l'autre vue de face : la lame part vers la droite dans les deux | Lame, garde et pommeau de Codex repris d'une autre vue et retournés, une épée étant symétrique ; **la main ne se retourne pas** : poing redessiné du côté du pouce. Ce que l'ancienne lame cachait est dessiné dessous (`epee_sw` dans `references/retouches.py`) | Réglé, main à relire par Codex |
| Bouclier plus petit de dos que de face (Garde royal) | Tailles non comparées entre les vues | Bouclier peint agrandi autour de la poignée (1,22 en nord-est, 1,11 en nord-ouest), trait refait à 7 px, bras et corps reposés par-dessus (`bouclier` et `sans` dans `references/retouches.py`) | Réglé |
| Bouclier qui bascule d'environ 35° à chaque pas (Garde royal, premier essai) | L'outil le tournait avec la main, comme une arme | Bloc rigide avant-bras, main et bouclier, inclinaison réduite à 12 % de celle du bras (`bras_bouclier`) : ±2,3° au plus | Réglé |
| Jour entre le bouclier et la hanche de dos, pointe du bouclier coupée (Garde royal) | Ce que le corps et la jambe cachent n'est pas peint ; cela se découvre en marchant | `entiere_VUE_bouclier.png` : bouclier entier, pris tel quel par l'outil. **À demander dans la première commande de toute unité à bouclier** | Réglé |
| Fin filet noir qui dessine l'ancien contour du bras sur le bois du bouclier (Garde royal, de dos) | Bois presque noir (59, 50, 46), pris pour le trait du bras et emporté avec lui | `decoupe.py` : ce qui se voit du bouclier peint en entier lui appartient. Autour du bras, garder au moins 9 px de trait sur la peinture, sinon son contour est grignoté | Réglé |
| Gant de cuir réduit à des miettes brunes (Garde royal, nord-ouest) | Même cause : cuir presque noir | Cuir éclairci d'environ 30 % sur la peinture. **Une matière sous 70 de luminosité maximale se confond avec le trait** | Réglé |
| Bavures noires et dorées au bout d'une épée à moitié cachée (Garde royal, nord-ouest) | L'arme n'est peinte que par morceaux ; l'outil inventait la suite | `entiere_VUE_arme.png` : arme entière, d'un seul bloc | Réglé |
| Alerte « pieds sous le buste » à 47 px alors que le corps est droit (Garde royal, sud-ouest) | Le contrôle mesurait la jupe et le bouclier ensemble | `controles.py` mesure la jupe seule quand il y a un bouclier : 4 à 10 px | Réglé |
| Tache dorée et point noir sur la jupe, sous l'épée (Garde royal) | L'épée cache l'ourlet et la bordure ; l'outil prolongeait la couleur la plus proche. Le trait de la pointe, plus long que les autres, restait sur le tissu | Morceau caché dessiné dans `entiere_se_jupe.png`, pointe du trait raccourcie (`references/retouches.py`) | Réglé en sud-est |
| Filet noir et pointillés bleus à côté de la jupe (Garde royal) | Pan arrière visible derrière la jambe, partagé à moitié entre la jupe et la jambe | `vues.VUE.coupe` | Réglé en sud-est |
| Bottes à liseré doré que le dessin n'a pas (Garde royal) | Réglages repris du Capitaine sans relire la peinture | `matieres.lisere` et troisième valeur de `coque` à relire sur chaque peinture ; `teintes` à relever zone par zone, en mesurant la couleur de chaque numéro | Réglé |
| Buste, épaules et bras vus de face en sud-ouest (Capitaine humain) | Même défaut que le bassin du Brise-remparts, étendu à tout le haut du corps | Vue à repeindre par Codex : une rotation de la peinture ne suffit plus quand les épaules et les bras sont en cause. Livré juste du premier coup, avec un repère d'orientation | Réglé |
| Traits du buste coupés avant le manche ou la main, bande unie au bord (Capitaine) | L'outil recolorait une bande de 4 à 12 px au bord de la voisine, sans les traits ; tout trait proche était aussi donné à la pièce de devant | `trait.suite` : seul le contour de la voisine part avec elle, les autres traits continuent dessous | Réglé |
| Morceau « entier » de Codex décalé de quelques pixels par rapport à la peinture (bustes seuls du Capitaine) | Le morceau caché est un nouveau dessin, pas un calque | Ne pas l'utiliser au bord visible. Il a servi à refaire le plastron sous le manche, puis `trait.suite` a suffi | À savoir |
| Finitions à reprendre après un changement d'arme : plastron en deux tons, manche rogné, bout de contour manquant à la cape et à l'épaulière (Capitaine) | L'ancienne arme cachait ces endroits | `references/retouches.py`, moins de 2 % de la surface ; peintures de Codex gardées dans `references/` | Réglé |
| Tache noire entre la manche et le coude du bras lointain, sur certaines poses (Capitaine, de dos) | Manche et avant-bras en deux pièces : le trait de jonction prolongé dessous se découvre quand elles s'écartent | Tout le bras lointain dans la pièce `bras` | Réglé |
| Bavure dorée au ras du gant quand la main descend (Capitaine, sud-est) | Le galon de l'épaulière fait un V dont la pointe est cachée par la main ; l'outil prolongeait la couleur au hasard | Petit morceau caché dessiné dans `entiere_se_buste.png` par `references/retouches.py` : il s'ajoute sous la main, le visible ne change pas | Réglé |
| Filet de couleur claire, large d'un pixel, le long des pièces (Capitaine) | Couleur du bord divisée par sa transparence alors que le rendu ne l'exige pas | Corrigé quand `trait.suite` est réglé ; les unités déjà adoptées gardent leur rendu au pixel près | Réglé |
| Or et bleu plus vifs dans une seule vue (Capitaine, sud-ouest repeinte à part) | Livraison faite en deux fois | `accorde` dans `references/retouches.py` ramène ces deux matières à celles du sud-est | Réglé |
| Alerte de teinte « jupe » alors que le bleu et l'or sont identiques (Capitaine) | Bleu et or comptés ensemble : la valeur dépend de la part de chacun dans la vue | Tissu bleu compté à part dans `controles.py` | Réglé, contrôlé |
| Jambes désaxées par rapport au buste (relevé par le porteur) | `place` cale les épaules sur le squelette, pas la jupe sur les jambes : 57 px d'écart en sud-ouest, sans qu'aucun contrôle ne le signale | `vues.VUE.decale` déplace tout le haut du corps au-dessus des jambes, dans le repère de travail (vues de gauche retournées) | Réglé |
| Ergots noirs, crochet ou petite boule au bord d'une pièce qui s'écarte (Brise-remparts) | La partie cachée passait sous le contour extérieur de la voisine et en ressortait ; un angle rentrant noir partait avec la mauvaise pièce | Avec `jonction`, rien ne se prolonge sous un contour extérieur, et le noir loin de la matière d'une pièce ne lui appartient pas | Réglé |
| Tache brune au bord de la tête du marteau | La partie cachée de l'arme prenait partout la couleur du manche | Avec `jonction`, le bois ne se prolonge que depuis le manche | Réglé |
| Bout de bras qui part avec la barbe | Acier trop sombre pour recevoir un numéro, rattaché à la pièce voisine | Regarder `carte_VUE.png` autour des ombres ; poser un point dans la bonne pièce (`points`) | À surveiller |
| Éclat beige entre le manche et l'épaulière | Reste du fond de la planche de Codex, enfermé entre deux pièces | Effacé dans `peinture_VUE.png` ; regarder les petites zones numérotées isolées | À surveiller |
| Cape qui passe devant les jambes, ou décor visible quand une jambe s'écarte (Garde noir) | Une seule pièce de tissu dans la chaîne, la jupe, toujours devant les jambes | Pièce `cape` au fond, peinte en entier (`entiere_VUE_cape.png`) ; elle s'arrête sous le contour extérieur du bouclier, d'un bras ou de l'arme, sinon elle en ressort en ergot | Réglé |
| Griffures sombres sur la partie dessinée de la cape (Garde noir) | Bords mêlés de trait prolongés avec la couleur | Ne prolonger que l'intérieur franc de la matière, loin du trait (`cape` dans `references/retouches.py`) | Réglé |
| Trait mangé et métal en dents de scie entre l'écharpe et l'épaulière (Garde noir) | Sous la tête, l'outil prolonge le métal ; le trait peint s'amincit dès que la tête bouge | `entiere_VUE_buste.png` : le trait peint, puis du noir sous la capuche (`sous_la_capuche`), jamais à moins de 11 px du bord du personnage | Réglé |
| Ligne en dents de scie au milieu de la capuche (Garde noir) | Capuche et écharpe séparées par des points alors qu'aucun trait ne les sépare | Toute la zone à `tete` ; **relancer `pieces` après chaque changement de `zones`** : `tout` ne refait pas la carte | Réglé |
| Rivet de l'épaulière mordu par le bras, de dos (Garde noir) | Rivet donné au buste, alors que le bras passe devant lui | Le donner au bras, avec son contour | Réglé |
| Vues d'origine de 218 px de haut, trois fois plus petites que le sud-est (Capitaine orc) | Études de garnison dessinées à la taille de l'ancienne animation | Agrandies ×2,95 (`references/prepare.py`), bords resserrés : assez pour un rendu de 150 px. Accorder ensuite rouge, peau, cuir et les **deux** gris du métal, chacun à part | Réglé |
| Pièces ou teintes fausses après une retouche de couleur (Capitaine orc) | Les numéros de `zones` et de `teintes` suivent la taille des zones : une retouche les renumérote, souvent sans message | Régler les couleurs **avant** d'attribuer les zones. Sinon, faire correspondre anciens et nouveaux numéros par recouvrement, puis comparer les cartes des pièces | À surveiller |
| Bouclier devant la jambe, de dos (Capitaine orc) | Les jambes étaient dessinées sous tout le haut du corps | `vues.VUE.derriere` : `["bouclier"]` le place derrière les jambes, comme la cape | Réglé |
| « Pieds sous le buste » : 116 px d'écart annoncés à tort (Capitaine orc) | Un bouclier posé devant, aussi bas que les pieds, comptait comme un pied | Les pieds se lisent alors sur les jambes seules (`commun.x_pieds`) | Réglé |
| Bord dentelé de l'épaulière, ou traînées dessous, quand elle s'écarte (Capitaine orc) | Partie cachée prolongée au hasard | `entiere_VUE_PIECE.png` par `dessous()` de `references/retouches.py` : le trait, puis du noir ; `coupe` retire l'ergot sur la silhouette | Réglé |
| `installer` refusait une unité qui a une chute dessinée (Capitaine orc) | Autre taille de case | `installer` ramène ces planches à la nouvelle case et au même appui | Réglé |
| Pose sortie avec un buste rongé et un bras détaché (Éclaireur gobelin) | Deux sessions préparaient la même unité : le dossier de rendu `C:\Projet\.tools\animation_3d\ID` est commun à toutes les copies du dépôt | Une unité, une seule session. Après une collision, relancer `pose` avant de juger | À surveiller |
| « Main au bout de l'avant-bras » annoncée fausse alors que le bras est juste (Éclaireur gobelin) | Dague peinte avec le poing, dans la même pièce : la lame déplace le milieu de la main | `lame_dans_la_main: true` dans `unite.json` : `anatomie.py` mesure la main sans son acier | Réglé |
| Pieds toujours annoncés décalés malgré `decale` (Garde noir) | Pour une unité à bouclier, la jupe était lue sur une image faite avant le recentrage | `controles.py` et `etude.py centre` ajoutent `decale` | Réglé |
| Armure ou bouclier découpés n'importe comment (Garde noir) | Matières presque noires, prises pour du trait | `trait.clarte` | Réglé |
| Fausse alerte « pose fixe » à 0,89 et teinte « métal » à 21 (Garde noir) | La cape complète apparaît là où les jambes la cachent ; armure de deux gris, dont la part change selon la vue | `controles.py` : zone des jambes écartée quand il y a une cape ; gris sombre et gris clair comparés à part quand `trait.clarte` est réglé | Réglé, contrôlé |
| « L'animation du bras est trop rapide, pas coordonnée avec son corps et sa marche » (porteur, Chef de guerre) | 1. `deux_mains` appliquait le retard au rebond brut du squelette, puis la correction du rebond sans retard : l'arme montait et descendait deux fois par pas à contretemps du buste. 2. `gros_plan.webm` jouait toutes les unités à l'allure du Guerrier : cinq fois trop vite pour ce boss | `deux_mains.rebond: 0` ; nouveau contrôle « plus forte secousse verticale » ; `jeu` dans `unite.json` donne l'allure réelle à la vidéo | Réglé. Le Capitaine humain avait la même secousse (3,8 à 4,7 px) : repris le 24 décembre avec l'accord du porteur, 0,9 à 1,1 px |
| Éclats verts et rouges au coude, poignet qui s'ouvre, de dos (Chef de guerre) | Bras lointain coupé en trois petites pièces, dont une main fixée à l'arme. `CONTROLES` était au vert : seul le gros plan de chaque articulation, sur huit poses, l'a montré | Tout le bras visible dans `main`, sans `bras` ni `avant` | Réglé, à surveiller |
| Lambeaux rouges sans contour sous l'ourlet de la cape, de face (Chef de guerre) | La partie visible était prolongée en plus de la cape peinte en entier | `trait.cape_seule` | Réglé |
| Filet noir en zigzag dans la nuque, l'oreille ou la crinière quand la tête bouge (Chef de guerre) | Ombre prévue pour le bas d'un casque, posée 1 px trop loin dans une peau claire | `trait.tete_nue` | Réglé |
| Menton qui coule vers la main quand le visage touche le poing (Chef de guerre) | Sous la main, le menton n'a pas de contour peint : sa teinte s'y prolonge | Dessiner le contour caché dans `entiere_VUE_tete.png` et limiter la tête avec `coupe` | Réglé |
| Petite pointe noire au bout de la jupe, près d'un bras (Chef de guerre) | Bout de contour du bras donné à la jupe | `vues.VUE.coupe` sur cet endroit | Réglé, à surveiller |
| Contrôle des deux mains qui s'arrête ou crie à l'échange, de dos (Chef de guerre) | La cape cache la main droite et presque tout le bras | `controles.py` : avec `cape_devant` et une main cachée, il vérifie que la main visible est la gauche | Réglé, contrôlé |
| « Pieds à 140 px de la jupe » alors qu'ils sont centrés, de dos (Chef de guerre) | `etude.py centre` lisait le petit pan de jupe qui dépasse de la cape | Avec `cape_devant`, il lit la silhouette sous les bras, comme `controles.py` | Réglé, contrôlé |
| Contour et traits d'épaisseur variable | Traits de la peinture tournés et réduits avec les pièces | Traits effacés puis retracés à 7,5 et 6 px | Réglé |
| Taches de peau sur les bottes | Carte des pièces qui déborde sur la matière voisine | Teintes étrangères écartées de la palette ; corriger la carte | Réglé, à surveiller |
| Éclat sombre sur le manche | Zone du manche qui mord sur la lame | Refaire cette zone de la carte | À surveiller |
| Dos plus clair que la face | Deux peintures aux teintes différentes | `teintes_dos` ; mieux, le demander à Codex | Contrôlé |
| Petit rond noir qui flotte à côté d'une manche | Éclat de la carte des pièces : quelques pixels du bord attribués à une pièce éloignée, qui part avec elle | `cellules.py` rend à sa voisine tout morceau sans point posé dedans (Fantassin) | Réglé |
| Traits brouillés entre le poing et la manche | Avant-bras presque caché derrière le poing, découpé en croissant très mince | Le donner à `main` ; pas de pièce `avant` dans cette vue | Réglé, à surveiller |
| Contrôle de teinte en alerte sur un bras correct | Pièce faite de deux matières (manche d'acier et peau) : la médiane bascule de l'une à l'autre selon la vue | Métal, tissu rouge et peau comptés à part, sur leur partie éclairée (un bras surtout à l'ombre dans une vue donnait une fausse alerte pour le Colosse) ; prouvé avec une vue éclaircie de 25 | Réglé, contrôlé |
| Orc à 26 px au lieu de 34 | Échelle calée sur l'image avec ses marges | Hauteur mesurée sur le personnage | Réglé |

### Modèle et squelette

| Problème | Cause | Remède | État |
| --- | --- | --- | --- |
| Profil trop mince | Modèle créé à partir d'une seule vue | Trois vues dans Tripo | Réglé par la méthode |
| Poids du squelette impossibles à calculer | Blender échoue sur les petits objets et les maillages générés | Modèle agrandi ×10, poids par distance aux os, côtés séparés | Réglé |
| Tunique arrachée par le bras | Points du torse attribués au bras | Bras réservés aux points hors du torse, seuil à l'aisselle | Réglé |
| Marche à reculons | Orientation du modèle | Le personnage regarde vers −Y ; `rot_z` | À surveiller |
| Arme basculée ou devant le visage | L'arme suit tout le balancement du bras | Inclinaison limitée, bras porteur calmé (`bras.R` 0,25) | Réglé |
| **La hache passe dans la main gauche après un virage** | Vues de gauche faites en miroir des vues de droite | Quatre vues réelles ; les contrôles vérifient la main | Réglé, contrôlé |
| **Bras de l'arme mal formé dans une vue de gauche** : épaule absente, coude qui sort de la hanche, biceps sans muscle | Bras assemblé avec des morceaux de plusieurs vues, ou volume inventé pour boucher un trou | Partir du squelette : épaule lointaine de la vue de face, coude, axe de l'avant-bras, longueurs mesurées. Reprendre **d'un seul bloc** le haut du bras peint par Codex dans la vue opposée (nord-est pour sud-ouest), puis placer brassard et main sur l'axe de l'avant-bras | Réglé, à regarder dans chaque pose |
| **Main derrière le poignet** | Bras repris entier de la vue opposée : de dos, l'avant-bras s'éloigne et le brassard cache la main ; de face, c'est la main qui passe devant | Main dessinée devant le brassard ; `avantbras` corrigé dans `statique` | Réglé, contrôlé |
| **Poing vissé sur le brassard, sans poignet ni coude** | Main peinte de face (avant-bras censé être derrière) posée sur un avant-bras de profil, brassard couché à 18° au lieu de 39° | Comparer d'abord au modèle 3D dans la même attitude, puis reprendre le brassard et le talon de la main du **bras lointain** de la vue voisine : le bras gauche du sud-est, retourné, est un bras droit vu du sud-ouest | Réglé, à regarder |
| Une vue composée avec des morceaux d'autres vues reste « pas parfaite » après chaque retouche | Un haut de bras peint de dos ne devient pas un haut de bras de face : ni le deltoïde, ni le pectoral, ni l'emmanchure n'y sont dessinés | Faire peindre la vue par Codex dès le départ. Si un même membre est refusé deux fois sur une vue composée, arrêter les retouches et commander la peinture | Réglé pour la vue sud-ouest de l'orc, peinte par Codex le 22 décembre |
| `ArrayMemoryError` pendant un rendu | 16 processus lancés sans regarder la mémoire, avec beaucoup d'applications ouvertes | `commun.ouvriers` règle leur nombre sur la mémoire libre | Réglé |
| Encoche noire à l'aisselle ou au pli du coude, ombre baveuse sur un bras | Restes de contour de la peinture d'origine, devenus intérieurs quand la pièce sert dans une autre vue | Reprendre la chair voisine sur ces zones, sans toucher à la silhouette ; prolonger d'abord la chair hors du membre, sinon la reprise ramène du noir | Réglé |
| Coude ou poignet du squelette hors du membre peint après l'arrivée d'une nouvelle peinture | Orientation des os réglée sur l'ancien dessin | `orientation.py`, puis `pose` ; garder l'attitude à moins de 50° des autres vues | Outil |
| Ombres en petites facettes dans une vue, lisses dans les autres | Façon de peindre différente d'une livraison à l'autre | Le demander dans la commande ; invisible à la taille du jeu, visible en très gros plan | À surveiller (orc, sud-ouest) |
| Éclats de brassard collés autour du poing | La pièce « main » de la vue sud-est contenait deux bouts du brassard qu'elle cachait | Garder seulement la chair de la main ; à soigner dans la carte des pièces | Réglé |
| « Une texture disparaître/se découper durant l'animation » (porteur, 25 décembre 2026, bras du Colosse, sud-est) : bras coupé net sous l'aisselle, petit doigt bleu, puis le décor entre le bras et le torse. Même défaut trouvé sur les bras de l'Éclaireur gobelin de dos (trou noir derrière l'épaule) et du Colosse en nord-est et sud-ouest | Au repos, le torse cache le haut du bras. L'outil n'en invente que quelques pixels, avec les bouts de contour de la voisine ; le bras balance, ce moignon sort. Invisible sur la pose fixe comme dans `controles.py` | Peindre le membre entier, `entiere_VUE_bras.X.png` : contour qui remonte jusqu'à l'aisselle, teintes prolongées depuis le bord visible puis assombries vers le torse. Le nom va dans `vues.VUE.entieres` pour que rien de l'ancienne pièce ne reste. **`decouverts.py` mesure ce défaut sur toutes les pièces : le lancer sur chaque unité** | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Ergot noir de quelques pixels au bord d'une épaulière, d'un gant ou d'un casque, sur une partie des poses (Colosse, Capitaine orc, Brise-remparts) | Bout de contour d'une voisine resté sur la partie cachée | `vues.VUE.coupe` sur ce bout ; s'il laisse un trou, `entiere_VUE_PIECE.png` et `entieres` | Corrigé |
| Dégradé flou bleu et gris entre le casque et l'écharpe, joue disparue (Colosse, de dos) ; bavure grise entre l'écharpe et l'épaulière (Colosse, de face) | Bas de la tête et haut du buste inventés, jusque sur une zone que la peinture montre | Reprendre la peinture jusqu'au bord de la voisine, puis du noir dessous (`entiere_VUE_tete.png`, `entiere_VUE_buste.png`) | Corrigé |
| Trou dans le plumet, plaque dorée au cou, décor visible à la ceinture (Maréchal, sud-ouest, 26 décembre 2026) | L'épée, le poing et l'avant-bras levés cachent ces endroits au repos ; ils se découvrent quand le bras balance. Ni les contrôles ni la première relecture en gros plan ne les avaient relevés | Les reprendre à l'autre vue de face, presque le même dessin : recalage automatique de la tête, trois points pour le flanc, la ceinture et la tassette (`references/caches.py`). Bretelle, bord d'épaulière et médaillon complétés à la main. Recaler le casque à part du plumet, sinon son galon fait une marche | Corrigé |
| Avant-bras et poing éloignés en lambeaux, de dos (Maréchal, nord-ouest, 26 décembre 2026) | La cape les coupait net au repos ; la partie cachée gardait des bouts de cape bleue et de contour | Refermer la pièce sur une ligne dessinée, avec un trait à l'épaisseur de la peinture : `referme` de `caches.py`, puis `entieres` | Corrigé |
| Bord de cape denté et décor visible entre la cape et le bras armé, de dos (Maréchal, 26 décembre 2026) | Le bras cache le bord de la cape et le flanc ; la carte des pièces donnait à la cape un coin de pantalon, au coude un bout de ceinture | Bord de la cape refait le long d'une ligne (`cape`), côté de cuirasse et ceinture dessinés au-dessus de la tassette (`flanc_dos`) | Corrigé |
| Masse sombre à la base de la dague éloignée, de dos (Éclaireur elfe, 42 poses au nord-est, 22 au nord-ouest, 26 décembre 2026) | La cape cache la garde au repos ; l'outil prolongeait le trait de la cape. Relevé par `decouverts.py`, qui n'avait pas été lancé sur cette unité | Garde, bas de lame et gant dessinés (`references/caches.py` de l'elfe). `controles.py` signale ensuite un « accroc » de la main aux poses 36-37 : la garde repasse sous la cape, aucun saut à l'image | Corrigé |
| Pointe noire contre l'épée (Maréchal, sud-est, 18 poses) ; filet noir entre le bras éloigné et le torse (sud-ouest, 3 poses) | Bouts de contour de l'épée et du torse restés sur le bras | Retirés dans `caches.py`. Dans le relevé de `decouverts.py`, une partie redessinée compte encore comme cachée : regarder l'image avant de conclure | Corrigé |
| Une arme repeinte passe devant une partie que l'ancienne peinture montrait (marteau du Brise-remparts devant le casque, nord-est, 26 décembre 2026) | La nouvelle peinture ne contient plus le casque caché ; il manquerait quand la tête et l'arme bougent l'une par rapport à l'autre | Garder la pièce entière de l'ancienne découpe (`TRAVAIL/ID/VUE/pieces/tete.png`) comme `entiere_ne_tete.png`, et l'ajouter à `entieres` | Corrigé |
| La tête d'une arme ne tourne pas avec le corps (marteau du Brise-remparts, sud-est, relevé par le porteur le 26 décembre 2026) | Peinte au même angle à l'écran dans les deux vues de face, alors que le corps a fait un quart de tour ; relevé dès le 23 décembre, mais seulement signalé | Commander la vue à Codex avec une maquette de l'angle, essayée sur huit poses (`essai`) pour vérifier qu'elle ne touche ni la tête ni le visage. Demander aussi le bras entier sous la main et sous l'arme (`entiere_VUE_bras.R.png`) : sans lui, un jour s'ouvre au coude | Corrigé (`901f7b1b`) |
| Cuisses et coques de bottes noires après une peinture d'arme remplacée (Brise-remparts, 26 décembre 2026) | `teintes` relève la couleur des jambes à des zones numérotées de l'ancienne peinture ; l'une d'elles était sur le marteau | Écrire dans `teintes` les couleurs relevées avant le changement (14 valeurs, `VUE/palette.npz`). Comparer les jambes à l'ancien rendu, même quand seule l'arme change | Corrigé |
| Deux sessions rendent la même unité et s'écrasent les pièces | Le découpage écrit dans un dossier commun à l'unité, quel que soit `--sortie` | `ANIMATION_TRAVAIL=DOSSIER` avant la commande : tout le rendu va dans un dossier à part. Y copier d'abord les `zones_VUE.npy` de l'unité si elle a des `teintes` par zones | Réglé par l'outil |
| Épaule lointaine qui dépasse « comme un pouce » à côté du visage, ou au contraire **bras éloigné de l'axe du buste** | Attache choisie à l'œil : trop rentrée, il n'en reste qu'une bande ; trop écartée, le bras ne tient plus au tronc | Mesurer le bord du deltoïde de Codex dans la vue voisine et caler le bras dessus, au lieu de l'écarter du visage ; pièce entière (`entiere_…`) pour la partie cachée | Réglé |
| L'épaule glisse le long du buste pendant la marche | Le bras suit son articulation 3D (47 px de recul), le buste peint va dans l'autre sens (18 px) | `vues.VUE.epaule` : `{"bras.L": 0}` ; 1 suit l'articulation, 0 suit le bord du buste. Neutre par défaut | Réglé |
| Trait de la jupe deux fois trop épais dans une vue composée | La carte des pièces comptait l'ancien contour comme du tissu | Le contour peint n'appartient à aucune pièce ; reprendre les pixels d'origine des pièces inchangées | Réglé |
| Sangle qui change d'épaule, bras qui change d'attitude | Même cause | Même corps dans les quatre vues | Réglé, à surveiller |
| Le pied d'appui change dans un virage | Vues de gauche au même instant du cycle que leur miroir | Décalage d'un demi-cycle : le pied droit se pose à la pose 1 partout | Réglé |
| Phase des jambes inversée | Demi-cycle oublié | Pied droit posé à la pose 1, comme la marche source | Réglé |

Les remèdes sur les bras « composés » (morceaux d'autres vues, main passée devant, encoches effacées) sont gardés pour comprendre les défauts. Ils ne sont plus la méthode : la vue se peint. Le script de l'ancienne vue sud-ouest n'est pas dans le dépôt.

### Jambes et mouvement

L'unité qui grossit en tournant, l'avant-bras vu en raccourci et les épaules trop larges du modèle de l'orc sont traités aux étapes 2 et 6.

| Problème | Cause | Remède | État |
| --- | --- | --- | --- |
| Cuisses tordues, bottes sortant de la jupe | Jambes découpées dans une peinture aux jambes écartées, puis pivotées à plat | Jambes en volume | Réglé par la méthode |
| Pieds qui glissent | Foulée qui ne suit pas le recul du pied posé | Foulée calculée depuis les jambes | Réglé, contrôlé |
| Marche robotique, boiteuse | Rebond inégal entre les deux pas | Rebond moyenné sur les deux pas | Réglé |
| Genou qui claque | Pli brutal à la reprise d'appui (18,6° par pose) | Pli lissé sur le cycle | Réglé, contrôlé |
| Personnage accroupi | Hanche trop basse ou jambes trop longues | `hanche_u`, `cuisse`, `tibia` | À surveiller |
| Cuisse visible à côté de la ceinture | Jambe dessinée plus haut que la jupe | Masque au-dessus et à côté du tissu | Réglé, mais ce masque tranchait les genoux levés : ligne suivante |
| « Le genou est tronqué comme si un rectangle empêchait le genou de monter » (porteur, Capitaine humain, vues de dos) | Le masque de la ligne précédente était une ligne droite partant du coin de la jupe. Il enlevait jusqu'à 2 126 px de cuisse et de genouillère en nord-est, 1 595 en nord-ouest (image de 1024), genou levé. Il coupait dès l'adoption : les contrôles chiffrés ne le voient pas | `jambes.commun.genou: 0.75` : limite calculée sur la hanche et le genou du squelette, arrondie, qui ne touche ni genouillère ni botte | Réglé sur le Capitaine, puis le 25 décembre 2026, avec l'accord du porteur (« Oui, corrige-les »), sur les huit autres unités qui avaient la coupe. **Le réglage dépend de la jambe**, tableau « Choisir `genou` » de l'étape 6 |
| Cuisse ajoutée au mauvais endroit en corrigeant le genou : éclat gris entre la jupe et l'avant-bras (Garde royal), second contour autour du poing (Guerrier orc, nord-ouest), corne au bord de la jupe (Colosse, de face), éclats gris au-dessus de la jupe (Chef de guerre) | La cuisse gardée dépasse derrière une main ou un tissu, sur une bande plus mince qu'un doigt | `jambes.VUE.genou_fin`, ou `vues.VUE.genou_fin` pour une seule vue : largeur en pixels (image de 1024) sous laquelle le morceau reste caché. Ne pas l'employer avec un genou rond et nu : il devient pointu comme un pouce (Fantassin, Guerrier orc) | Réglé, regardé sur les quatre vues |
| Trois zones entourées par le porteur le 25 décembre 2026, après la première correction des genoux : cuisse coupée au-dessus de la botte (Colosse, Éclaireur gobelin, nord-est) ; paquet noir sous la main, bord doré rogné (Garde royal, sud-est) | Cuisse : `genou: 9` posé sur une jupe courte. Paquet noir : `comble` remplissait l'espace entre la main et la botte levée, alors qu'aucun genou ne s'y trouve. Bord doré : `genou_fin` trop large pour un ourlet mince. La première présentation avait été contrôlée sur les poses extrêmes seulement | Deuxième et première lignes du tableau « Choisir `genou` » ; `comble` limité aux vues de dos et aux unités dont `genou` est sous 2 ; `genou_fin` à la largeur du plus mince ourlet. Mesurer pose par pose ce que le filtre enlève : un saut de plus de 120 px (image de 1024) d'une pose à l'autre se voit | Deux des trois zones encore entourées à la présentation suivante : ligne suivante |
| « Il reste ceux-là » (porteur, 25 décembre 2026) : haut de botte collé à la ceinture et à l'avant-bras (Éclaireur gobelin, nord-est), corne bleue au bord de la jupe (Colosse, nord-est) | On corrigeait la découpe, alors que le genou montait trop haut derrière la jupe ; la corne avait été vue avant la présentation et laissée comme un détail | Genou baissé par `tangage` et `leve` dans les quatre directions, puis `galbe` de dos sur le Gobelin. La bosse restante du Colosse, d'abord rabotée dans la découpe, a donné la ligne suivante. **Un défaut qui revient deux fois au même endroit vient du geste ou du dessin, pas du réglage de découpe. Un défaut vu avant de montrer se corrige avant de montrer** | Réglé, regardé pose par pose ; validé par le porteur sur le Colosse le 25 décembre 2026 (« le genoux c'est bon ») ; autres unités adoptées le même jour (« Oui, avec le Capitaine ») |
| « La jonction botte genou/jambe ne fait pas naturel, c'est tout écrasé » (porteur, 25 décembre 2026, Colosse nord-est) | Jambe avant trop pliée : la cuisse, presque horizontale, sortait à côté de la jupe ; la raboter pour effacer la corne aplatissait le genou sur la botte | Proportions de la jambe de dos revues (`hanche_u`, `cuisse`, `tibia`, `voie`, `avant`), réglage de rabot retiré du code. Même bosse trouvée et corrigée sur l'Éclaireur gobelin, le Guerrier orc et le Fantassin. **Effacer un morceau qui dépasse ne rend pas une jambe naturelle : comparer la forme entière, de la hanche au pied, à la peinture** | Corrigé, regardé sur les 48 poses de dos ; validé par le porteur sur le Colosse le 25 décembre 2026 (« le genoux c'est bon ») ; autres unités adoptées le même jour (« Oui, avec le Capitaine ») |
| « ca me parait bien mais il reste tout de même ca » (porteur, 25 décembre 2026, Colosse de face) : dessus de cuisse plat en sud-ouest, bout de cuisse isolé en sud-est | Même jambe trop pliée que de dos ; la correction n'avait été cherchée que dans les vues entourées, et les vues de face avaient été laissées de côté | Mêmes proportions revues dans `jambes.se`, et sur le Guerrier orc et le Fantassin, qui avaient le même genou isolé. **Une cause trouvée dans une vue se cherche aussitôt dans les trois autres, et sur toutes les unités** | Corrigé ; validé par le porteur sur le Colosse le 25 décembre 2026 (« le genoux c'est bon ») ; autres unités adoptées le même jour (« Oui, avec le Capitaine ») |
| « D'autres problèmes... par pitié vérifie bien la cohérence physique des démarche frame par frame » (porteur, 25 décembre 2026, Colosse de dos) : haut de cuisse qui sort sur le côté de la jupe, près de la main en nord-est, en coin carré en nord-ouest | Fémur trop court et hanches trop écartées : la cuisse partait du bord de la jupe au lieu d'en descendre. Les poses avaient été contrôlées par sondage | `jambes.ne` : `cuisse` et `hanche_u` plus grands, `hanches` resserrées, `r_cuisse` et `galbe` plus petits (tableau de l'étape 6). Même défaut trouvé et corrigé sur le Guerrier orc, le Fantassin et l'Éclaireur gobelin. Trouvé aussi sur le Capitaine humain, déjà adopté : correction préparée à part, installée après l'accord du porteur. Revue des 48 poses des quatre vues rendue obligatoire, outils `cycle.py` et `coupes.py` ; elle a révélé les cinq lignes suivantes | Corrigé, regardé sur les 48 poses ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Anneau de cheville avalé par la botte quand le talon se lève (Garde royal, Garde noir, Capitaine orc, Chef de guerre, de dos) | L'anneau était attaché au seul tibia ; la botte, qui bascule, passait par-dessus | Cinquième valeur de `bande` : suivi du pied | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Petit reste de cuisse ou de revers au bord de la jupe, coloré mais sans contour (Guerrier orc, Fantassin, de face) | `morceaux()` rendait ces restes à la jupe, mais leur laissait leur couleur | `trait.cuisse: true`, unités sans `trait.peint` seulement | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| « Il reste que ca qui me "choque" le haut de la jambe » (porteur, 25 décembre 2026, Éclaireur gobelin, sud-ouest) : boule de cuisse à droite de la jupe, au-dessus de la botte levée | Même cause que de dos. Les vues de dos avaient été corrigées, `jambes.se` gardait les hanches écartées et le fémur court de `commun` ; la boule avait été vue au contrôle et jugée acceptable | Proportions de `jambes.se` revues (tableau de l'étape 6), `filet` en sud-ouest. **Une forme que la peinture n'a pas est un défaut, même petite : la corriger, ne pas la juger acceptable** | Corrigé, regardé sur les 48 poses de face ; neuf autres unités regardées de face à 12 instants du cycle au moins (24 pour le Guerrier orc et le Fantassin), sans la même boule ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Bosse isolée au bord de la jupe, contre le vide (Éclaireur gobelin et Colosse de face, Chef de guerre en nord-ouest) | La jupe coupe la cuisse en deux ; il en reste un bout sans suite | `ilot` | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Trait sombre qui clignote sur le dessus du pied (Éclaireur gobelin, sud-ouest 33 à 44 et sud-est 9 à 20) | Avec `coque`, le pli de la tige débordait sur le pied ; la limite posée en v0.342, à distance fixe de l'axe, ne suffisait pas | `jambes.py` : le pli s'efface en arrivant sur le pied, selon la distance au pied lui-même | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Languette grise sous la jupe, à côté du genou levé (Capitaine orc, nord-ouest 18 à 30) | Coin du bouclier, porté derrière les jambes, qui réapparaît de l'autre côté du genou : exact, mais illisible | `vues.VUE.bout` : un coin plus petit, coupé du reste et posé contre le vide, n'est plus dessiné | Corrigé ; adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Personnage massif qui semble marcher sur un seul pied | Marche vue trop de face : la jambe arrière disparaît derrière la jambe d'appui | `cap` plus petit **dans `jambes.se` et `jambes.ne`** (24 et −26 pour le Brise-remparts) et `voie` modérée : trop large, elle ramène les pieds l'un derrière l'autre. Pour le Colosse, seule la `voie` a joué : son `cap` de 29, posé dans `commun`, n'avait aucun effet | Réglé |
| « Lors de la montée du genou, il manque un chouillat de contour ou de texture » (porteur, Capitaine humain, nord-ouest) | Genou au plus haut, il reste entre la cuisse, la ceinture et l'avant-bras une poche de fond de 7 à 207 px (image de 1024), soit un à treize pixels de la planche : ni trait ni tissu, et elle clignote. Un filet de cuisse plus mince que le trait la bordait | `assemble.py`, `comble` : l'encre remplit le creux, entièrement sous 6 px de large, pas du tout au-delà de 12, sans saut entre deux poses ; le filet de cuisse devient du trait. Seulement près d'un genou levé plus haut que la jupe | Réglé sur le Capitaine, actif avec `jambes.commun.genou`. Premier essai trop court : un pixel vert restait près de la ceinture |
| Bord de jupe qui se replie | Tissu qui suit trop la cuisse | `jupe_suit` 0,6, amorti sous la ceinture | Réglé |
| Texture qui grouille sur les jambes | Grain calculé à l'écran | Grain attaché à la surface | Réglé |
| Épée qui s'arrête en bout de balancement puis saute avant de revenir (relevé par le porteur sur le Maréchal, 24 décembre 2026) | Dans `marche48.json`, la dernière pose de l'avant-bras et de la main droite de la source était fausse (écart 15 à 30 fois le normal) : 9,75° de saut au raccord. Toutes les unités en héritent sur le bras droit du repère de travail ; une longue lame l'agrandit. Le contrôle du raccord sur les images entières ne le voyait pas, les jambes y dominent | Dernière pose refaite au milieu des poses 47 et 1 (seuls `poignet.R`, `main.R`, `LowerArm.R`, `Middle1.R` changent). Angle de l'arme à l'écran lissé le long du cycle, raccord compris (`arme_lissage`, 0,03 du cycle), avant la butée douce. Contrôle 4 bis des mains et objets tenus. Regarder la vidéo en grand au ralenti, pas seulement le combat | Réglé, contrôlé ; Fantassin, Brise-remparts et Colosse rendus de nouveau (accroc ×2 à ×2,6 ramené à ×1,04–1,27). Une arme à deux mains, portée par la poitrine (Capitaine humain), n'est pas touchée |
| Jambes d'une unité fine trop épaisses dans les vues de dos, alors que la face est juste (Éclaireur elfe, 24 décembre 2026) | `defauts.json` règle `jambes.ne.epais` à 1,08 pour l'orc ; ce réglage par vue l'emporte sur `jambes.commun.epais` de l'unité | Pour une unité fine, régler l'épaisseur **dans `jambes.commun` et dans `jambes.ne`** (elfe : 0,6 et 0,63, pied 0,74) ; comparer les deux rangées de dos de `essai.png` à la peinture | Réglé, contrôlé |
| Tache sombre figée à côté de la pointe de la tunique pendant la marche (relevé par le porteur sur l'Éclaireur elfe, 24 décembre 2026) | Le pan arrière de la tunique, peint entre les jambes écartées, était rangé dans « jupe » : collé au bassin, il reste immobile pendant que les jambes en volume passent devant | Ranger ces morceaux vus entre les jambes dans une zone de jambe (ils ne servent plus qu'aux couleurs), puis relancer `pieces` : `essai` réutilise les pièces déjà découpées | Réglé, contrôlé |
| Jambes courtes et en boudins sur une unité élancée (même relevé) | Hanche de l'orc (`hanche_u` 3,15) plus basse que le haut des cuisses peintes : la jambe gagnée disparaissait sous la tunique | Mesurer le haut des cuisses peintes dans le cadre du rendu, régler `hanche_u` pour que la hanche y tombe (elfe : 3,85 avec cuisse 1,65 et tibia 1,6), puis l'épaisseur ; vérifier `pieds sous le buste` et régler `decale` si besoin | Réglé, contrôlé |
| Bottes de cuir dessinées comme des chaussons : pied arrondi, revers en simple anneau, pantalon uniforme (« mal designées », porteur, Éclaireur elfe, 24 décembre 2026) | Réglages de botte de l'orc gardés : pas de semelle ni de talon, tige fine, revers étroit et bas | Copier la botte peinte : `coque` (semelle, liseré, talon) avec `matieres` liseré et talon « semelle » et la teinte de la semelle prise sur la peinture, `r_tige` droit, `revers` haut sous le genou avec `r_revers` 1,15, `pied` plus long et `r_pied` plus plat, `lumiere_matiere.cuisse` plus contrastée. Comparer la moitié basse à la peinture **à la même hauteur de personnage**, pose par pose | Réglé, contrôlé |
| Pendant le pas : revers en bouée qui entoure le genou plié, botte tassée, genou en boule à côté de la tunique (porteur, Éclaireur elfe, 24 décembre 2026) | Revers trop large (`r_revers` 1,15) et collé au genou, tige courte dessous ; rotule de l'orc trop grosse pour une jambe fine ; genou levé haut | `revers` [0,28 ; 0,56] et `r_revers` 1,07 ; nouveau réglage `rotule` (1 par défaut, 0,75 pour l'elfe) ; `leve` 0,11. Contrôler au pixel les poses où le genou plie (13 et 25), pas seulement la pose de départ | Réglé, contrôlé |
| Cuisses en « pilones » vues de dos : droites, parallèles, aussi larges en haut qu'au genou (porteur, Éclaireur elfe, 24 décembre 2026) | Cuisse de l'orc presque cylindrique (rayons 0,80 et 0,62) et hanches écartées (1,8) : deux poteaux séparés dès l'entrejambe | Rayon du haut de la cuisse agrandi (`r_cuisse`, 0,8 par défaut) et `hanches` 1,25 : les cuisses partent de l'entrejambe et s'écartent vers les pieds ; modelé plus marqué (`lumiere_matiere.cuisse` 0,06 à 1,08) | Réglé, contrôlé |
| Jambes calculées qui restent des « pilones » malgré les réglages (porteur, Éclaireur elfe, 25 décembre 2026) | Une somme de cônes et d'ellipsoïdes ne donne ni genou, ni revers retourné, ni plis, ni pied chaussé | Jambe entière prise dans un modèle de Tripo : étape 4 bis. Un premier essai ne prenait que la botte et gardait la cuisse et les proportions calculées : refusé | Réglé par la méthode, adopté par le porteur le 25 décembre 2026 |
| Bottes justes, mais personnage raide, court sur pattes, « pas réaliste » à côté de la peinture (porteur, Éclaireur elfe, 25 décembre 2026) | **Posture fausse** : peint en fente basse, pieds écartés de 0,68 à 0,81 fois sa hauteur, il marchait debout sur des jambes raccourcies (écart 0,36 en moyenne) | Mesurer d'abord sur la peinture la longueur des jambes et l'écart des pieds. Une unité peinte en fente **court** : `appui` 0,38, `marche.course`, `recul_px` et `avant` agrandis jusqu'à retrouver l'écart peint (elfe : 0,60 à 0,76), jambes à leur vraie longueur, bassin bas | Réglé par la méthode, adopté par le porteur le 25 décembre 2026 |
| Genoux qui montent et se tassent quand les jambes se croisent, course « pas naturelle » (porteur, Éclaireur elfe, 25 décembre 2026) | Trois causes mesurées. 1. Jambe d'appui pliée à 65-80° comme en position accroupie, contre 40-55° dans une course ; la jambe levée l'étant autant, les deux se confondaient. 2. De face, le pied passait presque tout l'appui derrière le corps : cheville pliée à 71°, contre 35° au plus. 3. Le pied levé suivait une courbe toute faite, et le genou s'y adaptait. Un premier réglage gardait une 4e cause : pied posé hors de portée de la jambe, il avançait puis tombait d'un coup, avec la hanche | `envol` (jambes.commun) : la jambe levée suit des angles de cuisse et de genou, `[moment, cuisse, genou]`, et le pied en découle. Bassin haut (`hanche_u` 4,38 pour 3,87 de jambe), `avant` 1,3 dans les deux vues, `rebond` 0,3 (la hanche, cachée, suit peu le rebond du corps), vue des jambes plus plongeante (`elev` 28) pour que la pente du sol ne soit plus rattrapée par la hauteur des pieds. Contrôles ajoutés : genou d'appui, écart entre les deux genoux, cheville, secousse de la hanche, du genou et du pied. Tracer le chemin de ces trois points à l'écran avant tout rendu : un coin se voit tout de suite | Réglé, contrôlé, adopté par le porteur le 25 décembre 2026 |
| Genoux « pas assez arrondis », cuisse qui finit comme un bout coupé dans un seau quand la jambe plie (porteur, Éclaireur elfe, 25 décembre 2026) | Dans le modèle, le revers de la botte arrive au genou (4 % du tibia) ; sur la peinture, le pantalon descend encore sous le genou (revers à environ 30 %). Le pli se faisait donc dans le revers, et l'œil ne voyait que l'extrémité de la cuisse, avec une ombre noire autour | Pantalon refait d'un seul tenant, plié en courbe au genou, avec le haut du mollet visible ; botte descendue (`botte` 0,20) ; rotule éclairée, creux du genou sombre et trait de pli là où la cuisse recouvre le mollet. **Sur la peinture, mesurer où commence le revers par rapport au genou avant de régler une jambe** | Réglé, contrôlé, adopté par le porteur le 25 décembre 2026 |
| Jambes « pas bien centrées par rapport au buste », cuisse qui sort à côté du corps (porteur, Éclaireur elfe, 25 décembre 2026) | Le contrôle ne regardait que les pieds. Le milieu des hanches était à 24 px du centre de la tunique de face, 10 à 20 px de dos ; et les jambes étant vues de plus haut que le corps peint, la hanche du fond montait à hauteur du ventre | Recentrer par `x0` (et `decale` pour une seule vue) ; `roulis` abaisse la hanche du fond et relève l'autre jusqu'à les cacher toutes deux sous le tissu (elfe : 0,16 de face, 0,1 de dos), `hanches` 1,3. Rééquilibrer ensuite le pli des deux genoux, que `roulis` décale : `pente_cote`. `assemble.py` coupe aussi la cuisse entre la cape et la tunique. Contrôle ajouté : « bassin sous la tunique » (16 px au plus). **Tracer les hanches sur l'image avant de juger une jambe** | Réglé, contrôlé, adopté par le porteur le 25 décembre 2026 |
| Encoche dans la cuisse levée, au coin de la tunique (Éclaireur elfe, 25 décembre 2026) | La même coupe du haut de la cuisse creusait un angle entre le tissu et le genou | `assemble.py` comble ce creux quand les jambes viennent d'un modèle entier (`haut`) | Réglé par l'outil |
| Botte levée coupée en ligne droite à côté de la tunique (Éclaireur elfe, 25 décembre 2026) | La règle qui empêche la cuisse de dépasser des coins du tissu s'appliquait à toute la jambe ; une course lève la botte jusque-là | `jambes.py` marque le haut de la cuisse (`haut`), seul coupé par `assemble.py` | Réglé par l'outil |
| Botte levée et tibia coupés en ligne droite, de face aussi (Maréchal, poses 29 et 32, vu le 26 décembre 2026) | Même cause que sur les dix unités reprises le 25 décembre : réglages du genou jamais posés sur cette unité, faite avant eux | `genou` 9, `genou_fin` 21, `trait.raccord`. **Une unité faite avant un correctif de l'outil est à relire en gros plan après la fusion** | Corrigé |
| Coin de pantalon qui suit la tassette et non la cuisse (Maréchal, nord-est, 26 décembre 2026) | La carte des pièces rattachait ce coin à la jupe | `tassette` dans `references/retouches.py`, à relancer après `unite.py pieces` | Corrigé |
| Contrôle « pieds sous le buste » faux sur une longue fente : 90 à 107 px alors que la pose est centrée (Éclaireur elfe, 25 décembre 2026) | Il ne lisait que le pied le plus bas à l'écran : toujours celui de devant de face, celui de derrière de dos | Avec `maillage`, `controles.py` lit les deux pieds dans les jambes rendues (3 à 17 px) | Réglé par l'outil |
| Vidéo `.mp4` illisible dans le lecteur de Claude : cadre noir à 0:00 (porteur, 25 décembre 2026) | OpenCV écrit du MPEG-4 « Part 2 », que seul VLC lit | Passage en H.264 par `b_video.py` (`commun.film_lisible`), appelé par `presentation.py` et `unite.py combat` | Réglé par l'outil |
| Revers de botte confondu avec la tige | `matieres` par défaut donne la même matière à la tige et au revers | `matieres.revers` « revers » et zones du revers dans `teintes` | Réglé |
| « Cette bottine parfois perd de la texture à la jonction de la jambe » (porteur, Capitaine humain) : contour entaillé au bord du tabard, or de la genouillère qui apparaît d'un coup | Pour ne pas doubler le trait de la jupe, `assemble.py` effaçait le contour de la jambe là où elle dépasse de moins de 7 px (image de 1024). Un croisement en biais finit toujours par une pointe plus fine : elle perdait son contour | `trait.raccord` : tibia, genouillère et botte passent entiers derrière le tissu, la cuisse garde son contour partout où elle se voit. Effacement supprimé sur la cuisse aussi : essayé, il épaissit le noir à la ceinture | Réglé sur le Capitaine. Posé le 25 décembre 2026, avec l'accord du porteur, sur le Garde royal, le Colosse, le Garde noir, le Brise-remparts, le Chef de guerre, le Capitaine orc et l'Éclaireur gobelin |
| Unité qui court au lieu de marcher (Éclaireur gobelin) | La marche commune garde toujours un pied au sol | `jambes.commun.appui` sous 0,5 (0,36) : les deux pieds quittent le sol entre deux appuis ; `marche.course` : [hauteur du bond en px, moment du sommet dans le cycle], et `tangage` recalé sur l'appui court. `controles.py` lit les poses de pied à plat dans `tangage` | Réglé, contrôlé |
| Pli de tige dessiné en travers de la pointe du pied (Éclaireur gobelin) | Avec `coque`, le dessus du pied porte le même numéro de partie que la tige | Pli limité à la tige dans `jambes.py` | Réglé en partie ; complété le 25 décembre 2026 (« Trait sombre qui clignote ») |
| Quadrupède : voile clair ou sombre à côté d'une cuisse, d'une croupe | Le fondu du haut de la patte déborde de son contour et se découvre quand la patte bouge | `haut` en retrait du contour, `net` sur son bord. Chercher dans toutes les poses les zones semi-transparentes de plus de 2 px d'épaisseur : l'œil les manque sur une planche | Réglé dans `quadrupede.py` (Ours) |
| Quadrupède : trait noir ou pixels épars au pli d'une patte (cuisse, paturon) | La peau se replie sur elle-même et ses triangles se dessinent dans le désordre | Triangles retournés dessinés d'abord, puis du haut vers le bas de la patte ; attache haute et souple | Réglé dans `quadrupede.py` |
| Quadrupède : miettes noires sur le ventre ou les joues | Trait de la patte ou de la tête resté dans le tronc | Trait partagé donné à la pièce de devant, filets fins refermés ; regarder les poses où la patte s'écarte | Réglé, à surveiller |
| Quadrupède : la patte arrière éloignée passe devant le corps, de dos (relevé par le porteur) | Elle était dessinée devant le tronc | `ordre` : elle passe derrière la croupe, dont le bas est retracé par `bas` | Réglé |
| Quadrupède : croupe en double derrière la cuisse, bande sombre entre les pattes arrière (relevé par le porteur) | La cuisse était un volet posé sur un tronc complété avec son propre contour | `retient` et `derriere_contour` : le tronc s'arrête au bord de la cuisse | Réglé |
| Quadrupède : arrière-train en deux boules, comme des fesses humaines (relevé par le porteur) | Bord de la cuisse retenu contre le corps et croupe fermée par un trait horizontal | `retient.corde` : arrière de cuisse tendu de la queue au jarret ; la patte éloignée monte jusqu'à la queue, sans trait de croupe dessous | Réglé, accepté par le porteur |
| Quadrupède : de face, arrière-train en « capsule » quand la patte arrière avance (relevé par le porteur) | Bord de la croupe retenu avec le corps sur toute sa hauteur : il se referme à l'horizontale sous la cuisse | `retient.courbe` : croupe ronde de la queue au jarret. Le défaut corrigé de dos n'avait pas été cherché de face | Réglé |
| Quadrupède : croupe « pointue » de face (relevé par le porteur sur la première correction de la capsule) | Tout le virage du contour concentré sous la queue, puis une ligne droite jusqu'au jarret. Montré comme réussi parce que comparé à l'essai précédent, pas à la peinture | Courbure répartie, patte arrière moins avancée. Mettre la peinture au-dessus de l'avant et de l'après dans l'image de comparaison | Réglé, accepté par le porteur |
| Quadrupède : traits noirs froissés ou points clairs dans le pli d'une patte | L'encre peinte se replie avec la peau | `contour_vivant` : encre ôtée puis redessinée après la déformation, trous rebouchés | Réglé |
| Quadrupède : patte avant cassée en angle vif quand elle part en arrière (nord-ouest, vu avant de montrer) | Os du genou posé 15 à 20 px à côté du milieu de la patte dessinée : canon à 73° de la verticale, contre 64° dans la vue acceptée | Os recentrés sur la peinture ; angles comparés entre les vues | Réglé |
| Quadrupède : petite ombre froissée au creux du coude ou de la cuisse | Une touffe d'ombre peinte tombe juste sur le pli | `retouches` : la pointe de l'ombre est descendue sous le pli | Réglé, à surveiller |
| Quadrupède : éclats de fourrure sous le groin quand la tête bouge | Un îlot du tronc, complété sous la tête, dépasse de son contour | `efface` accepte plusieurs contours par pièce ; regarder les poses où la tête est haute | Réglé |
| Quadrupède : second contour ou touffe d'encre à l'épaule, à l'aisselle ou au flanc quand la patte proche s'écarte (Ours) | Le dessous a gardé le trait de la patte qu'il devait cacher | `gomme` ; regarder les poses où chaque patte est le plus loin | Réglé |
| Quadrupède : patte arrière éloignée prise pour une queue, de dos (Ours, vu avant de montrer) | Au bout du pas, elle dépasse seule derrière la croupe, sombre, rayée par ses ombres peintes | `foulee` 0,8, `decal` vers l'avant, ombres effacées par `retouches` | Réglé, à surveiller |
| « L'ours "boude", il tourne la tête complète quand il est de dos » (porteur, 27 décembre 2026) | La commande à Codex demandait une tête vue par l'arrière, sans museau ni truffe, et le repère l'effaçait. Accepté à l'arrêt, le défaut s'est vu en mouvement | De dos, le museau dépasse de la joue, de profil (Sanglier nord-ouest). Placer la tête par un **volume** (crâne, museau, oreilles) calé sur le sud-est puis vu de dos avec la même caméra (`tete_de_dos.py`, dossier de travail de l'Ours) ; projeter des points un par un avait inversé les oreilles. Vérifier **à l'arrêt, à taille de jeu** : où regarde l'animal ? | Têtes repeintes par Codex (`bb439574`), animées et acceptées par le porteur le 27 décembre 2026 |
| Tête repeinte seule, bien placée mais d'une autre finition que le corps : dégradés flous à bords droits, oreille en disque fermé, trait deux fois trop fin (Ours, vu avant de montrer) | Une retouche locale a été assemblée avec des formes ; la commande donnait la place, pas la finition | Dans une commande de retouche, donner aussi le modèle de finition (aplats nets, épaisseur du trait, base des oreilles dans le poil) et le comparer en gros plan. Mesures utiles : largeur du trait, part de surface en dégradé (12 % au sud-est, 22 à 28 % ici) | Réglé par la deuxième livraison (`bb439574`) |
| Tête repeinte sur un ancien corps : trait du cou coupé net au-dessus de l'épaule, poitrail coupé au carré sous la joue, bord de l'épaule crénelé (Ours, vu avant de montrer) | La peinture et son dessous ne portent pas le même trait au-dessus de la patte ; la retouche s'arrête sur un bord droit ; la zone de la patte suivait l'ancienne silhouette | Au-dessus de la patte, mettre dans le dessous le dessin de la peinture entière ; sous la joue, remettre l'ancien poitrail ; retracer la zone de la patte sur le bord extérieur du trait. Regarder **le cou quand l'épaule recule** et **sous le menton quand elle avance**, en gros plan. Vérifier aussi l'expression : une bouche qui sourit de dos contredit la face | Réglé (`finit.py`, dossier de travail de l'Ours) |
| `unite.py combat` : 240 images capturées, mais « ECHEC b_video.py » et un `brut.mp4` de 257 octets | Cadre trop large : doublée, l'image faisait 3 080 × 1 720, et OpenCV n'a rien écrit | Garder un cadre proche de celui par défaut (900 × 560). Les images restent dans `lot*/` : on peut les regarder et les monter à part | Contourné |
| Régression complète pleine de « Failed loading resource » juste après avoir intégré `main` | Les nouvelles images n'ont pas encore été préparées par Godot dans cette copie du dépôt | `Godot --headless --path prototype --import` après chaque fusion, avant les tests (une dizaine de secondes) | Réglé |
| Outil : une option ajoutée pour une unité en casse une autre (Ours, `bas` par vue, déjà le trait du ventre du Sanglier) | Nom déjà pris, vu seulement par le contrôle du témoin | Chercher le nom dans `quadrupede.py` et dans tous les `unite.json` avant de l'ajouter ; relancer le Sanglier après chaque modification de l'outil | Réglé (`hauteur_corps`) |
| Quadrupède : miettes de fourrure hors du trait au talon, au mollet, derrière la cuisse (Ours) | Peau tirée au-delà du contour redessiné, ou `zone` trop large | `efface` dans `contour_vivant` ; `zone` au ras du trait | Réglé |
| Quadrupède : raccords visibles le long du ventre, touffe du poitrail sans contour (relevé par le porteur) | Ligne assemblée de morceaux, chacun masqué à part | `bas` : un seul trait continu, la fourrure s'arrête dessus | Réglé |
| Quadrupède : aplat à bord droit ou jour clair quand une patte s'écarte | Parties cachées remplies par des formes grossières, trou sous la tête | `aplats` et `sous_tete` : teintes prélevées dans la peinture, bord courbe | Réglé, à surveiller |
| Quadrupède : fin liseré sombre là où la patte se fond dans la fourrure | Un complément ajouté sous la couche assombrissait ses pixels à demi transparents | Mélange corrigé dans `quadrupede.py` | Réglé |
| Quadrupède : liseré de fourrure au bord de la queue | Le tronc complété sous la queue dépasse quand elle balance | `efface` et `traits` : contour de la croupe prolongé sous la queue | Réglé, à surveiller |
| Quadrupède : bosse noire à la racine de la queue, de dos | Le haut arrondi de la patte arrière éloignée, prévu pour rester caché, dépasse au-dessus de la croupe | Commencer `entiere` sous le trait de la queue, et y descendre `attache` | Réglé |
| Quadrupède : cuisse à l'horizontale et contour enroulé, de dos, quand la patte avance | La pente du chemin relève le genou autant que le pied | `geste.genou` sous 1, `decal` plus petit, `attache` élargie jusqu'au bord avant de la cuisse | Réglé |
| Loup : vues de dos « bien trop fin et allongé par rapport aux autres vues », puis, une fois épaissies, « trop potelé des pattes ou autre » (porteur, 27 décembre 2026) | **Posture différente**, déjà dans les peintures : voûté tête basse de face, dos plat et tête haute de dos. Première correction fausse : j'avais mesuré l'épaisseur du corps et élargi le dessin, ce qui a grossi les pattes sans toucher à la posture | Un avis « trop fin » peut venir de la posture : tourner un mannequin 3D calé sur la vue réussie avant de corriger (étape 0 bis). Puis déformer les calques reçus vers cette silhouette, les animer, faire juger par le porteur, et donner ce gabarit à Codex à l'échelle 1 |
| Loup : de dos, « la démarche me parait toujours pas naturelle », « pas forcément non plus fidèle à la démarche qui est bonne de face » (porteur, 27 décembre 2026) | Deux causes. **Des réglages propres aux vues de dos** (`geste`, `decal`, `corps_bas`), ajoutés un par un pour cacher des défauts de dessin : l'avant-bras balayait 28° au lieu de 86°, le pied se levait de 25 à 37 px au lieu de 67 à 71. **Un ordre de dessin copié des vues de face** : la patte avant passait devant la cuisse, pourtant plus proche | `demarche_de` : même démarche que de face, posée en 3D. `ordre` : patte arrière proche en dernier. Mesurer les angles et la levée du pied dans les quatre vues avant de montrer : ils doivent être les mêmes. **Validé par le porteur** le 27 décembre 2026, avec les cuisses corrigées (ligne suivante) |
| Loup : de dos, cuisses « en rien comparables avec les cuisses arrières de la vue de face », « buste en dessous » bizarre, « raccord mal fait » (porteur, 27 décembre 2026) | Cuisse peinte 1,8 fois plus large que de face (325 à 341 px contre 176 à 182), jamais mesurée vue contre vue. Croupe trop basse, avec une bande crème qui pend quand la cuisse avance. Ancien contour de cuisse resté peint dans le dessous | Mesurer la largeur de chaque membre, perpendiculaire à l'os, dans les quatre vues (`larg.py`). Ellipsoïde ou cuisse : le même membre du même côté a la même largeur de face et de dos. Pour le gabarit, poser la patte peinte de face sur la hanche de dos (`ret3_h.py`) : seules les articulations changent. `attache` courte, au-dessus de la hanche, sinon la cuisse s'aplatit en avançant. Dessous : gris jusqu'en bas, contour relevé (`ventre.py`). **Validé par le porteur** le 27 décembre 2026 (« Oui, elles conviennent »), comme modèle pour Codex |
| Loup, de face : quand la patte avant proche se lève, bord plat en haut du coude et tache grise déchirée au creux | Coude plié à angle droit sur une patte peinte tendue. Six réglages (`canon`, `leve`, `epaule`) sans effet | Demander à Codex la même patte peinte pliée (`pliee_*.png`), option `pliee`. Le bord plat existait aussi en fin d'appui : elle sert du milieu de l'appui au retour vers l'avant | Réglé, adopté le 28 décembre 2026 |
| Loup : double contour transparent quand on passe d'une peinture de patte à l'autre | Fondu simple entre deux dessins qui ne coïncident pas, même posés sur le même squelette | Tirer les deux contours vers la même position (`reperes`), garder un seul contour à la fois et ne fondre que le pelage (`vers_pliee`, `fond_pelage`). Regarder les poses de bascule en gros plan | Réglé |
| Loup : peinture finale reçue, et pourtant trait coupé sur la queue, voile gris à l'épaule, patte du fond tranchée sous la queue | Contours de découpe (`haut`, `zone`, `garde`, `entiere`) calés sur le gabarit et gardés tels quels sur la nouvelle peinture | Calques livrés entiers : ne pas les découper (`zone` = toute la toile, `haut` hors toile, pas de `garde`). Ne garder que ce qui ôte un défaut de la livraison (éclat hors contour, filet clair au bord) | Réglé |
| Quadrupède : vues de gauche cassées, pattes coupées, queue absente | Coordonnées relevées sur la peinture à l'endroit, alors que l'outil la travaille retournée | Remplacer x par largeur − x dans tous les contours, et `F` positif. Des milliers de pixels d'écart « au repos » le signalent dès le découpage (141 309 contre 15 886 pour le Loup) | Réglé |

### Jeu et outils

| Problème | Cause | Remède | État |
| --- | --- | --- | --- |
| Sprites qui scintillent une fois réduits | Godot importe sans niveaux de réduction (`mipmaps/generate=false`) | `installer` force `true` ; `test_visuals_v331` le vérifie | Réglé |
| Flou au zoom ×2 | Cases de 128 px | Cases de 256 px | Réglé |
| « Glissement » de 3,6 px qui n'existe pas | Botte cachée par l'autre jambe pendant la mesure | Mesure sur le modèle ; image ignorée si la botte se cache | Réglé |
| Un réglage ne change rien | Image d'un rendu précédent | Le dossier de sortie est vidé avant chaque rendu | Réglé |
| Blender échoue en silence | Il rend un code de réussite même si le script plante | `unite.py` lit la sortie et s'arrête | Réglé |
| Images Blender introuvables, ou dossier créé à la racine du disque | Un chemin de sortie relatif part de la racine de `C:`, pas du dossier courant | Donner toujours un chemin absolu à Blender | Réglé |
| `--only` de la régression visuelle répond `ok=True` sans rien contrôler | Nom de capture inconnu, donc aucune capture | L'outil s'arrête maintenant avec une erreur ; lire quand même `captures=N` | Réglé |
| Contrôles beaucoup plus longs que d'habitude | Un autre jeu tourne sur le même PC ; certaines suites écrivent sans cesse sur le disque | Attendre, ne pas multiplier les processus, ne pas arrêter les programmes du porteur | À surveiller |
| Le survol d'une unité voisine ouvre la fiche de l'unité animée | La zone de survol suivait la case entière (63 px), marges transparentes comprises, et non le corps (39 px) | Champ `body` d'`animation.json`, écrit par `planches.py` ; `test_animation_library` vérifie que la zone couvre le corps sans déborder. Trouvé par la vérification du paquet, pas par l'œil | Réglé, contrôlé |
| Direction nord-ouest jamais vue | La mission 41 n'a pas ce tronçon | Mission 62, de 14 à 20 s | À faire à la main |
| Erreur de recopie dans une formule | Réécriture de la chaîne | Rejouer l'orc et comparer à la version adoptée après toute modification des scripts | Règle |

**Après toute modification des scripts**, relancer `tout enemy.horde.warrior --sortie verif` et regarder `dessin.png` : l'orc est le témoin. Comparer au dernier rendu de la chaîne, qui se rejoue au pixel près ; les planches sud-est et nord-est publiées en v0.334 viennent du rendu adopté juste avant et en diffèrent sur les contours. Rejouer aussi `enemy.alliance.infantry`, dont les planches de `verif` doivent être celles du jeu, à 0 pixel d'écart dans les quatre vues. Lancer les deux l'un après l'autre : en même temps, ils prennent plus de cinq minutes au lieu de deux et demie chacun.

## 7. Ce qui a été essayé et écarté

Ne pas y revenir sans élément nouveau.

- **Dessin pose par pose** (18 au 21 décembre). Trois tours de 24 poses. Chaque pose est un dessin indépendant : tête qui pulse de 2 à 6 %, botte qui saute de 10 px. Une marche n'est fluide que si ce qui ne bouge pas est identique au pixel près. Jugement : « clairement pas fluide du tout ».
- **Orc libre de droits** (Quaternius). Parfaitement fluide, mais « je ne veux pas de cet orc je veux le mien ». Sa marche est réutilisée.
- **Modèle créé en local** (TRELLIS.2). Une seule vue en entrée, profil trop mince ; environ 20 Go et plus d'une heure et demie d'installation. Hunyuan3D est exclu par sa licence dans l'Union européenne.
- **Meshy et l'offre gratuite de Tripo**. L'offre gratuite rend les modèles publics et n'accepte pas plusieurs vues.
- **Rendu du modèle en aplats et traits** (v0.333). Fluide, mais trop petit, flou au ×2, arme cachée, trop vif. Repris le 28 décembre 2026 pour le Bouquetin avec la texture peinte de Tripo : non retenu non plus (« Non, attendre Codex »), voir « Essai non retenu », section 3.
- **Teintes et traits ajustés sur ce rendu**. « Manque clairement de trait marqué », puis « mon orc est dégueulasse ».
- **Rendu doux du modèle brut**. « Compare TOUJOURS avec le modèle initial avant de me proposer quelque chose. »
- **Peinture projetée sur le modèle**. Première version acceptée dans l'esprit (« ENFIN ! »), mais finitions sales.
- **Vue composée avec des morceaux d'autres vues**. Sept versions refusées en une journée pour un seul bras, chacune corrigeant l'endroit entouré. La peinture demandée à Codex a réglé l'épaule, le coude et la main en une livraison.
- **Vues de gauche en miroir**. Deux peintures au lieu de quatre, mais l'arme change de main à chaque virage. « Il doit garder sa cohérence physique intégrale. »
- **Jambes en morceaux de peinture pivotés**. « Regarde toi-même, ça n'est pas possible ! »

## 8. L'histoire de l'orc, de A à Z

| Moment | Étape | Verdict du porteur |
| --- | --- | --- |
| 18 au 21 décembre | Trois tours de poses dessinées | « clairement pas fluide du tout » |
| 21 décembre, 12 h | Essai 3D avec un orc libre de droits | « parfaitement fluide », « je veux le mien » |
| 14 h | Planche de Codex : face, profil, dos, hache | « c'est prêt » |
| 14 h 20 à 19 h | Modèle local, squelette, premier rendu | « ça manque de détail » |
| 19 h à 20 h 40 | Choix de Tripo, abonnement, modèle à trois vues | « Concluant, on avance » |
| Soir | Marche installée, v0.333 publiée | Accord de publication, puis retour sur les traits |
| 23 h 50 à 0 h 40 | Trois rendus du modèle | Refusés |
| 22 décembre, 1 h | Peintures projetées sur le squelette | « ENFIN ! … ALLELUJAH ! », finitions à reprendre |
| 1 h 20 à 1 h 50 | Découpe en pièces | « tout est bon SAUF la partie basse du corps » |
| 1 h 50 à 2 h 10 | Jambes en morceaux pivotés | Refusées |
| 2 h 10 à 2 h 40 | Jambes en volume | « Oui, on garde » |
| Matin | Chaîne réécrite, rejouée, documentée | « attention […] mon orc qui a une hache en main droite ne doit pas l'avoir en main gauche après un virage » |
| Matin, suite | Vues sud-ouest et nord-ouest composées, plus aucun miroir | « il y a de fortes incohérences sur le bras droit qui n'est physiquement pas bien placé ou visuellement bien formé » |
| Matin, suite | Bras droit raccroché à l'épaule ; volume d'épaule inventé dans la vue sud-ouest | « l'épaule/le bras/le biceps n'a pas une structure naturelle et est tout déformé » ; « il faut vraiment que tu regardes la cohérence structure du corps de l'unité » |
| Matin, suite | Bras complet de Codex repris d'un seul bloc dans la vue opposée | « ton bras est bien », mais « ta main est derrière le poignet […] prends du recul sur la structure de l'unité » |
| Matin, suite | Main passée devant, brassard couché ; quarante-neuf contrôles d'anatomie réussis, annoncé « juste » par Claude Code | « comment ça le "bras est juste" ? regarde bien la tronche, il faut qu'il y ait de la cohérence physique » |
| Matin, suite | Bras comparé au modèle 3D dans la même attitude, puis reconstruit : avant-bras levé, poignet, paume | « le bras me paraît bien physiquement mais sa jonction buste/épaule me paraît éloignée de son axe » |
| Matin, fin | Épaule calée sur celle de Codex et rendue solidaire du buste | « bof toujours pas parfait » |
| Après-midi | Vue sud-ouest peinte par Codex, à la place de l'assemblage ; place et os recalés | « tu peux publier » |

Heures de Paris, relevées dans les échanges. Entre la bascule en 3D et l'adoption : environ 14 h 30, attentes comprises. La plus grande part est passée à chercher la méthode ; les trois dernières étapes, qui sont la méthode, ont pris environ une heure et demie.

**Ce qui aurait fait gagner le plus de temps**

1. Partir tout de suite des peintures, au lieu de chercher à les retrouver dans un rendu 3D.
2. Comparer chaque essai à la peinture, pas à l'essai précédent.
3. Changer de méthode dès le deuxième refus.
4. Avoir une carte des pièces dès la livraison.
5. Commander les quatre vues dès le départ, au lieu de découvrir en jeu que la hache changeait de main.
6. Demander la peinture manquante dès le deuxième refus d'un même bras : sept versions composées ont occupé plus de temps que la peinture, son calage et ses contrôles réunis.
7. Regarder en gros plan ce que les chiffres ne voient pas. Quarante-neuf contrôles d'anatomie passaient sur un bras que le porteur refusait au premier coup d'œil.

## 9. Journal des unités

| Unité | Date | Réglages propres | Allers-retours avec le porteur | Problèmes nouveaux |
| --- | --- | --- | --- | --- |
| Guerrier orc `enemy.horde.warrior` | 22 décembre 2026, v0.334 | Carrure, calage, lumière du dos, teintes du dos, place et bras de la vue sud-ouest | Une vingtaine, dont trois rendus, une paire de jambes et sept bras droits refusés (section 8) | Tout le registre ci-dessus ; genou levé arrondi de dos ; vues de face inchangées repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Fantassin humain `enemy.alliance.infantry` | 22 décembre 2026, v0.335, adopté par le porteur (« Oui, on la garde ») | Épaules resserrées, bras de l'épée orientés dans les quatre vues, même échelle partout, épaules attachées au buste | Un seul : adopté à la première présentation | Éclats de carte, avant-bras en croissant, échelle différente par vue, teinte de deux matières. Moins d'une heure, sans commande à Codex ni Tripo ; genou levé arrondi de dos repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Colosse troll `enemy.horde.colossus` | 22 décembre 2026, adopté par le porteur (« Oui, on la garde ») | Trait peint gardé, bottes d'armure, pieds plus écartés, épaulières lointaines au buste | Un pied mal peint, relevé par le porteur avant l'animation ; marche adoptée à la première présentation | Pointes arrondies, traits partagés entre pièces, épaulière lointaine, jambe arrière cachée, pied peint du mauvais côté. Sans commande à Codex ni Tripo ; genou levé, haut de botte et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Brise-remparts nain `enemy.alliance.siegebreaker` | 23 décembre 2026, adopté par le porteur (« Oui, on la garde ») | Trait peint de 7 px avec jonctions, armure rigide, bottes de quatre matières, jambes courtes, balancement réduit | Un seul retour, adopté à la deuxième présentation : flanc manquant sous le bras, bassin sud-ouest peint de face, jambes désaxées | Les trois défauts relevés, liserés qui ondulent, ergots aux jonctions, trou au flanc, couleur du manche sur la tête du marteau, marteau peint sous le même angle dans deux vues. Sans commande à Codex ni Tripo ; bout de botte de dos et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Capitaine humain `enemy.alliance.garrison` | 23 décembre 2026, v0.338, adopté par le porteur (« Oui, on la garde ») | Arme à deux mains (`deux_mains`), traits prolongés (`trait.suite`), bras lointains d'un seul bloc, armure rigide, bottes d'acier à bandes d'or, pied réduit (0,66 de face, 0,62 de dos) | Un retour avant l'animation : hallebarde tordue sur la peinture ; une livraison de Codex. Marche adoptée à la première présentation | Arme tordue, vue sud-ouest de face, traits coupés au bord des pièces, taches noires au coude lointain, galon caché par la main, filet clair au bord des pièces, teintes d'une vue repeinte à part Bras repris le 24 décembre avec l'accord du porteur : `deux_mains.rebond: 0`, secousse de 3,8–4,7 px à 0,9–1,1 px ; contour des bottes repris le même jour (`trait.raccord`) ; genou levé tranché de dos et creux sous l'avant-bras, repris le 25 décembre (`jambes.commun.genou`) ; version corrigée adoptée par le porteur le 25 décembre (« Oui, on la garde ») ; cuisse et anneau de cheville de dos repris le même jour, adoptés (« Oui, avec le Capitaine ») |
| Garde royal `enemy.alliance.guard` | 23 décembre 2026, v0.339, adopté par le porteur (« Oui, on la garde ») | Bouclier sanglé (`bras_bouclier`), bouclier et épée peints en entier de dos, jupe coupée derrière une jambe (`coupe`), armure rigide, bottes d'acier | Adopté à la première présentation, sans retour ; retouches de peinture faites sans Codex, faute de quota | Bouclier : bascule, taille, partie cachée ; matières presque noires prises pour du trait ; épée à contresens dans une vue ; botte, genouillère et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Garde noir `enemy.horde.guard` | 23 décembre 2026, v0.340, adopté par le porteur (« Oui, on la garde ») | Cape derrière les jambes (`cape`), unité sombre (`trait.clarte`), genouillère (`ecusson`), haut du corps recentré de dos (`decale` 26) | Adopté à la première présentation, sans retour ; retouches de peinture faites sans Codex, faute de quota | Cape, trait mangé sous la capuche, rivet mordu par le bras, carte des pièces non refaite, trois contrôles à corriger ; contour des bottes repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Chef de guerre orc `enemy.horde.warchief` | 24 décembre 2026, v0.341, adoptée par le porteur (« sinon ca va me parait bien ») | Cape sur tout le dos (`cape_devant`), hache à deux mains, trait de 7 px, bottes cloutées, menton et jupe limités (`coupe`) | À venir ; retouches de peinture faites sans Codex, faute de quota | Lambeaux sous l'ourlet, filet dans la nuque, menton qui coule vers la main, bosses au genou de dos, deux contrôles à corriger ; botte arrière de face, revers de dos et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Capitaine orc `enemy.horde.garrison` | 24 décembre 2026, adopté par le porteur (« Oui, on la garde »), v0.342 | Petites vues agrandies et accordées, bouclier devant de face et derrière les jambes de dos (`derriere`), bottes massives, sans cape. Chute dessinée du sud-est remplacée par le fondu commun | Adopté à la première présentation, sans retour ; choisi à la place de l'Éclaireur gobelin, jugé moins simple | Zones renumérotées, faux écart des pieds, bord d'épaulière, chute à remettre à l'échelle. Sans commande à Codex ni Tripo ; bout de botte de dos et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Éclaireur gobelin `enemy.horde.scout` | 24 décembre 2026, adopté par le porteur (« Oui, on la garde »), v0.342 | Première unité qui court : appui court et bond (`appui`, `marche.course`). Une dague peinte dans chaque poing, sans cape. Peintures de Codex reprises de `design/essais/eclaireurs_v0326/scout_gobelin.png` | Adopté à la première présentation, sans retour ; écarts du coude et des pieds signalés au porteur avant son accord | Trois contrôles restent à revoir : coude droit plus haut en sud-est que dans les autres peintures ; écart moyen des pieds de 33,1 px en sud-est et 32,7 en sud-ouest pour 32 admis, seuil réglé pour des marches (45 px depuis la reprise de la cuisse, mesurés à hauteur de cuisse ; 21 et 18 px par rapport à la jupe). Sans commande à Codex ni Tripo ; haut de botte de dos et contour repris le 25 décembre 2026, adopté par le porteur le 25 décembre 2026 (« Oui, avec le Capitaine ») |
| Maréchal `enemy.alliance.marshal` | 24 décembre 2026, jugé « bien mieux » par le porteur après la correction de l'épée ; publié en v0.345 | Cape longue sur le dos, complétée derrière les jambes de face, bottes d'acier à bandes d'or, peintures de `chefs_v0326` | Deux : vidéos trop rapides pour bien voir l'unité ; saccade de l'épée en bout de balancement | Accroc de la marche commune au bras droit, inclinaison de l'arme lissée, contrôle des mains et objets tenus, vidéo en grand (`presentation.py`). Repris le 26 décembre 2026 avant publication : genou et bottes, parties cachées des quatre vues (`references/caches.py`), pas encore jugé par le porteur. Sans commande à Codex ni Tripo |
| Éclaireur elfe `enemy.alliance.scout` | 25 décembre 2026, adopté par le porteur (« Oui, l'adopter ») ; publié en v0.345 | Jambes entières tirées d'un modèle Tripo (étape 4 bis), course en fente (`appui` 0,33, `envol`), pantalon d'un seul tenant, bassin centré (`roulis`) | Une dizaine, presque tous sur les jambes : pan de tunique, bottes, cuisses en « pilones », posture, genoux au croisement, genoux arrondis, centrage | Toute la série « Éclaireur elfe » du registre. **Leçon : sur une unité fine, mesurer d'abord sur la peinture la longueur des jambes, l'écart des pieds, la place des hanches et du revers ; passer au modèle dès le premier refus des jambes calculées** |
| Ours sauvage `enemy.neutral.bear` | Commencé le 26 décembre 2026 ; deux marches **refusées par le porteur** : corps figé et pattes arrière trop petites, puis dessin lui-même (corps tassé). Nouveau sud-est de Codex **accepté à l'arrêt** par le porteur le 26 décembre 2026 ; marche de cette seule vue **acceptée en vidéo** par le porteur le 27 décembre ; trois autres vues acceptées à l'arrêt le même jour, puis animées ; têtes de dos repeintes (il « boudait »), **marche adoptée** le 27 décembre 2026 (« Oui, on le garde »), publiée en v0.349 | Marche à quatre temps, pieds à plat. Premier essai des vues `dessous_*` de Codex | Aucun pour l'instant | Une livraison de Codex, sans modèle Tripo. Huit essais avant de montrer, presque tous sur les raccords découverts par les pattes et la jonction sous la queue |
| Loup de meute `enemy.neutral.wolf` | Commencé le 26 décembre 2026 ; quatre vues animées et essayées en combat le 27 décembre 2026 sur `feature/unite-loup`. **Vues de dos refusées par le porteur** le même jour (« bien trop fin et allongé par rapport aux autres vues ») : première correction, plus épaisse, refusée aussi (« trop potelé des pattes ou autre ») ; gabarit dans la posture de face, tiré d'un mannequin 3D ; sa démarche refusée à son tour (« pas naturelle »), refaite d'après celle de face (`demarche_de`), cuisses et dessous du corps corrigés, **modèle validé par le porteur le 27 décembre 2026 (« Oui, elles conviennent »)**. Repeint par Codex et animé le 28 décembre 2026, avec la patte avant pliée de face ; **marche adoptée par le porteur le 28 décembre 2026 (« Oui, l'adopter »)**, publiée en v0.351. **Trot refusé par le porteur** (« moins naturel que la précédente démarche »), remplacé par la marche du jeu ; deuxième version **validée le 27 décembre 2026** (« Oui, elle me convient »), pour la vue sud-est | `marche_approuvee.json` : pas et appuis de la marche approuvée le 2 novembre 2026, cadence inchangée | Le trot, choisi pour moins étirer les pattes. Remède : relever la démarche approuvée et plier la patte de profil | Une livraison de Codex en calques entiers (`loin_*`, `queue_*`), sans modèle Tripo. Il manquait `pres_*`, le haut des pattes proches ; Codex l'a livré pour les quatre vues. **Leçon** : comparer la posture des vues entre elles avant de commander les calques |
| Sanglier sauvage `enemy.neutral.boar` | Commencé et **adopté** le 26 décembre 2026 (« Oui, on le garde »), installé sur sa branche le même jour, publié en v0.345 | Premier quadrupède, trot. Quatre vues animées : sud-est et nord-est depuis `design/essais/sanglier_virages/`, sud-ouest et nord-ouest depuis les peintures de Codex (`1ae4d5f0`) | Sept retours du porteur : quatre sur le premier essai (refusé), puis « grosses fesses », « capsule » et « pointu » | Un modèle Tripo retenu sur deux essais, utilisé comme repère de pose. Avant éloignée du nord-est composée, sabot arrière éloigné complété. Les trois reprises de l'arrière-train viennent d'une cause corrigée dans une seule vue et d'un essai jugé contre l'essai précédent |
| Bouquetin des crêtes `enemy.neutral.ibex` | Commencé le 28 décembre 2026 (« Oui, le Bouquetin ») sur `feature/unite-bouquetin` ; **en attente de la peinture sud-est de Codex** | Aucun encore ; vues tirées d'un modèle Tripo non retenues (section 3) | Un : « Non, attendre Codex » | Texture avec ou sans « Supprimer l'éclairage » ; trait à tracer vers l'intérieur ; petits trous du modèle entourés d'un point noir |

Noter à chaque unité le temps passé et le nombre d'allers-retours : c'est la mesure de l'industrialisation. Objectif proposé pour la suivante, à confirmer par le porteur : une livraison de Codex, un calage, une présentation, au plus deux retours.

## 10. Ce qui n'est pas encore éprouvé

- **Une morphologie éloignée de l'orc.** Le Fantassin, le Colosse, le Brise-remparts, le Capitaine, le Garde royal, le Garde noir et le Chef de guerre ont pris le squelette de l'orc, mais ils sont trapus comme lui. L'Éclaireur elfe, fin et armé de deux dagues, a confirmé la limite : le tronc et les bras ont suivi, mais pas les jambes calculées (étape 4 bis). Les capes du Garde noir et du Chef de guerre s'arrêtent aux mollets ; une cape qui traîne au sol n'est pas éprouvée.
- **La vue nord-ouest de l'orc** reste composée par Claude Code. Le porteur n'y a rien signalé.
- **Attaque, mort, coup reçu, repos.** Les pièces et le squelette existent, mais aucune de ces animations n'a été faite ainsi.
- **Allures différentes** (éclaireur pressé, colosse lourd). La marche source est unique ; `marche.ampl`, `recul_px` et `leve` la modulent. Une course demanderait sans doute une autre source.
- **Se passer de Tripo pour toutes les unités.** Fait pour le Fantassin avec le `modele.glb` de l'orc. À essayer sur une carrure différente avant le 21 janvier 2027, tant que l'autre voie reste ouverte.
