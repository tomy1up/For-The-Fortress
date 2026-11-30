# Portée de tir pendant la Tempête de sable

Contrôle visuel du 30 novembre 2026 sur une copie de la v0.275. Le contour de portée au bord de l’anneau a été validé pour le prototype (6d290cb7) et attend son branchement. Le contrôle en tempête et la correction de tangence ont aussi reçu l’accord du porteur le 30 novembre (262a6447).

![Le contour avant, pendant et après la rafale](essais/portee_tempete_v0275/Portee_avant_pendant_apres.png)

[Vue du plateau pendant la rafale de la mission 120](essais/portee_tempete_v0275/Rafale_mission_120.png)

## Déroulement de l’essai

Quatre captures de la cinquième vague sur Le Mirage (mission 111) et La Pyramide Ensablée (mission 120), en Alliance et Horde à ×1 et à ×2. Le défenseur E4 est sélectionné. L’aperçu utilise les 32 images de huit passages, avec une planche montrant deux passages représentatifs.

| Temps simulé | Rafale | Portée Alliance | Portée Horde |
| --- | --- | --- | --- |
| 8,5 s | Avant l’alerte | 4 cases | 3,5 cases |
| 9,5 s | Alerte | 4 cases | 3,5 cases |
| 12,1 s | Active | 3 cases | 2,625 cases |
| 17,2 s | Dissipée | 4 cases | 3,5 cases |

La longueur cumulée de route couverte diminue pendant la rafale. Le centre et le tracé complet redeviennent identiques au relevé initial après la rafale. Pour une même faction et une même mission, les relevés du combat et de la portée concordent entre ×1 et ×2 au même temps simulé.

## Route tangente à l’anneau

![Éclat retiré sur la route tangente](essais/portee_tempete_v0275/Tangence_avant_apres.png)

Sur la mission 111, une section se réduit à deux points projetés confondus. Le dessin du filet pouvait créer un éclat isolé. Avant de construire les bandes, la maquette ignore cette section de deux points si leur distance projetée est inférieure à 0,01 px. La comparaison ciblée confirme la disparition de l’éclat avec les mêmes données de combat et de portée.

Les quatre suites ciblées totalisent 5 406 contrôles réussis (géométrie des routes, aperçu d’achat, Tempête de sable et chapitre 12).
