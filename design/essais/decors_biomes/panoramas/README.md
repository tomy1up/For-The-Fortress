# Atlas des 200 missions · 29 décembre 2026

Études à juger dans `dist/qaMondes/galerie.html`. Les flèches changent de mission, la barre d’espace compare le décor à une capture de combat sur copie d’essai Godot v0.347. « Sorties » simule les premiers pas du Loup de meute, avec sa planche de 48 images. Le début et la fin de la boucle sont estompés. La simulation ne change ni les distances ni le temps de jeu. Aucun branchement en production.

Les deux premiers biomes conservent les 21 compositions des études locales du Gué et des Ardoises. Les missions 41 à 200 utilisent 49 peintures complètes. Plusieurs cartes partagent un même lieu selon leurs axes d’arrivée. Le cadrage, les passages et le pavage dépendent de la carte. Les sorties complètes restent locales.

- Les Marais alternent sous-bois, roseaux et cloîtres noyés. Les Cendres opposent basalte fendu et métal riveté. La Citadelle traverse glacis, cours et halls.
- Le Désert passe du grès rouge aux tombes enfouies. Les Mines suivent les veines minérales, les treuils et les soutènements. Les Nuées alternent jardins et corniches.
- La Côte donne accès par la coque d’une épave ou par un récif. La Nécropole mêle racines mortes, grilles et cryptes.

## Refaire les essais

Depuis `dist/qaMondes`, utiliser Node 26 et sharp 0.35.6 dans NODE_PATH. Sous PowerShell, définir `$env:NODE_PATH=(Resolve-Path ../qaBoar/node_modules).Path` et `$d="../../design/essais/decors_biomes/panoramas"`.

1. Le fichier maps.json contient les tracés, les emplacements et les repères extraits par geom.gd. Pour reconstruire les nouvelles études, lancer `node "$d/render.cjs" 41 200`. Pour les 40 premières, utiliser 1 et 40 avec les études foret1–10 et col21–30, col40 dans les dossiers voisins qaGue et qaArdoises.
2. Chaque plateau produit un WebP et, pour les nouvelles cartes, les positions en JSON. Le décalage d est exprimé en pixels horizontaux. Le seuil se trouve à (−d, −d/2) par rapport à la première case. Les deux bords du pavage continuent sous le seuil. Contrôler les entrées rapprochées des missions 110, 134, 144, 147, 160, 167, 180 et 197.
3. Sur la copie d’essai locale uniquement, créer le dossier combat et lancer Godot avec `--path ../qaArdoises/prototype --script ../../qaMondes/demo.gd --audio-driver Dummy -- 1 200` après copie de demo.gd dans qaMondes. Le script adapte en mémoire la vue de cette copie précise. Il utilise la première vague de démonstration et alterne les factions. Il remplace les calques du terrain, y compris les surimpressions de règles spéciales. Ne pas en déduire une validation de ces effets.
4. Après la fin des captures, lancer `node "$d/gallery.cjs"` puis `node "$d/audit.cjs"`. Le contrôle compare les dates, les dimensions, les coordonnées de départ et les axes des 363 passages. Il ne prouve pas l’absence de recouvrement pour chaque gabarit. Pour les planches de détail, lancer `node "$d/review.cjs" 1 2 3 4 5 6 7 8 9 10`.

Avant branchement, juger les raccords et la lisibilité à taille native. Contrôler les grands ennemis en mouvement, l’occultation par le premier plan, les variantes de faction et les effets spécifiques des cartes. Les pavages des maquettes illustrent le résultat recherché pour le tracé du jeu.

## Reprise des 303 passages des missions 41 à 200

Chaque rive.webp forme un flanc continu. Sa position dépend du contour opaque au droit de toutes les voies. Garder la première rangée de dalles sur la droite y + x / 2 = 503. Le pavage traverse le seuil et se perd dans son ombre. Le mode Sorties de la galerie masque le loup derrière le jambage proche. Cette occultation reste une étude pour le loup. Pour le jeu, vérifier les grands gabarits et faire passer les unités derrière les occultants du premier plan. La capture Godot montre les décors fixes, la simulation animée est distincte.

