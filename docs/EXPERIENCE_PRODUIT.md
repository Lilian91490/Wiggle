# Wiggle — expérience quotidienne et règles d’engagement

Version du 28 octobre 2026. Ce document décrit les changements implémentés dans le projet Flutter et distingue les travaux nécessitant une configuration externe. Les détails scientifiques sont dans CATALOGUE_EXERCICES.md ; les contraintes publicitaires dans MONETISATION.md.

## 1. Promesse et hiérarchie

**« Une petite pause. Un vrai rendez-vous avec toi. »**

Objectif : rendre facile et gratifiant le retour quotidien au mouvement. La réussite produit est une habitude de pauses réparties, pas du temps d’écran supplémentaire. Les récompenses sont symboliques ; les badges corporels ne prétendent mesurer ni améliorer un organe à eux seuls.

Trois compteurs ont des rôles distincts :
- **Pauses et niveaux** : continuité avec l’application existante, toutes les pauses confirmées comptent. Aucun niveau historique n’est supprimé.
- **XP** : score supplémentaire de participation aux pauses guidées et défis, plafonné. Les XP ne sont pas de l’argent et ne déterminent pas un second niveau concurrent.
- **Série** : jours réellement actifs consécutifs, éventuellement reliés par un jour protégé. Un jour protégé n’ajoute ni jour actif, ni minute, ni pause.

## 2. Boucle Hook opérationnelle

| Étape | Déclenchement et expérience | Implémentation |
|---|---|---|
| Déclencheur | Rappel doux dans la plage choisie ; envie de retrouver sa progression | Notifications existantes, textes neutres, plafond quotidien |
| Action | Choisir une pause adaptée ; lire la consigne ; démarrer en un geste | Catalogue par défaut de 10 pauses guidées, filtres discret/dynamique |
| Récompense immédiate | Animation de victoire, retour haptique léger, XP et barre d’objectif | Écran de réussite après confirmation explicite |
| Variation | Mission différente selon la date, message de victoire alterné, badges et level-up à leurs seuils | Rotation déterministe : aucune loterie et aucun achat de chance |
| Investissement | Choisir son objectif 1/3/6, construire sa collection, personnaliser la carte Jardin | Préférences et historique locaux persistants |
| Retour | Prochain défi le lendemain, objectif de 4 jours actifs dans la semaine | Objectifs visibles sur accueil et progression |

Les missions et messages varient, mais les montants de récompense restent prévisibles. L’utilisateur sait ce qui compte et n’a pas besoin de regarder une annonce pour réussir.

## 3. Règles de calcul

### Session valide

`prête → en cours ↔ pause → minuteur terminé → confirmation → enregistrée`

- Quitter l’application suspend le minuteur ; le retour demande une reprise explicite.
- Quitter la séance avant confirmation ne crédite rien.
- Le bouton de confirmation est verrouillé pendant la sauvegarde ; les taps répétés ne relancent pas la validation.
- La durée enregistrée est la durée guidée complète et déclarée, pas une mesure de capteur.
- Les activités historiques courtes restent accessibles ; elles ne donnent pas les XP et défis réservés aux séances d’au moins 60 secondes.

### XP et niveaux

`XP de la pause = 10 si durée ≥ 60 s et parmi les 6 premières pauses guidées du jour ; sinon 0`

`Bonus du défi = 20 une seule fois par jour quand la mission est remplie`

Maximum = 80 XP par jour : 60 de pauses + 20 de mission. Les pauses suivantes restent enregistrées, sans encouragement à accumuler des XP sans limite.

Les niveaux historiques conservent la formule `pauses nécessaires au niveau n = 3 × n × (n + 1) / 2`. Niveau 0 au départ, niveau 1 à 3 pauses, niveau 5 à 45. L’écran de succès annonce le franchissement d’un niveau. Aucune publicité ne donne d’XP, de niveau ou de pause.

### Missions du jour

Rotation stable selon l’ordinal du jour civil, modulo 3. Une même date donne toujours la même mission, même après redémarrage.

| Mission | Condition de réussite | Cas limites |
|---|---|---|
| Discrétion | 3 pauses guidées marquées discrètes et confirmées avant 14 h | 14:00 est hors délai ; texte apaisé après échéance, autres pauses toujours valables |
| Découverte | 2 identifiants distincts de pauses guidées | Répéter le même mouvement ne crée pas de variété |
| Répartition | Une pause guidée avant midi et une à partir de midi | Plusieurs pauses dans la même période ne suffisent pas |

