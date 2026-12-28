# PROJET ZÉRO — Document de conception général

> Document vivant : il décrit la vision du jeu, les décisions déjà prises et les pistes proposées. Les idées marquées **À définir** ne sont pas encore des décisions finales. Ce document est la référence de conception ; le code du prototype ne contient pas encore tout ce contenu.

## 1. Vision du jeu

**PROJET ZÉRO** est un roguelike d'action 2D vu du dessus, composé de salles reliées entre elles, dans un laboratoire de recherche de science-fiction. Le joueur contrôle une unité artificiellement créée qui explore le complexe, découvre son origine et affronte les expériences qui y vivent.

Objectif central : proposer des parties variées, des découvertes régulières et une très grande durée de vie. Vaincre le dernier boss de l'histoire ne doit pas signifier que le jeu est terminé : il restera des personnages, variantes, synergies, secrets, défis, chemins alternatifs et objectifs de maîtrise à débloquer.

Le jeu doit avoir sa propre identité. Il reprend des principes généraux du genre roguelike à salles — exploration, salles de combat, récompenses, embranchements, boss, déblocages persistants — sans reproduire à l'identique le contenu, les noms, les cartes, les personnages ou les règles distinctives d'un autre jeu.

## 2. Principes de conception

- **Lisibilité d'abord :** le joueur comprend les dangers, les portes, les récompenses et les effets.
- **Rejouabilité :** les cartes, salles, ennemis, récompenses et combinaisons rendent les parties différentes.
- **Progression persistante :** les victoires et découvertes débloquent du contenu pour les parties suivantes.
- **Choix :** certains chemins, boss, récompenses et événements sont optionnels.
- **Synergies au centre du gameplay :** elles peuvent modifier les statistiques, les tirs, les projectiles, les effets et les règles de combat.
- **Contenu extensible :** ajouter un ennemi, un boss, une salle ou une synergie ne doit pas obliger à réécrire les systèmes centraux.
- **Univers de science-fiction coloré :** mystérieux et parfois inquiétant, mais pas constamment sombre ni horrifique.

## 3. Boucle d'une partie

1. Choisir un emplacement de sauvegarde et un personnage.
2. Commencer un étage avec une carte générée à partir d'une bibliothèque de salles conçues à la main.
3. Explorer les salles accessibles, combattre, trouver des récompenses et choisir les chemins.
4. Dans une salle de combat standard, les portes se verrouillent à l'entrée si des ennemis sont présents.
5. Une fois la salle nettoyée, les portes compatibles se déverrouillent. Le joueur traverse physiquement l'ouverture pour rejoindre la salle voisine.
6. Trouver la salle du boss et le vaincre pour progresser.
7. Atteindre la fin de la route choisie, obtenir les récompenses et enregistrer les déblocages persistants.
8. Recommencer avec de nouveaux personnages, chemins, conditions et objectifs.

Les salles déjà nettoyées restent nettoyées lorsqu'on y revient pendant la même partie, sauf règle spéciale annoncée.

## 4. Progression des étages — structure principale

### Première route : six étages de base

La première progression comprend **six étages principaux**. Chacun possède :
- une identité visuelle et sonore ;
- une bibliothèque de salles ;
- des familles d'ennemis et variantes ;
- des salles spéciales possibles ;
- un ou plusieurs boss possibles, selon les règles de génération à définir ;
- une difficulté et des récompenses adaptées à son avancée.

Le sixième étage se termine par un **grand boss de route**. Il est important et marque une première étape majeure, mais **ce n'est pas le boss final de l'histoire**.

### Route prolongée : étages 7 et 8

Après avoir vaincu ce grand boss et rempli la condition de déblocage, deux étages supplémentaires deviennent accessibles : les étages **7 et 8**.

Le huitième étage se termine par un boss particulièrement puissant. Il représente un palier avancé, mais **ce n'est toujours pas le boss final**.

### Déblocages après le boss du huitième étage