Depuis dist/qaMondes, lancer `node "$d/enveloppe.cjs"` et examiner enveloppe6.jpg et enveloppe10.jpg. Les tracés et les appuis doivent rester sur les replats. Après les captures, `node "$d/audit.cjs"` compare aussi une bande de terrain hors interface pour repérer les anciens cadrages. Ce test ne juge ni la peinture ni les occultations.

## Contrôle des grands gabarits · 29 décembre

Depuis la racine du projet, lancer Godot avec `--path prototype --script ../design/essais/decors_biomes/panoramas/grands.gd --audio-driver Dummy`. Les sept planches locales grand*.webp utilisent le dessin de valley_view sur un segment droit. La distance augmente de 1/27 de case par image. Les deux unités de siège de type 5 portent le trait Colosse du jeu. Laisser les 156 images par planche pour couvrir la deuxième sortie des missions 22 et 32. Le menu de la galerie déclenche la simulation à l’échelle de jeu. Sa vitesse et ses occultations restent des essais graphiques.

Depuis dist/qaMondes, après rendu, captures et galerie, ajouter `validation/node_modules` à NODE_PATH pour @napi-rs/canvas. Lancer `node "$d/audit.cjs"` puis `node "$d/seuils.cjs"`. Ce dernier exécute le dessin de la galerie et vérifie la présence de pixels sur cinq positions pour chacun des sept grands gabarits à chaque entrée. Il produit revue.html et les 200 lignes illustrées. Cela détecte une disparition, sans certifier la justesse artistique des contours. Les captures Godot et les simulations des seuils sont séparées. Vérifier l’occultation réelle, la profondeur des défenseurs et les effets spécifiques avant toute intégration.

Les deux premiers biomes retrouvent les cours du jeu. Les passages des huit suivants sont agrandis uniformément et décalés sur leur axe selon la distance entre les voies. Sur les cartes à lacets, deux dalles voisines ne communiquent que si un segment de la mission les relie. Le filet de séparation laisse ouverts les virages et les embranchements.

## Lecture individuelle à taille réelle

Dans dist/qaArdoises, ardoises.cjs régénère les cols concernés à partir des sources art*.png et de maps.json. Les plans du bas se raccordent sur le schiste libre. Relancer ensuite le rendu des missions 21 à 40, les captures et la galerie depuis dist/qaMondes.

Dans la galerie, choisir Sorties, puis 1:1 pour conserver 1280 × 800 même dans une fenêtre plus petite. Le ralenti ×0,25 conserve la phase. Les flèches changent de mission.

Depuis dist/qaMondes avec sharp et @napi-rs/canvas accessibles, lancer `node "$d/natif.cjs" 1 200`. Le dossier natif contient par mission le plateau en 1280 × 800 et sN.jpg avec sept instants à échelle native pour chaque unité à chaque entrée. Le bilan JSON compte les positions entières parcourues et signale les pertes de surface visible. Ce test n'évalue pas la forme du passage ni le raccord des matériaux. Examiner séparément le plateau et chaque sortie. Le fondu de fin sert uniquement à reboucler l'essai.

Pour créer le bilan complet après une passe 1 à 200, lancer `node "$d/bilan.cjs" 1`. Pour plusieurs lots, préciser leurs numéros de début dans l’ordre des reprises. Chaque nouvelle passe remplace les mesures des missions qu’elle couvre. Ouvrir controle-natif.html pour accéder à chaque animation avec le Colosse à taille réelle. La galerie accepte aussi `galerie.html?natif#107`.

Pour les prochaines cartes, contrôler les deux bords de chaque route jusqu’au fond du seuil et les appuis des portes voisines. Vérifier la tête du Colosse sous le linteau, le poing du Golem au passage du montant proche et les raccords du plateau sans les panneaux. Revoir ensuite la capture avec interface.

## Scènes peintes d'un seul tenant · 30 décembre 2026

