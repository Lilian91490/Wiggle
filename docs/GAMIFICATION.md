# Engagement et parcours utilisateur

Mise à jour du 28 octobre : voir [la spécification consolidée](EXPERIENCE_PRODUIT.md), qui fait foi pour les nouvelles règles de bouclier, XP, missions et collection.

## Objectif produit

Aider à répéter des pauses réparties dans la journée. Ne pas maximiser le temps passé devant l’écran. Fogg (motivation, facilité, déclencheur) sert de cadre de conception, pas de preuve clinique d’efficacité : https://www.behaviormodel.org/home

## Parcours implémenté

1. Accueil : conserver l’onboarding et les réglages existants, annoncer des pauses à son rythme.
2. Choisir une pause dans les deux groupes ou utiliser la suggestion parmi les nouvelles fiches.
3. Voir durée, consigne, bénéfice et niveau de preuve. Les exercices historiques restent disponibles séparément.
4. Réaliser la pause avec possibilité d’interrompre. Le passage en arrière-plan suspend le minuteur.
5. Confirmer la réalisation : seules les séances confirmées alimentent les compteurs, la série, les badges et les niveaux existants.
6. Feedback factuel après la pause, sans dette ni promesse de guérison.
7. Carte d’objectifs sur l’accueil et la progression : 1, 3 ou 6 pauses par jour, réglage par défaut 3. Défi hebdomadaire : au moins une pause sur quatre jours distincts de la semaine civile, lundi–dimanche.
8. Décor Jardin disponible après trois jours actifs dans la semaine ou par une publicité volontaire. Une fois gagné, il reste disponible et peut être activé/désactivé sur la carte d’objectifs.

## Règles et persistance

- Les jours de la série sont des jours calendaires consécutifs. L’objectif quotidien n’est pas une condition pour garder sa série : une pause confirmée suffit.
- Plusieurs pauses le même jour n’ajoutent qu’un jour de série. Sans bouclier, la série affichée expire après une journée entière sans pause ; avec un bouclier, une reprise après un seul jour manqué reste possible. Le record est conservé : les badges de série restent acquis.
- Les niveaux et les douze badges historiques sont conservés. Les niveaux dépendent du total de pauses, sans multiplicateur publicitaire. Un score XP distinct, plafonné à 80 par jour, est ajouté sans modifier les niveaux historiques.
- Le journal journalier est local, borné à environ 90 jours. Les totaux historiques, exercices essayés et badges vus restent préservés. Les anciens totaux ne sont pas inventés rétroactivement dans le journal.
- Les minutes guidées et pauses debout sont déclaratives. Les mouvements assis peuvent alimenter l’habitude sans être classés comme pauses debout.
- Le décor ne modifie jamais les statistiques d’activité.

## Notifications mises en œuvre

Respect des horaires et jours existants, maximum quatre rappels par jour ; arrêt après deux rappels sans mouvement reconnu ou séance confirmée. La reprise est possible après mouvement ou pause confirmée, dans le plafond quotidien, ou le jour suivant. Les compteurs sont persistés par le service, y compris à son redémarrage. Textes neutres et priorité normale ; aucune publicité dans les notifications. Le téléphone ne mesure pas directement la posture assise.

## Suite du plan produit

- La répartition matin/après-midi est une des missions tournantes implémentées. Une personnalisation progressive reste une évolution.
- Le bouclier gratuit est implémenté pour un seul jour manqué ; les jours de repos personnalisés restent une évolution.
- Tester un rappel reportable et un mode réunion explicite. L’intégration agenda n’est pas implémentée.
- Pour les personnes ne pouvant pas se lever, prévoir un parcours adapté et une métrique pertinente sans présenter les mouvements assis comme inutiles.
- Si un cercle social est ajouté, partage volontaire et défi collectif de régularité, sans classement de performance physique.

## Évaluation

Indicateur principal : pauses déclarées réparties dans la semaine par utilisateur. Secondaires : réalisation, retour J7/J30, désactivation des rappels et confort ressenti. Tester les choix d’objectifs et les rappels avec un groupe témoin. Les métriques ne prouvent pas une réduction mesurée de la sédentarité. Aucune télémétrie distante ni transfert de données santé vers une régie n’est ajouté dans cette version.
