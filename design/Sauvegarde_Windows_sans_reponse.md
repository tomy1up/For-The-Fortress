# Sauvegarde : Windows sans réponse

Correction demandée par le porteur le 25 décembre 2026 (« Fiabiliser la sauvegarde »). Fusionnée dans `main` à sa demande le même jour (« Oui, fusionne »), après la v0.342 ; pas encore publiée.

## Problème

Le jeu fait chiffrer et déchiffrer la progression par Windows (DPAPI, lancé par PowerShell). Il abandonnait au bout de 5 s. Un appel prend environ 1,1 s sur le PC du porteur.

Au démarrage, une réponse trop lente était traitée comme un fichier abîmé : le jeu reprenait la copie de secours, plus ancienne d'un enregistrement, puis écrasait la bonne sauvegarde. **Reproduit** sur un profil d'essai de la v0.342 : 40 PO gagnées, lecture lente, deux parties lancées, 0 PO. Jamais signalé en jeu.

## Correction

| Situation | Avant | Maintenant |
| --- | --- | --- |
| Pas de réponse à la lecture | Ancien secours repris | Second essai, puis session bloquée sans rien écrire : « Sauvegarde intacte, mais Windows n’a pas répondu à temps. Fermez puis relancez le jeu. » |
| Fichier occupé par un autre programme | Ancien secours repris | Même blocage |
| Principal sans réponse pendant un enregistrement | Remplacé sans copie de secours | Enregistrement annulé, à réessayer |
| Fichier réellement refusé par Windows | Secours repris, principal perdu ensuite | Secours repris, principal gardé dans `.refuse.bak` |
| Délai d'attente | 5 s | 15 s |

Le délai et le texte du message sont des réglages de prototype à confirmer. Le format du fichier ne change pas : les sauvegardes existantes restent lisibles.

## Limites

- Le jeu reste figé pendant l'attente : environ 1 s d'ordinaire, jusqu'à 30 s au démarrage dans le pire cas (deux essais).
- Une session bloquée demande de relancer le jeu ; il n'y a pas de bouton « Réessayer » au menu. Celui du bilan de mission existe toujours.
- Une copie de secours d'un enregistrement plus ancienne reste ce qu'on récupère quand le principal est vraiment abîmé.

Tests : `prototype/tests/test_profile_integrity.gd`. (25 contrôles). Contrôles du 25 décembre 2026 : 7 défauts volontaires sur 7 détectés ; régression 215 suites sur 215 ; dans le jeu exporté, les deux cas de protection du profil réussis (les 1 050 cas du paquet ne sont pas relancés). La lenteur est simulée dans les tests, pas obtenue en surchargeant réellement le PC.