Retour du porteur. Une carte se juge avec son terrain jouable. Commencer par les axes projetés, les deux bords de chaque route, les points d’apparition, les appuis des défenseurs, la cour et les zones réservées aux panneaux. Peindre le décor entier dans une seule perspective. Les ouvertures appartiennent à la structure qui les porte. Contrôler aussi les rives, les niveaux d’eau, les liaisons entre flancs et plateau et les points d’appui des éléments périphériques. Écarter les faux passages, les morceaux rapportés, le flou d’agrandissement et les déformations locales.

Les missions 41, 61, 81, 101, 121, 141, 161 et 181 sont des essais à confirmer. Dans scenes.json, chaque ligne donne la source, la largeur après réduction uniforme, le cadrage gauche et haut, les seuils (recul horizontal, montant proche, hauteur libre), puis la luminosité. La route continue dans la profondeur du passage. Vérifier les deux bords à échelle native avec et sans unité. Les 152 autres cartes reprennent cette méthode. Les quais des scènes 1165 et 1170 portent des planches usées jusque sous la forteresse.

## Revue du 31 décembre 2026

Les 152 cartes hors pilotes comptent 295 entrées. Revue individuelle à 1280 × 800 des captures de combat et de trois instants par unité et par seuil dans les séquences Godot. Le contrôle automatique de visibilité couvre les 590 sorties du Colosse et du Golem, soit 60 520 positions avec la référence initiale. Aucune alerte. Les 218 015 positions de la simulation complémentaire à sept variantes passent aussi. Ces mesures détectent des disparitions, sans établir la justesse artistique des perspectives.

Dans dist/qaMondes, ouvrir passages.html#1 pour les séquences Godot avec pause, ralenti et pas à pas. Les voies courtes attendent à la fin de leur segment pendant que la plus longue termine. Les défenseurs au premier plan peuvent occulter les pieds, notamment sur la mission 190. Le lecteur montre les essais, pas la chronologie de la campagne. Pour reconstruire le bilan après les captures, lancer gallery.cjs, passages.cjs, audit.cjs, audit_passages.cjs 1 200, natif.cjs 1 200, bilan.cjs 1 puis seuils.cjs avec Node. Refaire les captures et mesures de toute mission recadrée.

Pour les Marais, lancer le rendu puis la capture habituelle sur la plage 41 60. Répéter par biome. Créer dist/qaMondes/passages et refaire la capture avec FTF_PASSAGES=1 dans le processus de test uniquement. Lancer passages.cjs depuis dist/qaMondes. La boucle montre les sprites du Colosse et du Golem sur un trajet de contrôle, avec le tri de profondeur de Godot. Le compteur de vague est celui de la scène témoin. Les apparitions de la campagne publiée restent à vérifier après intégration.

