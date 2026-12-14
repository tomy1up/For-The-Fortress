# Boutique · dégâts sur cible blessée

Maquette du 14 décembre 2026 sur la v0.324. Présentation acceptée provisoirement le 14 décembre 2026.

![Archer double](essais/blessure_exemple_v0324/Archer.png)

[Lanceur double troll](essais/blessure_exemple_v0324/Troll.png)

## Lecture et intégration proposée

Sur les fiches 23 et 27, placer les deux repères de PV à x = 226 dans le panneau, centrés sur les lignes de dégâts. Cadres de 88 × 26 px, icônes pv_16 et si_pv_perdus_16. Au survol du second, préciser que le bonus commence dès la première perte de PV.

Conserver la base corail et prolonger la barre de la recrue en doré #ffcc75 sur cible blessée. Calculer le supplément par différence des deux longueurs arrondies sur la piste de 105 px pour 80 dégâts. Le pourcentage doré exprime le gain de la recrue par rapport à son propre tir sur cible intacte. Le badge à droite compare les deux unités sur la même cible.

## Contrôles

Atelier Godot isolé en 1280 × 800. Vérification du multiplicateur sur cible intacte, très légèrement blessée, puis à 99 %, 50 % et 1 % de vie. Parcours des 760 couples de renforts. Contrôle des deux repères et du segment doré sur les deux fiches et de leur absence sur les 42 autres captures. Aucun changement dans le jeu.