L’heure de confirmation fait foi, dans le fuseau local du téléphone. Le score reste local et n’est pas un classement sécurisé contre les changements manuels d’horloge.

### Streak Shield

- Un bouclier d’accueil gratuit ; stock maximum : un.
- Si la dernière activité était avant-hier et que le stock est disponible, la prochaine pause confirmée utilise le bouclier pour le jour manqué.
- Exemple : lundi actif, mardi absent, mercredi actif → série de **2 jours actifs**, mardi enregistré comme protégé, stock 0.
- Deux jours manqués ou plus ne sont pas couverts. Sans bouclier, une journée manquée fait repartir la série à 1 à la reprise.
- Tant qu’une reprise avec bouclier est possible, l’ancienne valeur est affichée ; la consommation et le journal du jour protégé se font à la confirmation.
- Recharge gratuite réclamable après quatre jours réellement actifs dans la même semaine civile, au plus une fois cette semaine et uniquement si le stock est vide.
- Les jours protégés n’aident pas à gagner un autre bouclier ou le décor Jardin.
- Le record reste acquis ; les badges historiques de série ne disparaissent pas après une interruption.
- Pas de bouclier publicitaire dans cette version : l’annonce récompense uniquement le décor.

### Collection corporelle

| Badge | Condition | Sens |
|---|---|---|
| 🦵 Jambes en mouvement | 10 séances guidées parmi marche, mollets, squats, genoux, marche sur place, escaliers | Régularité de pratique des jambes |
| 🌀 Explorateur de mobilité | 8 séances parmi chevilles, épaules et rotation du buste | Exploration de mobilité |
| 🌿 Rituel discret | 12 séances parmi les cinq pauses discrètes | Habitude compatible avec le bureau |

Les badges sont calculés à partir des comptes cumulés par exercice, conservés même lorsque le journal de 90 jours est purgé. Les douze badges historiques restent présents. Les nouveaux badges s’affichent dans Progression, avec seuil et état verrouillé/acquis ; ils ne déclenchent pas de popup supplémentaire.

## 4. Wireframes textuels des écrans

### A. Séance guidée

```text
                                     [Fermer]
                  🚶
          Marche dans le couloir
          Dynamique · 2 minutes

  Marche à une allure confortable.
  Tu dois pouvoir parler facilement.

  Bénéfice expliqué en une phrase
  [Protocole étudié — voir les références ▾]
  Consigne d’adaptation et d’arrêt

                  120
             (anneau de temps)

                [C’EST PARTI]
```

Pendant la séance : les détails scientifiques se replient, le bouton devient Pause. En arrière-plan : suspension. À zéro : **« J’ai réalisé cette pause »**. Le contenu défile sur petit écran et les boutons longs se replient ; aucun emplacement publicitaire.

### B. Félicitations

```text
                🎉 (apparition 450 ms)
                 Bien joué !

  Pause enregistrée. 3 aujourd’hui.
           Chaque reprise compte.

                  +30 XP
  ✨ Défi du jour réussi ! Bonus inclus : 20 XP.
  🚀 Nouveau niveau !              [si franchi]
  🛡️ Hier protégé.                 [si utilisé]

       Petit mouvement, belle régularité.
                  [TERMINER]
```

Le total affiché inclut le bonus : ne pas écrire +30 puis additionner encore +20. Si la limite XP est atteinte, afficher +0 XP tout en confirmant la pause réelle. Animation réduite à zéro si le système demande de réduire les animations ; retour haptique léger désactivé dans ce cas. Aucun son forcé.

### C. Score et progression

```text
  [Retour] Ma progression

  Niveau 5 — titre historique
  ███████░░░   pauses avant prochain niveau

  🌱 Tes petits objectifs
  240 XP · 🛡️ 1/1
  Règles du bouclier + dernier jour protégé

  Défi : une pause le matin et l’après-midi
  1/2 · +20 XP

  Aujourd’hui : 2/3 pauses
  4 min guidées · 1 pause debout déclarée
  Cette semaine : 3/4 jours actifs
  Objectif quotidien : [1] [3] [6]

  🌿 Décor Jardin
  [Obtenir gratuitement] / [Publicité : débloquer]

  Collection mouvement — pratique, pas santé
  🦵 Jambes : 8/10
  🌀 Mobilité : 8/8 ✓
  🌿 Discret : 5/12

  Badges historiques
```