Avant toute nouvelle revue, appliquer la [liste de contrôle par carte](../../../Format_decor.md#revue-visuelle-obligatoire-de-chaque-carte). Les missions 41 à 200 utilisent pavage.cjs pour les routes et la cour. Dans terrain.cjs, le champ de lumière suit les itinéraires et les appuis de chaque carte. La scène 1101 de la mission 101 comporte trois franchissements. Relever les deux berges sur chaque bord de la voie avant de modifier leur position. Le recul et le montant proche de chaque seuil règlent le fondu commun du pavement et du terrain. Les images du lecteur passages.html sont à reconstruire après chaque changement de sol.

## Profondeur des entrées · 31 décembre 2026

Le bras et l’ombre du Golem ne doivent jamais recouvrir le tronc proche de la mission 45. Vérifier ce point sur chaque nouvelle peinture, notamment quand le passage s’élargit vers le bas. La rive proche cache les parties encore engagées sous la voûte, la rive lointaine reste derrière l’unité. Garder la même profondeur pour le corps, l’arme et l’ombre.

Les 126 profils de `avant_plan.json` sont indexés par première mission utilisant la peinture, puis par entrée. Lire les abscisses sur une vignette native de 148 × 132 dont l’origine est le seuil arrondi à l’entier inférieur moins (80, 92). Les ordonnées sont régulièrement espacées de 22 à 122 inclus. Prendre six points en général et vingt et un pour les passages détaillés comme ceux de la mission 47. Contrôler à nouveau les profils si la peinture ou le cadrage de référence change.

Après render.cjs, lancer gallery.cjs avant demo.gd pour produire occultation.json et la galerie. Chaque capture Godot contient déjà toutes les voies avec leur profondeur. Le lecteur passages.cjs conserve ces pixels. Restaurer le décor vide devant une entrée effaçait la tête du Colosse de la voie voisine sur la mission 47. Lancer audit_profondeur.cjs après passages.cjs pour comparer chaque pixel visible à la capture source correspondante, y compris dans les recouvrements. Utiliser natif.cjs 1 200 --seuils pour vérifier séparément les deux côtés de chaque montant, puis contrôler le profil contre la peinture. Lancer natif.cjs 1 200 et bilan.cjs 1 pour les sept variantes de la galerie.

### Silhouette à la sortie du passage

Le profil `front` suit le montant proche. Avant le franchissement, `ouverture.cjs` relève les deux bords de la cavité ligne par ligne sur chaque peinture à la résolution de jeu. Les repères manuels denses restent prioritaires. Contrôler le relevé sur le dessin, car une zone sombre peut appartenir au décor et une zone éclairée au sol. Vérifier aussi les lanternes et les avancées avec la capture vide. Sur les missions 25, 35, 104, 107, 110 et 120, suivre sans interruption l’épaule, le coude et le poing du Golem. Le mur du fond passe derrière le bras au débouché de la galerie. Garder la limite de la maçonnerie dans `farEdge` pour contrôler les pierres éclairées. Après le seuil, les parties basses se dégagent avant les épaules dans les passages bas. Réserver `lip` au décor et au pavage. Reconstruire les captures Godot depuis la source après chaque modification.

Lancer `node audit_passages.cjs 1 200` pour contrôler les pixels avant le seuil puis la visibilité des silhouettes. Le contrôle écarte les recouvrements possibles des voies voisines. Un résultat sans alerte indique que les pixels respectent les limites renseignées. La justesse de ces limites reste à comparer au dessin en suivant la [revue individuelle](../../../Format_decor.md#revue-visuelle-obligatoire-de-chaque-carte).

Dans `natif.cjs`, une silhouette opaque vérifie la continuité de la zone ouverte à trois positions autour de chaque seuil. Compléter ce contrôle par `audit_profondeur.cjs` pour la conservation du premier plan, puis examiner à vitesse réduite les premiers pas du Colosse et du Golem, en particulier le poing côté pilier sur la mission 46.

### Revue des 200 missions à 1280 × 800

Dans passages.html, « Enchaîner » passe à la mission suivante après les deux unités. Les 363 entrées ont été relues à taille native sur cinq temps par unité, puis en contexte sur chaque champ de bataille. Le contrôle automatique compare les images du lecteur aux captures Godot et mesure les pertes de visibilité. Il ne valide ni le dessin ni les vagues de la version publiée.

- 5, 6, 15, 16, 23, 28, 33, 38 et 40 — appui en pierre sous les cases exposées. Conserver le centre de la case.
- 27 et 37 — vérifier le sol devant la scierie. Le raccord doit commencer après la base des piliers pour éviter une seconde rangée fantôme.
- 10, 20, 26, 29, 36 et 39 — contrôler le haut du crâne sous la herse ou la poutre. Sur 22 et 32, vérifier le poing du Golem à la fin de la séquence.
- Profils des scènes 43, 104, 123, 144 et 183 — comparer les deux bords du montant proche et le bas du pilier. Vérifier la libération du poing sur 135 et la profondeur de la colonne centrale sur 160.
- 47 et 180 — contrôler les trois voies simultanées. Ancrer les numéros sur les passages peints. Le test de couleur du fond des badges dans audit_passages.cjs dépend de la palette de la scène témoin.
