PROJET ZÉRO — Godot 4

Roguelike d'action 2D vu du dessus, dans un laboratoire de recherche de science-fiction. Le dépôt contient le prototype technique et les documents de conception.

Documents du projet
DOCUMENT DE CONCEPTION — vision complète, étages, salles, ennemis, boss, synergies, personnages, modes et feuille de route

Ce document distingue les décisions déjà prises des pistes encore à définir. Il décrit la vision à long terme ; tout ce qui y figure n'est pas encore implémenté dans le prototype.

Importer le projet
Installer Godot 4.x stable.
Cloner ce dépôt avec GitHub Desktop.
Dans Godot : Importer puis sélectionner project.godot.
Lancer le projet avec F6/F5.
Commandes prévues
Déplacement : ZQSD (touches physiques, clavier AZERTY).
Tir : flèches directionnelles.
Pause : Échap (puis Entrée pour revenir au menu).
Menus : flèches haut/bas, Entrée ou Espace pour valider ; clic souris pour sélectionner.
Vision de progression
Six étages de base, puis deux étages prolongés débloqués après le grand boss du sixième.
Un boss avancé au huitième étage ; après plusieurs victoires contre lui, deux familles de boss alternatifs et de nouvelles branches deviennent accessibles.
Le véritable boss final est une étape narrative ultérieure, distincte des boss des étages 6 et 8.
Le jeu doit proposer beaucoup de contenu à débloquer après la conclusion de l'histoire.

Les détails et les éléments encore à définir sont dans le document de conception.

État réel du prototype

Prototype jouable d'un étage : carte aléatoire de 9 salles, salle de départ sûre, trois types d'ennemis (poursuiveur, tireur, rapide), un boss qui termine l'étage, tir continu, une synergie de démonstration et trois sauvegardes locales.

Restent à développer : les autres étages et boss, la bibliothèque de salles, les synergies, les personnages, les sons et les graphismes finaux.

Vérifié avec Godot 4.2.2 sans affichage (scripts et génération des cartes). L'équilibrage reste à tester en jouant.

Sauvegardes

Les sauvegardes locales sont écrites dans user://saves/. Elles ne doivent pas être ajoutées à Git.# PROJET ZÉRO — Godot 4

Roguelike d'action 2D vu du dessus, dans un laboratoire de recherche de science-fiction. Le dépôt contient le prototype technique et les documents de conception.

## Documents du projet

- **[DOCUMENT DE CONCEPTION — vision complète, étages, salles, ennemis, boss, synergies, personnages, modes et feuille de route](DOCUMENT_DE_CONCEPTION.md)**

Ce document distingue les décisions déjà prises des pistes encore à définir. Il décrit la vision à long terme ; tout ce qui y figure n'est pas encore implémenté dans le prototype.

## Importer le projet

1. Installer Godot 4.x stable.
2. Cloner ce dépôt avec GitHub Desktop.
3. Dans Godot : **Importer** puis sélectionner `project.godot`.
4. Lancer le projet avec **F6/F5**.

## Commandes prévues

- Déplacement : **ZQSD** (touches physiques, clavier AZERTY).
- Tir : **flèches directionnelles**.
- Pause : **Échap**.
- Menus : flèches haut/bas, **Entrée ou Espace** pour valider ; clic souris pour sélectionner.

## Vision de progression

- Six étages de base, puis deux étages prolongés débloqués après le grand boss du sixième.
- Un boss avancé au huitième étage ; après plusieurs victoires contre lui, deux familles de boss alternatifs et de nouvelles branches deviennent accessibles.
- Le véritable boss final est une étape narrative ultérieure, distincte des boss des étages 6 et 8.
- Le jeu doit proposer beaucoup de contenu à débloquer après la conclusion de l'histoire.

Les détails et les éléments encore à définir sont dans le document de conception.

## État réel du prototype

Le projet est encore au stade préliminaire : menus, sauvegardes locales, déplacements, tirs, ennemis simples, une synergie de démonstration et une première ébauche de salles connectées.

Les salles actuelles servent à tester la navigation. Elles ne représentent pas encore les huit étages complets. Les boss, les étages finalisés, la bibliothèque de salles, la collection étendue de synergies, les personnages complets, les sons et les graphismes finaux restent à développer.

Aucun test d'exécution Godot n'est revendiqué tant que le jeu n'a pas été lancé et vérifié dans le moteur.

## Sauvegardes

Les sauvegardes locales sont écrites dans `user://saves/`. Elles ne doivent pas être ajoutées à Git.
