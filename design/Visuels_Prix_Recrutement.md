# Prix et places disponibles au recrutement

Maquette sur la v0.294 acceptée pour le prototype par le porteur le 3 décembre 2026. Le prix et les exemplaires tiennent sur la même ligne. Un losange plein indique un exemplaire déployé. Un losange vide indique une place dans la limite de ce type. La pièce barrée indique un manque d’or. Le texte global conserve « Un défenseur par emplacement ». La limite propre à chaque recrue et la cause complète du refus restent au survol.

![Comparatif des boutons de recrutement à taille de jeu](essais/recrutement_v0294/Prix_et_places_avant_apres.png)

| État | Rendu |
| --- | --- |
| Achat possible | Prix en or et losanges pleins ou creux selon le nombre en place |
| Limite atteinte | Tous les losanges sont pleins et dorés. Le prix est atténué. |
| Or insuffisant | La pièce est barrée et le prix reste visible en rose pâle. Les losanges gardent leur état réel. |
| Achats suspendus pendant la vague | Prix, pièce et losanges atténués. La pièce garde sa forme entière. |
| Héros | Un seul losange, pour l’unique exemplaire autorisé |

## Réglages proposés

Réutiliser `or_16.png` du lot 5A, suivi du montant, et conserver les cas de trois, quatre et cinq offres ainsi que le retour d’état actuel du bouton. La pièce est à `x = marge de texte − 1`, `y = 31`. Le prix s’aligne à `x = marge de texte + 18` sur la ligne de base `y = 43`. Justifier les losanges à droite avec un dernier centre à 11 px du bord et une séparation de 12 px. Chaque losange a une demi-largeur de 4,75 px et une demi-hauteur de 3,6 px. La barre du prix insuffisant passe en diagonale sur la pièce, en #FFC1AC avec un filet sombre, et son montant est #F5B5A2.

Reprendre la cause de refus donnée par le modèle pour que les indications suivent sa priorité. Appliquer le traitement neutre si les achats sont suspendus. Garder les contenus du survol et l’accès au clavier du bouton. Le prototype dessine les changements dans les boutons de la v0.294.

## Contrôles

Dix-huit scénarios couvrent les deux factions, les trois nombres d’offres et trois situations (achat possible, limites et budget en préparation, achats suspendus). La comparaison inclut un héros disponible puis déjà déployé. Les 36 captures correspondent à 72 boutons comparés avant et après. Les écarts sont confinés aux boutons et à la ligne d’aide raccourcie. Les tests de maquette vérifient les prix et les limites à partir du modèle, l’état activé ou désactivé de chaque bouton et l’égalité de l’or et des défenseurs entre les deux rendus. [Relevé des cas](essais/recrutement_v0294/Mesures.json)

Les suites existantes de lisibilité et de choix de boutique passent respectivement 265 043 et 30 contrôles sur la v0.294 de référence. L’intégration et ses contrôles restent à faire après validation de la maquette.
