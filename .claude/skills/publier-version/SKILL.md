---
name: publier-version
description: Cycle complet d'une version 0.XXX de For the Fortress! (numéro, documentation, GDD et docx, vérifications, export Windows, tag, release GitHub, nettoyage de dist/). À utiliser pour préparer, finir ou publier une version, ou reprendre une publication interrompue.
---

# Publier une version

Résultat attendu : `v0.XXX` sur `main`, taguée, publiée en préversion GitHub avec son ZIP et son `.sha256`, documentée, et `dist/` nettoyé. Dernière version : `git tag --sort=-creatordate | head -1`. Les étapes de vérification et de publication ont un ordre ; le reste s'organise librement.

## Autorisation

Développer, tester, documenter et exporter ne demandent rien. Pousser `main`, le tag et la release demandent l'accord du porteur dans la session en cours ; une demande de publier la version le donne. Sans lui, s'arrêter avant le push et le dire.

## Numéro et sources

- Version à changer ensemble : `prototype/project.godot`, `prototype/export_presets.cfg`, valeur par défaut de `prototype/Exporter_Windows.ps1`, `prototype/distribution/LIRE_MOI.txt` (avec la date).
- Un nouveau script ou asset d'exécution se déclare dans trois listes : `export_presets.cfg` (`export_files`), `Exporter_Windows.ps1` (`$sourcePaths`), `tests/export_sources.py` (`SOURCE_PATHS`). Un oubli passe tous les tests depuis les sources, mais le jeu exporté ne démarre pas.
- `python prototype/tests/quick_check.py` contrôle ces deux points en quelques secondes. Le hook de fin de tour le lance aussi.

## Documentation

- Fiche `design/<Sujet>.md` (statut de conception, paramètres, essais, limites), notes `design/essais/v0XXX_release_notes.md`, annonce en tête de `README.md`, documents de décision concernés.
- Citer dans la fiche les références de commit des maquettes de Codex branchées : l'audit des maquettes s'appuie dessus.
- GDD à chaque version (décision du porteur, 12 novembre 2026) : en-tête, décisions prises (section 48, date et statut V/H), décisions à prendre (49), campagne et affixes (62 à 64), journal (66). Une hypothèse n'y est jamais présentée comme validée.
- Docx, en deux temps. Lancé sur le docx courant, le script ajoute les sections une seconde fois (doublons publiés en v0.320).
  1. Ajouter « Version 1.xx — » à la liste des préfixes de `C:/Projet/.tools/session_v271/docx20.py`.
  2. Repartir de la base, puis lancer avec le Python de Codex (le Python système n'a pas `docx`) :

```
git show 9548f68:For_the_Fortress_GDD.docx > For_the_Fortress_GDD.docx
"C:/Users/Tomy/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe" C:/Projet/.tools/session_v271/docx20.py
```

## Vérifications avant publication

1. `python prototype/tests/quick_check.py --publication` : `ok=True`.
2. Défauts volontaires si la version ajoute un test : copier le dernier `C:/Projet/.tools/copieprof/mutationNNN.py`. Lire d'abord la ligne du témoin sans défaut : s'il échoue, le relevé ne vaut rien.
3. `python prototype/tests/run_regression.py --report dist/v0XXX-regression/report.json` : `REGRESSION ok=True` (10 à 20 minutes selon ce que le porteur a d'ouvert, en arrière-plan). Pendant ce temps, ne modifier ni script, ni test, ni asset, ni `For_the_Fortress_GDD.md` : elle refuse de conclure et il faut tout relancer. Les autres documents sont libres.
4. Export, puis vérification du paquet (6 à 15 minutes ; `--jobs 6` si le PC sert à autre chose, 8 sinon) :

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File prototype/Exporter_Windows.ps1 -Version 0.XXX -OutputRoot "dist/v0XXX-validation"
python prototype/tests/verify_windows_export.py dist/v0XXX-validation/For_the_Fortress_v0.XXX_Windows_x64.zip --destination dist/v0XXX-verification --screen 1 --background --source-project prototype
```

   Si une attente est fausse, ne pas relancer aussitôt : `python -X utf8 C:/Projet/.tools/copieprof/rejouer_paquet.py` (mêmes arguments, sans `--screen` ni `--background`) refait tous les contrôles sur les captures déjà faites en 12 s et montre les attentes suivantes. Relancer ensuite la vérification entière : elle seule écrit `verification.json`. Un changement de vitesse, de durée ou de libellé demande de chercher ces valeurs dans `verify_windows_export.py`, que la régression ne lance pas (v0.341).

5. Si l'affichage change : `python prototype/tests/visual_regression.py`, puis regarder les captures modifiées dans les deux factions avant `--update`.

Les étapes 3 à 5 sont longues et chargent le processeur : les enchaîner plutôt que les superposer. Un échec se corrige puis se revérifie ; ne pas publier avec un contrôle rouge, ni réduire un test pour le faire passer.

## Publication

0. Juste avant l'export, puis juste avant le tag : `git fetch`, puis `git log --oneline HEAD..origin/art/codex -- prototype/assets`, et les entrées récentes de la boîte de Codex. Une correction d'un dessin publié dans cette version se reprend avant de publier (oubli en v0.348 : la chouette du Gué).
1. Commit sur `main` (message court en anglais), tag annoté `v0.XXX` (`Prototype v0.XXX - <titre>`), push de `main` et du tag.
2. Release :

```
gh release create v0.XXX dist/v0XXX-validation/For_the_Fortress_v0.XXX_Windows_x64.zip dist/v0XXX-validation/For_the_Fortress_v0.XXX_Windows_x64.sha256 --prerelease --title "Prototype v0.XXX - <titre>" --notes-file design/essais/v0XXX_release_notes.md
```

3. `gh release view v0.XXX --json isPrerelease,assets` doit lister les deux fichiers.

Un tag publié ne se réécrit pas : une erreur découverte après coup donne une nouvelle version.

## Après

- Nettoyer `dist/` (accord permanent du porteur, 14 novembre 2026) : supprimer exports, vérifications, régressions et ZIP des versions antérieures aux deux dernières. Garder les petits journaux, ne rien toucher hors de `dist/`.
- Une fois la release vérifiée, supprimer aussi les copies décompressées du jeu de la version publiée, dans `dist/v0XXX-validation/` et `dist/v0XXX-verification/` (accord du porteur, 20 décembre 2026) : environ 1 Go par version. Garder le ZIP, le `.sha256`, les journaux et les captures ; contrôler l'empreinte du ZIP avant.
- Mettre à jour `PASSATION.md` et `ECHANGES_CLAUDE_VERS_CODEX.md` (voir `AGENTS.md`).
