---
name: integrer-codex
description: Intégrer le travail de Codex (branche art/codex) dans main et vérifier quelles maquettes acceptées restent à brancher. À utiliser quand le porteur relaie un message de Codex, demande une fusion ou un audit des maquettes, et avant d'affirmer que tout est branché.
---

# Intégrer les livraisons de Codex

Résultat attendu : les livraisons prêtes sont dans `main`, contrôlées, et la liste de ce qui reste est exacte.

## Savoir ce qui attend

```
git fetch origin
python prototype/tools/audit_maquettes.py
git log --oneline main..origin/art/codex
git diff --stat main...origin/art/codex -- prototype
```

L'audit lit la boîte de Codex sur sa branche et cherche chaque référence acceptée dans le GDD et les fiches.

- « Sans trace » : pas encore branché, ou branché sans référence dans la fiche. Vérifier dans le code.
- « À lire » : accord sans référence de commit. Lire l'entrée et chercher par mots-clés.
- L'audit part du 1er décembre 2026 ; `--depuis 2026-11-01` remonte plus loin, avec du bruit (lots de novembre intégrés sans référence).

Ne jamais écrire « toutes les maquettes sont branchées » sans cet audit lancé dans la session : l'affirmation a été fausse deux fois (v0.320 et v0.326).

Les accords n'ont pas tous la même portée. « Acceptée par le porteur » ou « accord provisoire du porteur » : à brancher. « Accord de principe » : accepté par défaut depuis la décision du 14 décembre 2026, sous réserve de ses retours. Aucun accord mentionné, ou « non prêt » : ne pas brancher.

## Fusionner

La fusion dans `main` demande l'accord du porteur dans la session ; relayer un message de Codex qui demande l'intégration le donne. Arbre propre avant de commencer. Garder les versions de Codex pour ses zones de fichiers et les nôtres pour le code (zones dans `AGENTS.md`).

## Contrôler

- `python prototype/tests/quick_check.py`, validateur `prototype/tools/validate_animations.gd` (Godot `--headless --script`), suites ciblées, puis régression complète.
- Captures en situation avec la Skill `verify` : ancrage des pieds, profondeur dans les deux sens, départ des projectiles, lisibilité à taille de jeu, deux factions.
- Après une fusion d'images, réimporter avec Godot `--headless --path prototype --import`.

Corriger soi-même un ancrage ou un réglage, et le signaler à Codex pour ses sources. Un dessin à refaire repart dans `TODO_VISUELS.md`.

## Rendre compte

Entrée dans `ECHANGES_CLAUDE_VERS_CODEX.md` : commit fusionné, entrées que Codex peut passer en `traité`, corrections à reprendre, ce qui reste hors du jeu et pourquoi.
