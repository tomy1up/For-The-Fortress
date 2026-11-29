# Prototype v0.273 — Héroïque de la Horde recalé, ligne d'affixe visible

## Ce qui change

- **Horde en Héroïque : 35 missions baissées**, surtout aux chapitres 9 à 13, où jusqu'à 11 tirages de bonus sur 30 ne laissaient aucune composition gagnante. Leurs coefficients de PV baissent de 11 points en moyenne, sans passer sous le plancher (+5 % sur le Normal). Aucun ne monte.
- **Le Normal, l'Alliance et les 165 autres missions de la Horde ne changent pas.**
- **Ligne d'affixe** : pendant la vague du boss, le panneau du boss ne recouvre plus sa fin.

## Ce que donnent les mesures

- Contrôle sur 30 tirages de bonus neufs : les 35 missions passent de 37 % [31 ; 44] à 60 % [55 ; 65] de PV restants, et les tirages sans composition gagnante de 111 à 9 sur 1 050. 34 missions sur 35 sont dans la cible de 40 à 70 % ; la 123 est à 71 %.
- Sur les 200 missions (tirages du réglage) : 188 dans la cible au lieu de 155, 11 sous 40 % au lieu de 44.
- Correction : les calibrages des v0.262 à v0.266 reposaient sur trois à six tirages, trop peu pour régler mission par mission (`design/Etat_cibles_v0272.md`).

## Ce qui reste trop dur

Six missions sont déjà au plancher et ne peuvent plus baisser : 101, 131, 132, 141, 183 et 189 (26 à 37 %). La mission 85 de l'Alliance (29 %) n'est pas touchée : la décision portait sur la Horde seule.

Valeurs : réglages de prototype à confirmer en jeu. Fiche : `design/Recalage_Horde_Heroique_v0273.md`.

## Contrôles

- Régression complète : 160 suites sur 160, 267 911 contrôles Godot, 17 tests Python (159 suites en une passe ; `test_slate_campaign.gd`, longue de plusieurs minutes, a dépassé le délai de 120 s de cette passe et a été rejouée seule jusqu'au bout : 1 110 contrôles).
- **Rien d'autre n'a changé** : 28 études de 30 parties rejouées avant et après, en Normal et en Héroïque, dans les deux factions ; les 26 qui ne devaient pas changer sont identiques ligne à ligne, les deux missions recalées changent comme prévu.
- Régression visuelle : 251 captures comparées ; les 28 écarts sont les 28 captures avec boss, tous dans le panneau déplacé. Elles ont été regardées, leurs références remplacées, puis retrouvées identiques.
- Paquet Windows vérifié : 1 050 cas et 752 contrôles de sources, sur un bureau caché (aucune fenêtre sur l'écran du porteur). Captures du jeu exporté regardées : vague du boss en Héroïque, missions 118, 165 et 195, deux factions.
- Aucun essai en jeu par le porteur à ce stade.
