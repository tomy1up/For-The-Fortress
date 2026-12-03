# L’unité supplémentaire en campagne

Maquette du 2 décembre 2026 sur la v0.294, acceptée ensuite pour le prototype par le porteur. La quatrième case de la rangée indique l’état de l’option de boutique et donne accès au choix. Le bouton existant conserve le libellé court « Boutique ». Le nom de l’unité et les précisions sur le choix restent au survol.

![Comparatif du pied de campagne à taille de jeu](essais/option_campagne_v0294/Option_campagne_avant_apres.png)

| État | Indication |
| --- | --- |
| Aucune unité choisie | Cadre vert et +. Le clic ouvre la boutique existante. |
| Unité choisie | Portrait, cadre accentué et coche en bas à droite. Le clic ouvre la boutique. |
| Unité choisie avec amélioration héroïque acquise | La médaille du lot 5B occupe la place de la coche. L’infobulle précise « +30 % de dégâts en Héroïque ». |
| Progression indisponible | Cadre atténué et cadenas de 12 px. La case elle-même ne déclenche aucune action. |
| Héros débloqué dans un onglet éligible | Cinquième case dans l’ordre actuel, bordure dorée et laurier de 16 px. Elle identifie le héros de fin de campagne. |

## Réglages proposés

Dans `campaign_screen.gd`, conserver les cases de 42 × 44 px. Le + occupe 12 px au centre, en #C4E0C3 sur fond #152F26. Le cadre actif est #87B4A1. La coche est dans un rond de rayon 7,5 px dont le centre local est (34, 35). La médaille et le laurier sont placés en (26, 27), à leur taille native. Les portraits et la règle de visibilité du héros suivent le jeu existant.

Raccorder le clic de la quatrième case au même trajet que le bouton « Boutique ». La maquette conserve ce bouton comme entrée clavier, à son emplacement. La boutique reste accessible par ce bouton quand la progression est indisponible, avec son état explicatif actuel. Garder les précisions du pied dans les infobulles pertinentes. Le panneau de mission affiche déjà le problème de progression. Le choix reste fixé une fois la mission lancée.

## Contrôles

Seize captures en taille native, soit quatre états dans chaque faction avant et après. Les écarts de pixels restent dans le pied de campagne. Six clics sur la quatrième case déclenchent la demande de boutique avec la bonne faction. Les deux cases bloquées ignorent le clic. Le bouton existant émet la même demande dans les huit scénarios. Le profil de test est isolé et ses données sont identiques avant et après ces demandes. [Mesures](essais/option_campagne_v0294/Mesures.json)

Les suites existantes de navigation et de choix d’unité passent sur la v0.294 de référence, avec 914 et 30 contrôles. Le branchement de production et le parcours complet du clic au retour de la boutique restent à tester après l’avis du porteur.
