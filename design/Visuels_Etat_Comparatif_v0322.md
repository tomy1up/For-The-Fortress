# Boutique · déblocage dans le comparatif

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Conditions encore à remplir](essais/etat_comparatif_v0322/Comparatif.png)

[Solde exact](essais/etat_comparatif_v0322/Solde.png) · [Renfort choisi](essais/etat_comparatif_v0322/Choix.png) · [Renfort choisi et amélioré](essais/etat_comparatif_v0322/Veteran.png)

## Lecture

Le prix permanent reste visible jusqu’à l’achat. Les missions restantes et le manque de PO apparaissent ensemble si nécessaire. Quand le profil autorise l’achat, montrer le solde qui resterait. Une fois la recrue acquise, indiquer son déblocage, sa sélection éventuelle et son amélioration si elle est acquise. Les statistiques du haut restent au niveau 1 sans bonus. En cas de profil bloqué, afficher uniquement « Progression indisponible » sur cette ligne.

## Intégration proposée

Remplacer la première ligne de comparison_note par trois emplacements à x 24, 324 et 624. Reprendre les motifs de ShopMarks, le statut de card_state et la décision de shop_error. Jauges de 260 × 4 px à y + 25. Garder la note de talents à y + 34 et le bouton inchangé. Aucun achat ni changement de sélection dans le comparatif.

## Contrôles

Atelier isolé en 1280 × 800. Huit situations par recrue sur profils en mémoire, soit 320 essais. Les cas couvrent les deux obstacles simultanés ou isolés, le solde exact, la possession, le choix, le choix avec amélioration et le profil bloqué. Focus du bouton Retour et données du profil conservés. Comparaison des pixels des 40 fiches avant et après sur un profil de 7 missions et 240 PO. Seul le pied de fiche change. Captures recadrées sur le panneau. Aucun changement dans le jeu.
