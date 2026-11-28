# Calibrage de l'Héroïque fiabilisé aux chapitres 1 à 10 (v0.266)

**Statut.** Demande du porteur du 28 novembre 2026 (« Fiabiliser chapitres 1-10 »). Même cible que la v0.262 : la meilleure des 30 compositions d'un joueur avisé finit entre 40 et 70 % de ses PV de forteresse. Même plancher : PV du Normal + 5 %. Les coefficients restent des réglages de prototype à confirmer en jeu.

## Pourquoi

En v0.262, les chapitres 1 à 10 avaient été calibrés sur trois tirages (7, 8 et 9). Sur trois autres tirages (4, 5 et 6), la marge tombait à 42 % pour l'Alliance aux chapitres 1 et 2, et à 34 % pour la Horde au chapitre 10.

En v0.264, les chapitres 11 à 20 ont été affinés sur six tirages ; il fallait faire de même pour les chapitres 1 à 10.

## Méthode

- **Point de départ.** Coefficients de la v0.262, relevés au plancher le cas échéant. Les mesures déjà faites sur les tirages 4 à 9 sont reprises : les règles de ces chapitres n'ont pas changé depuis.
- **Affinage.** Encadrement sur la moyenne des six tirages 4 à 9, réglage par réglage. Joueur avisé, Héroïque complet, coefficient de 105 à 320 %. Environ 370 études. Script : `design/essais/equilibre_bonus/v266/affinage_ch1_10.py` (`etat_affinage.json`).
- **Contrôle.** Sur les tirages 1, 2 et 3, jamais utilisés (`controle_123.json`), aux coefficients du catalogue.

## Résultats

- **Réglages modifiés.** 26 réglages sur 200 changent (15 de l'Alliance, 11 de la Horde), de quelques points en général.
- **Sur les six tirages de l'affinage :** 195 réglages sur 200 dans la cible, marge moyenne de 56 % (Alliance) et 56 % (Horde).
- **Contrôle sur les tirages 1, 2 et 3 :** marge moyenne de 44 % et 57 % ; 61 et 80 réglages sur 100 dans la cible.

**Bilan sur les neuf tirages (1 à 9), aux coefficients définitifs :**

| | Alliance | Horde |
| --- | --- | --- |
| Réglages dans la cible (40 à 70 %) | 91 sur 100 | 93 sur 100 |
| Sous 40 % | 9 | 1 |
| Au-dessus de 70 % | 0 | 6 |
| Marge moyenne | 52 % | 56 % |
| Parties perdues par les 30 compositions (sur 900) | 19 | 17 |
| Missions perdues sur les neuf tirages | 0 | 0 |

Coefficient moyen par chapitre (v0.265 → v0.266, en % des PV du Normal), marge moyenne au contrôle de la v0.262 (tirages 4 à 6), puis sur les neuf tirages, et missions dans la cible :

| Chapitre | Alliance : coefficient | marge v0.262 | marge (9 tirages) | dans la cible | Horde : coefficient | marge v0.262 | marge (9 tirages) | dans la cible |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 180 → **176** | 42 % | 56 % | 10 | 210 → **209** | 43 % | 55 % | 10 |
| 2 | 158 → **156** | 42 % | 49 % | 8 | 191 → **191** | 46 % | 54 % | 9 |
| 3 | 148 → **149** | 54 % | 54 % | 10 | 161 → **162** | 56 % | 61 % | 9 |
| 4 | 138 → **138** | 47 % | 52 % | 8 | 152 → **148** | 49 % | 63 % | 8 |
| 5 | 136 → **136** | 52 % | 47 % | 8 | 144 → **144** | 56 % | 57 % | 10 |
| 6 | 131 → **129** | 46 % | 53 % | 10 | 149 → **148** | 47 % | 56 % | 9 |
| 7 | 126 → **126** | 43 % | 50 % | 9 | 134 → **134** | 56 % | 59 % | 9 |
| 8 | 119 → **119** | 49 % | 51 % | 9 | 123 → **122** | 50 % | 56 % | 10 |
| 9 | 118 → **117** | 44 % | 48 % | 9 | 124 → **123** | 41 % | 52 % | 9 |
| 10 | 117 → **117** | 60 % | 56 % | 10 | 127 → **126** | 34 % | 50 % | 10 |

**Ce qu'on en retient :**
- Les chapitres 1 à 10 sont maintenant aussi fiables que les chapitres 11 à 20 : 184 réglages sur 200 dans la cible en moyenne sur neuf tirages.
- Les écarts du contrôle de la v0.262 étaient surtout dus au hasard des tirages. La plupart des coefficients ne bougent que de quelques points.
- Sur les tirages 1 à 3, l'Alliance finit plus bas (44 %) que sur les six tirages de l'affinage. La Horde avait connu le même écart en v0.264 sur les tirages 4 à 6. La marge d'un groupe de trois tirages varie de 10 à 15 points ; sur neuf tirages, l'Alliance est à 52 %, dans la cible.
- **Falaises.** 5 réglages en sont : 15 Horde, 32 Horde, 34 Alliance, 40 Horde, 83 Alliance. Un point de PV de plus y fait passer de plus de 70 % à moins de 40 %. On garde le coefficient le plus proche de 55 %.

## Technique

- **Catalogue** (`campaign_catalogue.gd`) : coefficients des missions 1 à 100 de `HEROIC_HP_COEFFICIENTS` remplacés. Plus aucun coefficient calibré n'est sous le plancher.
- **Test** (`test_heroic_calibration.gd`) : les 400 coefficients calibrés valent au moins 105 et aucun réglage n'est relevé au plancher.
- **Rapports des versions précédentes** : ils se rejouent sans changement, avec leurs PV enregistrés.

## Limites

- Aucun essai en jeu par le porteur.
- La marge d'une mission varie encore d'environ 10 points d'un groupe de trois tirages à l'autre. C'est le hasard des offres de bonus et des champions.
