# Récompenses de l'Héroïque : laurier et unité héroïque (v0.269)

**Statut.** Décisions du porteur du 28 novembre 2026. Parmi les options proposées, il a retenu :
- un **laurier visible** pour chaque chapitre héroïque terminé ;
- une **unité héroïque unique** par faction en fin d'Héroïque : le **Paladin du Rempart** pour l'Alliance et le **Seigneur de guerre** pour la Horde ;
- les **valeurs proposées** pour ces deux unités (« Tout valider »).

Ce sont des réglages de prototype à confirmer en jeu. Les dessins reviennent à Codex.

## Laurier des chapitres héroïques

- Dans l'onglet Héroïque de l'écran de campagne, un **laurier doré** marque chaque chapitre héroïque terminé (10 missions sur 10) :
  - dans la liste des chapitres ;
  - dans l'encart du chapitre, qui ajoute « Chapitre terminé : laurier obtenu. ».
- La ligne de progression ajoute « Chapitres héroïques : N/20 ».
- Aucun effet de jeu. Le laurier est dessiné par le code (`LaurelBadge`), en attendant une icône de Codex.

## Unité héroïque

**Règles :**
- **Déblocage** : quand les 200 missions héroïques de la faction sont réussies. L'encart du chapitre 20 l'annonce, puis indique « Unité héroïque débloquée ».
- **Place dans la mission** : un achat de plus, après les trois types habituels et l'option de boutique. Cinq boutons d'achat au plus.
- **Un seul exemplaire par mission**, niveau 3 au plus (pas de spécialisation).
- **Héroïque et Mythique seulement.** Pas en Normal.
- Pas de talents de famille ni d'amélioration héroïque. Hors boutique : aucun achat en PO.

**Valeurs** (validées par le porteur, à confirmer en jeu) :

| | Paladin du Rempart (Alliance) | Seigneur de guerre (Horde) |
| --- | --- | --- |
| Recrutement | 150 or de combat | 150 or de combat |
| Coup | 40 dégâts toutes les 2 s | 40 dégâts toutes les 2 s |
| Portée | 2,5 cases | 3 cases |
| Effet propre | chaque coup ralentit la cible 1,5 s | — |
| Aura | +20 % de dégâts aux défenseurs proches | cri de guerre : +20 % de dégâts et +20 % de cadence aux défenseurs proches |
| Rayon de l'aura | **4,2 cases** | **4,2 cases** |

**Rayon de l'aura : 4,2 cases, confirmé par le porteur le 28 novembre 2026 (« Garder 4,2 »).** La proposition indiquait 3,6 cases, chiffre lu sur la fiche de boutique du Prêtre guerrier. Or le jeu applique 4,2 cases à toutes les auras (`AURA_RADIUS`) : c'est le plus petit rayon qui garantit un voisin sur chacune des cartes de la campagne. Avec 3,6, l'aura ne toucherait aucun défenseur sur certaines cartes. Les deux unités utilisent donc 4,2 cases, comme le Prêtre guerrier.

**Fonctionnement :**
- L'aura s'applique aux autres défenseurs, pas à l'unité elle-même, et se cumule avec les autres gains de dégâts.
- Le cri de guerre est une nouvelle règle : il divise l'intervalle des voisins par 1,2. Le bonus Soutien renforce les deux auras comme les autres.

## Visuels

En attendant les dessins de Codex :
- le Paladin reprend la silhouette et les animations du Prêtre guerrier ;
- le Seigneur de guerre reprend celles du Chef de guerre vétéran.

Demande ajoutée à `TODO_VISUELS.md` et à la boîte aux lettres de Codex.

## Technique

- **Catalogue** (`shop_catalogue.gd`) : `HEROIC_UNITS`, `heroic_unit_for`, `is_heroic_unit` ; `for_type` trouve les unités héroïques, `for_faction` (la boutique) les ignore.
- **Combat** (`valley_model.gd`) :
  - types 48 et 49 dans `ROSTER` ;
  - `heroic_unit_enabled`, `configure_heroic_unit` (refusé en Normal) ;
  - `available_types` ;
  - limite d'un exemplaire, niveau 3 au plus ;
  - `guardian_rate` (cri de guerre) ;
  - unités héroïques refusées comme option de boutique ou comme amélioration héroïque.
- **Profil** (`meta_profile.gd`) : `heroic_unit_unlocked`.
- **Lancement** (`main.gd`) : unité transmise aux missions héroïques si elle est débloquée ; cinq boutons d'achat (168 px de large, deux lignes) ; compteur « 0/1 ».
- **Rapport et rejeu** : champ `heroic_unit`, refusé avant la v0.269 (« Unité héroïque invalide. »).
- **Visuels provisoires** : `shop_art.gd` et `animation_library.gd` (types 48 et 49).
- **Écran de campagne** (`campaign_screen.gd`) : `LaurelBadge`, `heroic_chapter_done`, `heroic_chapters_done`, lauriers de la liste et de l'encart, annonce de l'unité au chapitre 20.
- **Captures de contrôle** : `--capture-heroic-unit` (200 missions héroïques réussies, unité posée en mission).
- **Test** : `test_heroic_units.gd` couvre :
  - le catalogue et les valeurs ;
  - l'unité unique, le niveau 3 et les auras ;
  - le Normal refusé ;
  - le déblocage à 200 missions ;
  - les lauriers et le compte ;
  - le rapport et le rejeu ;
  - le panneau à cinq achats.

## Limites

- **Puissance non mesurée.** Le calibrage de l'Héroïque ne compte pas cette unité. Elle n'arrive qu'à la fin de l'Héroïque : elle sert aux rejeux héroïques et servira au Mythique.
- **Questions encore à trancher** : l'amélioration mythique ; les récompenses de fin du Normal et du Mythique (piste du GDD : une unité par difficulté).