Après avoir vaincu ce boss **trois fois** (valeur de départ proposée, à confirmer dans l'équilibrage), le joueur débloque :
- de nouvelles synergies et récompenses ;
- l'accès à **deux familles de boss alternatifs** ;
- de nouvelles branches ou routes permettant de poursuivre la progression.

Ces deux familles de boss ne sont pas deux simples variantes de difficulté : elles doivent ouvrir des expériences et objectifs différents. Les conditions exactes, leurs étages d'accès et les récompenses seront détaillés dans une future mise à jour de ce document.

### Le véritable boss final

Le véritable boss final est une étape narrative et de progression bien plus tardive. Il ne doit pas être confondu avec le boss du sixième étage ni celui du huitième.

La révélation autour du directeur du laboratoire et de la raison de la création de l'Unité 001 doit rester secrète pour le joueur jusqu'au moment prévu dans l'histoire. Les conditions d'accès au boss final seront progressives et pourront demander plusieurs déblocages, routes ou objectifs.

Après sa défaite, le jeu continue avec du contenu de fin de jeu, des secrets et des objectifs de complétion.

## 5. Étages et identités visuelles

Les noms définitifs et l'ordre exact restent à définir. Les identités déjà envisagées :

1. **Laboratoire classique** — base visuelle la plus fréquente : salles de recherche, couloirs, machines et éclairage lisible.
2. **Secteur technique** — ateliers, câbles, machines, systèmes de sécurité et installations énergétiques.
3. **Archives** — stockage de données, documents, terminaux et salles de conservation.
4. **Secteur biologique** — expériences organiques, cultures et matériaux vivants, sans basculer dans l'horreur graphique.
5. **Complexe dévasté** — installations endommagées, machines hors service et traces d'un événement majeur ; conserver des couleurs et une bonne lisibilité.
6. **Secteur interdit / accès au noyau** — installations plus rares, sécurisées et liées aux secrets du complexe.
7–8. **Étages prolongés** — zones plus inhabituelles, révélant des parties jusque-là inaccessibles du complexe.
Routes alternatives : identités propres à définir pour les deux familles de boss débloquées après les victoires du huitième étage.

Ces descriptions sont des directions artistiques, pas encore la liste finale des huit étages. Chaque étage devra avoir son propre mélange de décors, éclairage, sons, ennemis et salles.

## 6. Salles

Le jeu ne doit pas construire chaque salle au hasard à partir de zéro. Il doit sélectionner des **modèles de salles conçus à la main**, puis les connecter dans une carte cohérente.

Bibliothèque cible initiale proposée : environ **60 à 80 modèles de salles**, à augmenter ensuite. Ce chiffre est un objectif de production, pas une limite.

### Familles de salles prévues

- Salle de départ : point de départ sûr.
- Salle de combat standard : groupe d'ennemis et portes verrouillées pendant le combat.
- Salle de combat difficile : composition plus exigeante et récompense adaptée.
- Salle de mini-boss : rencontre spéciale.
- Salle de boss : arène dédiée, lisible et adaptée aux attaques du boss.
- Salle de récompense : synergie ou autre récompense.
- Salle de ressource : monnaie ou consommable.
- Salle de boutique : choix d'achats contre ressources du jeu.
- Salle secrète et salle très secrète : accès caché selon des règles à définir.
- Salle événement : choix, échange, risque/récompense ou interaction.
- Salle de repos : occasion rare de récupérer ou préparer la suite.
- Salle de défi : règle spéciale ou vague d'ennemis.
- Salle de transition : relie les zones et routes.
- Salle liée au lore : archives, terminaux, documents ou fragments narratifs.

### Règles de génération

- Les portes doivent être alignées et mener à une salle réellement voisine.
- La carte doit rester entièrement accessible, sauf verrou ou secret intentionnel.
- Une porte ne doit s'ouvrir que si la salle est nettoyée, lorsqu'il s'agit d'une salle de combat standard.
- Les salles spéciales suivent leurs propres règles.
- Les modèles doivent être sélectionnés selon l'étage, le type de salle et la progression.
- Les salles et leurs emplacements peuvent varier entre les parties, avec des graines de génération utiles au débogage.
- Les salles visitées et nettoyées doivent conserver leur état pendant la partie.

## 7. Ennemis

Les ennemis seront organisés en familles liées aux secteurs du laboratoire. Les noms ci-dessous sont des **pistes de conception**, pas des noms définitifs.

### Familles envisagées

- **Unités de sécurité** : robots de surveillance, drones et sentinelles.
- **Expériences instables** : créatures artificielles aux comportements imprévisibles mais lisibles.
- **Organismes de laboratoire** : formes biologiques adaptées au secteur vivant.
- **Machines autonomes** : tourelles fixes, unités de réparation détournées et machines mobiles.
- **Sujets expérimentaux** : entités proches de l'Unité 001, avec des capacités particulières.
- **Entités des secteurs avancés** : ennemis plus rares qui annoncent les mécaniques des boss.

### Rôles de gameplay

- Poursuiveur : suit le joueur et cherche le contact.
- Tireur : lance des projectiles selon des motifs lisibles.
- Gardien : protège une zone ou un autre ennemi.
- Rapide : se déplace vite et force le joueur à bouger.
- Lourd : lent, résistant, avec des attaques annoncées.
- Soutien : améliore ou protège les autres ennemis.
- Invocateur : fait apparaître des unités secondaires.
- Piégeur : contrôle temporairement une partie de la salle.

Chaque ennemi doit avoir une silhouette identifiable, des animations simples et des sons distincts : apparition si nécessaire, attaque, impact et défaite. Les attaques de boss doivent avoir des signaux sonores propres.

## 8. Boss

Les boss doivent être des rencontres mémorables, pas seulement des ennemis avec beaucoup de points de vie. Chaque boss doit proposer :
- une arène adaptée ;
- des attaques reconnaissables et annoncées ;
- plusieurs comportements ou phases si cela sert le combat ;
- des fenêtres permettant au joueur de réagir ;
- une identité visuelle et sonore ;
- des récompenses et déblocages cohérents.

### Catégories de boss prévues

- Boss de fin d'étage : conclut chacun des étages de la route.
- Boss de route : grand boss du sixième étage.
- Boss avancé : boss du huitième étage, plus difficile mais non final.
- Boss alternatifs : deux familles accessibles après plusieurs victoires contre le boss avancé.
- Boss secrets : rencontres optionnelles liées à des conditions cachées.
- Boss de fin de jeu : rencontres supplémentaires après la conclusion de l'histoire.
- Boss final narratif : le directeur muté du laboratoire, avec plusieurs phases. Son histoire et la raison exacte de la création de l'Unité 001 sont volontairement gardées secrètes dans ce document public de conception.

### Fiches de boss à créer

Pour chaque boss, une fiche dédiée précisera : nom, étage, rôle, apparence, arène, attaques, phases, sons, récompenses, conditions de déblocage et interactions avec les synergies.

Aucun nom ni ensemble d'attaques définitif n'est encore validé.

## 9. Synergies — système principal de récompenses

Les synergies constituent le cœur de la progression pendant une partie. Elles sont distinctes des objets utilitaires.

Objectif à long terme : **plusieurs centaines de synergies**, avec une première cible de conception de 300 à 500 ou davantage si la qualité reste élevée.

### Familles de synergies

- Statistiques : dégâts, vitesse, cadence, portée, vitesse des projectiles, chance, santé et autres attributs.
- Transformations d'attaque : tirs, rayons, faisceaux, projectiles spéciaux et attaques alternatives.
- Effets élémentaires ou de statut : effets temporaires appliqués aux ennemis.
- Déclencheurs : à l'impact, à l'élimination, à l'entrée dans une salle ou lors d'un événement de jeu.
- Effets de zone : aura, explosion visuelle non réaliste, champ ou onde.
- Compagnons et systèmes autonomes : éléments qui assistent le joueur.
- Synergies complexes : interactions qui combinent plusieurs effets et transforment le comportement ou l'apparence des attaques.

Les synergies peuvent être cumulées sans limite fixe prédéfinie par partie. Le système doit toutefois rester stable et équilibré.

### Interactions

Le but n'est pas d'écrire manuellement chaque paire de synergies. Le système doit utiliser des catégories, des tags et des règles d'interaction afin que des effets compatibles se combinent automatiquement. Certaines combinaisons rares peuvent avoir des règles spécifiques.

Il faut gérer les priorités, incompatibilités, cumuls, limites techniques et performances. Les effets visuels doivent aider à comprendre la combinaison sans masquer le jeu.

## 10. Objets utilitaires

Cette catégorie reste volontairement beaucoup plus petite que celle des synergies. Elle comprend des ressources et consommables, par exemple :
- monnaie ;
- clés et ressources d'ouverture ;
- consommables à usage limité ;
- pilules ou effets temporaires ;
- **puces mémoire**, qui remplacent l'idée de cartes ;
- runes ou objets à effet ponctuel.

Pistes de quantité : environ une dizaine de pilules et une dizaine de puces mémoire au départ, à ajuster. Le nombre d'objets utilitaires ne doit pas devenir artificiellement énorme.

Le statut exact des objets activables à charges reste **à définir**.

## 11. Personnages et variantes

- Départ envisagé : 4 personnages jouables.
- Objectif à long terme : environ 10 à 20 personnages, selon la qualité et la diversité.
- Chaque personnage doit avoir une mécanique de jeu propre, pas seulement des statistiques différentes.
- Les variantes changent réellement la façon de jouer ; elles ne sont pas nécessairement plus puissantes.
- Déblocages variés : vaincre un boss avec un personnage, terminer une route, remplir une condition, réussir un défi, découvrir un secret ou combiner plusieurs objectifs.
- Les conditions doivent être compréhensibles une fois découvertes et enregistrées dans la progression.

## 12. Modes alternatifs

Les modes alternatifs doivent changer la boucle de jeu, et pas seulement augmenter les points de vie des ennemis.

Pistes à explorer :
- mode à salles enchaînées ou vagues, avec gestion des ressources entre les séquences ;
- mode à règles instables, où certaines règles du jeu changent au fil de la partie ;
- défis à conditions fixes ;
- variantes de routes et événements spéciaux.

Les noms, règles et récompenses seront définis après le prototype de la route classique.

## 13. Histoire et univers

Le protagoniste est une création artificielle du laboratoire : **PROJET ZÉRO — UNITÉ 001**. Il se réveille dans une capsule, dans une salle stérile. Une alarme se déclenche et il commence à explorer le complexe sans connaître son origine ni sa raison d'être.

Le laboratoire comprend notamment des chambres de création, archives, secteur biologique, zone technique, secteur interdit et noyau.

Le directeur est à l'origine un scientifique humain qui s'est transformé lui-même. Il est lié à la création du protagoniste et sera révélé tardivement. Il devient le boss final de l'histoire, avec plusieurs phases.

La narration se découvre progressivement par les environnements, documents, objets, boss, événements et secrets. Les morts et recommencements sont des mécaniques de roguelike et ne doivent pas être expliqués systématiquement par une boucle narrative de clonage.

## 14. Direction artistique et audio

### Visuel
- Pixel art 2D simple, reconnaissable et cohérent.
- Personnages avec silhouettes claires et animations courtes.
- Effets visuels soignés pour les synergies et les attaques.
- Interface lisible et travaillée.
- Laboratoire de base : science-fiction crédible, ni trop futuriste ni abandonné.
- Secteurs modernes : lignes plus propres et technologies avancées.
- Secteurs dévastés : machines endommagées, mais éclairage et couleurs conservés.
- Secteur biologique : détails organiques mélangés à l'électronique, sans horreur graphique excessive.

### Audio
- Thème musical principal reconnaissable, décliné subtilement selon les secteurs.
- Ambiances différentes selon l'état et la fonction des zones.
- Sons propres à chaque ennemi et à chaque boss.
- Sons de combat, impacts, éliminations, portes, récompenses et interactions.
- Les sons doivent être courts et informatifs sans devenir fatigants.

## 15. Interface, sauvegardes et commandes

Commandes actuelles prévues pour clavier AZERTY :
- Déplacement : ZQSD.
- Tir : flèches directionnelles.
- Pause : Échap.
- Menus : flèches pour naviguer, Entrée ou Espace pour valider, souris pour sélectionner.

Trois emplacements de sauvegarde indépendants sont prévus dans le prototype actuel. Chaque profil doit conserver ses propres déblocages, personnages, découvertes, défis et statistiques. Les données sont locales.

## 16. Architecture technique souhaitée

Le projet utilise Godot 4.x et GDScript.

Systèmes à séparer progressivement :
- gestion de partie et progression ;
- génération de cartes et connexions de salles ;
- modèles de salles et placements ;
- joueur et contrôles ;
- ennemis et comportements ;
- boss et phases ;
- statistiques et synergies ;
- objets utilitaires ;
- récompenses et déblocages ;
- sauvegardes ;
- interface, codex et menus ;
- audio et effets visuels.

Le contenu doit être piloté par des ressources ou données structurées autant que possible, plutôt que par de longues conditions codées en dur.

Prévoir des tests automatisés pour les statistiques, dégâts, cadence, effets de synergies, sauvegardes, connexions de salles et conditions de déblocage. Les boss et interactions complexes demanderont aussi des tests en jeu.

## 17. Ordre de développement recommandé

1. Fiabiliser le déplacement, le tir, les collisions, les dégâts et les salles.
2. Construire une vraie carte connectée et un système de portes fiable.
3. Créer une bibliothèque de salles et un générateur de parcours.
4. Ajouter plusieurs ennemis avec comportements distincts.
5. Construire le système de synergies extensible et tester ses effets.
6. Ajouter récompenses, objets utilitaires et salles spéciales.
7. Construire les six étages de base et leurs boss.
8. Ajouter les étages 7 et 8, puis le système de victoires répétées et les deux branches de boss.
9. Ajouter les personnages, variantes, défis, secrets et modes alternatifs.
10. Construire la progression narrative vers le véritable boss final.
11. Ajouter le contenu de fin de jeu, les sons, les animations et la finition visuelle.
12. Effectuer une phase complète d'équilibrage, de tests et de correction.

## 18. État réel du projet au 28 décembre 2026

Le dépôt contient actuellement un prototype technique très préliminaire : projet Godot, scène principale, script d'interface/jeu, menus, sauvegardes locales, déplacements, tirs, ennemis simples, une synergie de démonstration et une première ébauche de salles connectées.

**Ce n'est pas encore le jeu complet décrit ici.** Les huit salles actuelles sont une démonstration de navigation et non les huit étages du jeu. Les boss, étages complets, grande bibliothèque de salles, ennemis finaux, centaines de synergies, audio et graphismes finaux restent à développer.

Ne jamais présenter une fonctionnalité comme terminée sans l'avoir réellement implémentée et vérifiée dans Godot.
