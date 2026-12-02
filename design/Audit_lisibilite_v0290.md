# Revue de lisibilité de tous les écrans (v0.290)

**Statut.** Revue demandée par le porteur le 1er décembre 2026 (« Oui, passe-les en revue »), d'après sa règle « Lisibilité dans tout le jeu » (MAJ-145, `AGENTS.md`). Constat fait sur la v0.290, sans modifier le jeu. **Lots 1 à 3 réalisés en v0.291** (« Lots 1, 2 et 3 », `Lisibilite_v0291.md`), **lot 4 en v0.292** (« Oui, lot 4 », `Images_interface_v0292.md`) ; le lot 5 est demandé à Codex (« Oui, lot 5 », `Format_icones_interface.md`).

## Méthode

- 78 écrans ou états regardés : 62 tirés du paquet Windows v0.290, 16 capturés à part (Héroïque, champions, choix d'unité, Vétérans, bonus rares et épiques, trois entrées).
- Mesure automatique des écrans de mission, huit missions, deux factions, Normal et Héroïque : textes qui débordent, se touchent ou passent sous un bouton, tailles, contrastes.
- Relevé dans le code des textes de développement et des numéros E1 à E6.

## L'essentiel

Le plateau est le point fort : portées, synergies, éruptions, entrées, inspection et pertes de PV s'y lisent sans texte. **Les panneaux autour sont presque tout en texte** : un écran de mission à trois entrées affiche 138 mots en combat et 208 entre deux vagues, et le numéro de vague y paraît jusqu'à cinq fois en même temps. Le jeu a très peu d'icônes d'interface : or, PV, dégâts, cadence, portée, PO et XP n'en ont aucune.

## 1. Erreurs à corriger

| Écran | Erreur | Cause |
| --- | --- | --- |
| Bilan, vagues et essentiel | « PV perdus » négatif (−1) sur les vagues où un bonus soigne la forteresse ; total annoncé « 1 PV perdus » au lieu de 5. Le rapport exporté est faux aussi | l'écart de PV de la vague compte les soins de fin de vague |
| Mission, quatre recrues | la consigne passe sous les boutons (5 px), dès qu'une unité de boutique ou un héros est choisi | boutons plus hauts à quatre recrues |
| Détail d'un bonus | les deux premières lignes se touchent, sur tous les bonus | positions fixes |
| Bilan, cartes à plusieurs entrées | « Entrée 1 : 0 · Entrée 2 : 0 » touche le nombre d'ennemis passés | positions fixes |
| Choix d'un bonus | « % » seul à la ligne (« Dégâts d'explosion +20 / % ») | espace ordinaire avant « % » |

![Erreurs](essais/audit_lisibilite_v0290/Erreurs.png)

## 2. Textes de développement visibles par le joueur