Après déblocage du Jardin : l’offre publicitaire disparaît et un interrupteur permet de sélectionner le décor. La carte d’objectifs devient verte. Les autres caractéristiques visuelles historiques sont conservées.

## 5. Micro-copies

### Textes intégrés

| Situation | Texte |
|---|---|
| Notification FR | Une pause de mouvement ? Choisis un exercice adapté à ton moment. |
| Notification FR | Deux minutes pour marcher tranquillement, si le moment te convient. |
| Départ | C’EST PARTI 🔥 |
| Suspension | Faire une pause / Reprendre |
| Confirmation | J’ai réalisé cette pause |
| Retour | Pause enregistrée. Chaque reprise compte. |
| Défi réussi | ✨ Défi réussi. Reviens demain pour le prochain. |
| Défi expiré | Ce défi est terminé pour aujourd’hui. Tes autres pauses comptent toujours. |
| Recharge | Récupérer mon bouclier gratuit |
| Refus publicitaire | Pas maintenant |
| Publicité sans gain | Aucun bonus ajouté. Tes exercices restent disponibles. |

### Variantes éditoriales prêtes pour un test ultérieur

- Rappel contextuel : « Ta prochaine petite victoire tient en deux minutes. »
- Reprise après absence : « Ton prochain pas compte plus que le jour manqué. »
- Mission découverte : « Deux mouvements, une nouvelle façon de faire une pause. »
- Fin de journée : « Tu as fait une place au mouvement aujourd’hui. »

Pas de relance culpabilisante, de fausse urgence ou de promesse physiologique chiffrée.

## 6. Flux publicitaire cohérent

`Progression → offre explicite → confirmation → UMP → autorisation de requête → chargement → affichage volontaire → callback récompense → décor débloqué`

- Déblocage idempotent, local et cosmétique.
- Fermeture sans callback : aucun bonus, aucune perte de score.
- Callback gagné puis fermeture : décor conservé.
- Chargement limité à vingt secondes ; annonce tardive détruite.
- Si l’utilisateur quitte la page pendant le chargement, pas d’affichage tardif.
- Annonce non personnalisée demandée, sans transmission de l’historique d’activité.
- Gratuitement : trois jours actifs cette semaine permettent de réclamer le même décor.
- En debug : identifiants de test Google. En release : désactivé tant que les paramètres de production ne sont pas renseignés.

Le service est câblé, mais aucune diffusion réelle n’est déclarée prête sans compte AdMob, configuration UMP, identifiants de production et recette native. Le signalement in-app requis avant diffusion iOS et une éventuelle vérification serveur sont listés dans MONETISATION.md.

## 7. Qualité, limites et lancement

Les tests couvrent catalogue, conservation des données historiques, série/bouclier, plafond XP, unicité du bonus, échéance, semaine civile, rappels, filtres et affichage agrandi. Les tests ne prouvent pas une efficacité clinique ni une intégration publicitaire native sur appareil.

Les nouveaux contenus sont en français et anglais ; les autres langues utilisent un secours anglais. L’interface historique reste dans ses six langues. Les écritures locales utilisent SharedPreferences, sans serveur ni garantie de transaction distribuée ; pour une économie synchronisée ou de valeur, prévoir une base transactionnelle et SSV.

### Ordre de mise en ligne

1. Terminer la recette sur téléphone : reprise, notifications, accessibilité, annonces de test.
2. Relire le catalogue et traduire les nouveaux contenus pour les marchés visés.
3. Publier d’abord avec les annonces réelles désactivées.
4. Activer rewarded après configuration complète et revue de confidentialité.
5. Mesurer pauses répétées, retour J7/J30, acceptation des rappels et ressenti. Ajouter une bannière uniquement si elle ne dégrade pas ces résultats.

## Résultat de vérification — 28 octobre 2026

La suite Flutter passe : 13 tests, dont validation sans crédit automatique, double appui idempotent, conservation des statistiques, bouclier, bonus unique, plafond XP, échéance et répartition des missions. La recette publicitaire native et la compilation de livraison Android/iOS ne sont pas attestées par ces tests.
