# Boutique · dégâts selon le type d’ennemi

Maquette du 13 décembre 2026 sur la v0.322. Présentation acceptée provisoirement par le porteur le 13 décembre 2026.

![Comparaison à taille native](essais/profils_boutique_v0322/Comparatif.png)

[Arbalète lourde](essais/profils_boutique_v0322/Arbalete.png) · [Fronde elfe](essais/profils_boutique_v0322/Fronde.png) · [Lanceur de masse orc](essais/profils_boutique_v0322/Masse.png) · [Sarbacane gobeline](essais/profils_boutique_v0322/Sarbacane.png)

## Lecture

Les bandeaux montrent comment la cible modifie les dégâts directs de la recrue. Les pastilles à droite comparent les deux unités sur cette même cible. Contre un rapide, la Sarbacane passe de 8,5 à 15,3 par tir et reste à 0,7 sous le troll. Contre un petit ennemi, le Lanceur de masse fait jeu égal avec le troll à 16, donc aucune pastille.

## Intégration proposée

Pour les types 24 et 28, distinguer les lourds, les petits et les autres. Pour les types 25 et 29, distinguer les rapides, les lourds et les autres. Utiliser les groupes du modèle et Model.target_multiplier. Un rapide peut aussi appartenir aux petits. Ne compter que les multiplicateurs de la recrue concernée.

Après les dégâts ordinaires, ajouter deux lignes de 42 px et recentrer le panneau. Arrêter les bandeaux de 766 × 36 px avant les pastilles. Réinitialiser les positions en changeant de fiche. Prévoir neuf lignes pour la Horde ou une zone dédiée aux deux lignes conditionnelles.

## Contrôles

Atelier isolé en 1280 × 800. Seules les quatre fenêtres prévues changent sur 40 paires de captures. Focus clavier et profil en mémoire conservés. Comparaison des multiplicateurs des deux colonnes pour les identifiants ennemis de 0 à 17 sur chaque fiche concernée. Aucun changement dans le jeu.