« Prototype v0.290 · Nom de travail · Visuels temporaires », « 200 missions dans l'échantillon », « Prototype · 200 missions jouables sur 200 prévues. Les autres contenus sont à venir. », « Barème d'essai » (trois endroits), « Réglage d'essai » (une trentaine d'occurrences), « réglage de prototype à confirmer » (deux cartes de boutique), « Les défenseurs du premier essai commencent au niveau 1 », « Choix roguelite obligatoire », « s simulées », « Combat simulé », « Lecture sans pause », « Nouvel essai », « Pointillés : à venir » (aucune mission n'est plus en pointillés), « Mode infini à venir ».

## 3. Doublons

| Information | Où, en même temps |
| --- | --- |
| Numéro de vague | en-tête, panneau de gauche, bouton, prévision, annonce : jusqu'à cinq fois |
| Temps avant la vague | annonce, panneau de gauche, bouton (avec sa jauge), prévision : quatre fois |
| Nombre d'ennemis | panneau de gauche (deux lignes), prévision, annonce |
| Effectif par entrée | étiquettes du plateau, pastilles de la prévision, ligne sous la prévision, panneau de gauche |
| Achats bloqués | « Achats et ventes bloqués », « Vague 1 en cours », boutons grisés |
| Consigne permanente | trois lignes en haut du panneau de gauche, identiques à chaque vague |
| Absence d'information | « Aucun talent permanent actif », « Survolez un ennemi pour l'inspecter » |
| Légende de l'aperçu | « Route bleue : portée · Liens pointillés : partenaires » : le plateau le montre |
| Synergies | « Partenaires reliés sur la carte » : le plateau le montre |
| Prix de déblocage | texte de la carte et bouton de la boutique |
| Unité choisie | ligne du haut, carte et bouton de la boutique |
| Carte de mission | « Entrée → Forteresse · 6 emplacements » sous la miniature qui le montre |

![Doublons](essais/audit_lisibilite_v0290/Doublons_compte_a_rebours.png)

## 4. Numéros E1 à E6

Ils ne se lisent plus sur le plateau depuis la v0.286. Restent : le titre de la fiche (« E1 · ARCHER ELFE », aperçus compris), le bilan (vagues, défenseurs), le détail d'un bonus, l'aide « Sélectionnez E1 à E6 » et « Emplacements : 1–6 / pavé numérique ». Les touches 1 à 6 marchent, mais le joueur ne peut plus savoir quelle touche va à quelle case.

## 5. Information à montrer plutôt qu'à écrire

| Écran | Aujourd'hui | Repère proposé | Visuel |
| --- | --- | --- | --- |
| Choix de la faction | deux boutons et des phrases | emblème de faction et portraits des trois unités | portraits existants ; emblèmes à créer |
| Campagne, chapitres | « Chapitre 8 · 0/10 » | pictogramme du biome et jauge | à créer |
| Campagne, fiche de mission | « Affixe : Éruptions », « Nouveau : golem de magma » | pictogramme de l'affixe, portrait de l'attaquant | existants |
| Campagne, bas d'écran | « Trois types habituels + option boutique » | quatre portraits, le quatrième vide ou choisi | existants |
| Boutique | possédée, choisie, prix, dégâts et cadence en phrases | marque sur la carte, pièce, icônes de caractéristiques | à créer |
| Boutique, comparaison | deux colonnes de nombres | flèche verte ou rouge par ligne | code |
| Talents | icônes génériques, longues phrases par famille | portraits de familles dans le détail ; icône par effet | portraits existants ; icônes à créer |
| Mission, en-tête | affixe en phrase | pictogramme de l'affixe devant une phrase courte | existants |
| Mission, panneau de gauche | « FORTERESSE », « OR DE COMBAT » | cœur ou tour, pièce | à créer |
| Mission, recrues | « Archer elfe · 50 or (0/2) » | portrait, pièce, deux points pour les exemplaires | portraits existants ; pièce à créer |
| Mission, fiche | « Dégâts : 8 » | icônes dégâts, cadence, portée ; valeur améliorée colorée | à créer |
| Prévision et ennemi inspecté | « 40 PV · Forteresse : −1 PV » | cœur et tour | à créer |
| Choix et liste des bonus | cartes sans image | icône d'effet et portraits des bénéficiaires | icônes à créer ; portraits existants |
| Détail d'un bonus | « E1 · Archer elfe » | portrait et niveau | existants |
| Bilan, défenseurs | « E1 · Archer elfe · Niveau 4 » | portrait, pastille de niveau, barre de contribution | existants ; code |
| Bilan, vagues | dix lignes de nombres | barre de PV perdus, vague du boss marquée | code |
| Réinitialisation des talents | fenêtre grise du système | fenêtre au style du jeu | code |

![Écrans en texte](essais/audit_lisibilite_v0290/Ecrans_en_texte.png)

## 6. Déjà conforme

Rencontres (portrait et carte par ennemi), ennemi inspecté (portrait, jauge, repère sur le plateau), prévision de vague (portraits, couleurs), annonces de vague, médaillon des Éruptions, maillon et liens de synergie, bulle de perte de PV, jauge des Vétérans, icônes des champions, onglets de difficulté, nœuds de campagne.

![Exemples conformes](essais/audit_lisibilite_v0290/Exemples_conformes.png)

## 7. Tailles et contrastes

- **Contraste** : au moins 6 pour 1 partout en mission, sauf la ligne de version (4,3). Rien à corriger.
- **Petits textes** : 10 px pour les pastilles d'entrée de la prévision, 11 px pour quatre lignes secondaires. Lisibles en 1280 × 800, justes en dessous.
- **Débordements** : aucun texte ne sort de son cadre avec des valeurs réelles.

## Propositions, par lots

| Lot | Contenu | Qui | Ce qu'il change à l'écran |
| --- | --- | --- | --- |
| **1. Erreurs** | section 1 | Claude Code | cinq corrections, aucune décision de direction |
| **2. Textes inutiles** | sections 2 et 3 | Claude Code | environ un tiers des mots en moins dans une mission (estimation) ; une seule place par information |
| **3. Numéros E1 à E6** | section 4 | Claude Code | portraits et noms à leur place ; les touches 1 à 6 s'affichent sur le plateau seulement quand on s'en sert, ou disparaissent |
| **4. Visuels existants** | portraits, pictogrammes d'affixe et d'attaquant de la section 5 | Claude Code | recrues, fiche de mission, boutique, bonus, bilan et talents avec des images déjà dans le jeu |
| **5. Nouvelles icônes** | or, PV, forteresse, dégâts, cadence, portée, PO, XP, emblèmes, biomes, effets de bonus et de talents | Codex, puis Claude Code | remplace les mots restants |

Proposition de regroupement pour la mission (lot 2) : la vague et le temps restent dans l'en-tête et sur le bouton ; la prévision garde les groupes ; le panneau de gauche garde la forteresse, l'or, les ennemis restants et les boutons ; la consigne de trois lignes ne paraît qu'à la première vague d'une partie.

## Limites

- Les écrans de campagne, de talents et de boutique ont été regardés, pas mesurés automatiquement.
- Regardé en 1280 × 800 seulement, en français.
- Les icônes proposées sont des pistes : leur dessin revient à Codex et à ta validation.
- Aucun essai avec des joueurs.
