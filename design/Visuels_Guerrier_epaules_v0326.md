# Guerrier orc — balancement des épaules en descente à droite

> Archive du 18 décembre 2026. Essai articulé écarté par le porteur. Ne pas intégrer ni reprendre cette méthode.

![À gauche, le buste fixe. À droite, les épaules et les bras suivent le pas. Taille native dessous.](essais/infanterie_v0326/Guerrier_epaules.gif)

Le dessin de gauche garde les bras fixes par rapport à la poitrine. À droite, l’épaule opposée au pied avancé accompagne le pas. Le poing libre ouvre la marche, puis le bras armé revient en avant. Main droite et hache se déplacent ensemble. Les deux vues partagent les mêmes jambes et le même point de référence au bassin.

## Essai isolé

Les volumes des bras sont tracés à chaque pose entre épaule, coude et poignet. Les poings, la hache et le centre du buste conservent le dessin source. Le déplacement des épaules reste plus court que celui des poings. Le mouvement des mains suit celui des épaules avec un léger retard. Le profil de lumière reste plus simple sur les bras reconstruits, en particulier au coude armé. La tête reste solidaire de la poitrine.

## Contrôle

Le GIF de lecture compte 60 poses de 20 ms. Contrôle des 60 images décodées par rapport aux rendus correspondants, écart moyen maximal par image inférieur à 0,44 sur 255 par canal. Sur fond transparent, les 120 phases de contrôle de la proposition à chaque taille ont une seule composante au seuil alpha de 50 %. Le raccord à la phase suivante est identique à la première image.

La comparaison est ralentie à 1,2 seconde par cycle. Elle concerne uniquement la descente à droite.

## Les quatre diagonales

![Montée à gauche et à droite puis descente à gauche et à droite. Taille native en bas.](essais/infanterie_v0326/Guerrier_diagonales.gif)

La hache reste dans la main droite. Elle apparaît à droite de l’écran en montée et à gauche en descente. Le bras le plus proche passe devant la poitrine. Le bassin conserve le rythme des appuis.

Le contrôle a repéré un pixel isolé près du poing libre en descente à gauche. Après correction de la découpe, chaque silhouette reste d’un seul tenant au seuil alpha de 50 % sur les 120 phases des quatre directions aux deux tailles. Le raccord de boucle est identique au départ. Les 60 images décodées du GIF de 20 ms chacune présentent un écart moyen maximal de 0,41 sur 255 par canal par rapport aux rendus.

Les quatre vues intermédiaires et le circuit restent à reprendre. Étude en atelier, sans modification du jeu.
