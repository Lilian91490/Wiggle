# Intégration publicitaire

## État livré

L’ancien service interstitiel inutilisé est remplacé par un service AdMob récompensé, relié à la page Progression. L’utilisateur choisit explicitement une offre de décor Jardin puis confirme. Le bonus est accordé uniquement par `onUserEarnedReward`, une seule fois, jamais par simple fermeture. Il est local et non transférable. Le SDK ne reçoit ni l’historique des pauses ni les limitations physiques.

Une alternative gratuite existe (trois jours actifs dans la semaine). Tous les exercices, leurs consignes, la série et les statistiques sont accessibles sans annonce. Une erreur réseau/consentement ou une fermeture sans récompense ne bloque pas le parcours d’exercice. Le chargement d’annonce expire après vingt secondes ; une annonce reçue trop tard est détruite. L’affichage est annulé si l’utilisateur a quitté l’écran pendant le chargement.

Le décor est un déblocage unique : il ne crée pas une boucle de visionnage répétitif. Les bannières et interstitiels ne sont pas activés.

## Emplacements et formats

| Format | Décision | Emplacement / règle |
|---|---|---|
| Rewarded | Implémenté | Progression → décor facultatif → consentement explicite. Jamais pendant le minuteur. |
| Banner adaptative | Phase ultérieure | Bibliothèque ou historique, emplacement réservé éloigné des boutons. Ne pas déplacer le contenu lors du chargement. |
| Interstitiel | Désactivé | Envisager seulement après preuve d’acceptabilité, à une transition naturelle depuis un bilan ; maximum un par jour. Jamais au lancement, avant une pause ou à chaque exercice. |

Pour d’autres récompenses : une routine facultative peut être proposée, mais les exercices essentiels et adaptés restent libres. Un streak shield doit avoir une voie gratuite et conserver la distinction entre jour actif et jour protégé. Ne jamais attribuer des minutes actives pour une annonce.

## Choix de fournisseur

AdMob est retenu car `google_mobile_ads` était déjà présent dans le projet. Pas d’ajout de plusieurs SDK sans besoin mesuré. AppLovin MAX est une alternative de médiation à comparer plus tard. Unity Ads peut être ajouté comme source d’enchères via AdMob, MAX ou LevelPlay. Unity Ads est un réseau, LevelPlay une plateforme de médiation : leurs rôles diffèrent. Aucun revenu supérieur n’est garanti par le choix d’une régie.

## Configuration avant annonces réelles

1. Créer/enregistrer les applications Android et iOS dans AdMob et une unité rewarded par plateforme.
2. Remplacer les identifiants **d’application** de test dans AndroidManifest.xml et Info.plist. Les identifiants d’application contiennent `~`, ceux d’unité `/`.
3. Configurer les messages UMP dans AdMob pour les territoires visés. Le service actualise le consentement avant chaque demande volontaire, vérifie `canRequestAds`, puis initialise le SDK. Un lien vers les options de confidentialité est affiché quand requis, y compris après réouverture de la page. Une annonce non personnalisée ne dispense pas du consentement applicable.
4. Activer explicitement la production lors du build :

```powershell
flutter build appbundle --release --dart-define=ADS_ENABLED=true --dart-define=ADMOB_REWARDED_ANDROID=VOTRE_ID_UNITE
# Sur macOS pour iOS :
flutter build ipa --release --dart-define=ADS_ENABLED=true --dart-define=ADMOB_REWARDED_IOS=VOTRE_ID_UNITE
```

Sans activation et identifiant d’unité, aucune offre publicitaire n’apparaît en release. Les builds debug utilisent exclusivement les identifiants de test officiels Google. Aucun compte AdMob n’a été créé ni modifié par ce travail.

5. Vérifier les déclarations de confidentialité des stores, `app-ads.txt`, les consentements requis et les comportements de tous les SDK intégrés. Pas de ciblage santé. Une demande ATT n’est pas implémentée : ne pas introduire du tracking avant d’avoir établi et implémenté le parcours requis.
6. Configurer les catégories/créations à exclure, le traitement des annonces inappropriées et le mécanisme de signalement exigé sur iOS. Le signalement in-app reste à implémenter avant diffusion publicitaire iOS.
7. Tester sur Android et iOS réels avec annonces de test : première visite, refus, retrait du consentement, absence de réseau, fermeture anticipée, récompense, destruction/reprise de l’application, sortie pendant le chargement et échec d’affichage. La compilation/tests Flutter ne remplacent pas ces vérifications natives.

## Robustesse et limites

La récompense locale cosmétique est idempotente mais n’est pas protégée par une vérification serveur. Pour une économie de valeur ou multiappareil : ajouter SSV, vérifier signature et transaction, enregistrer les transactions traitées et réconcilier les callbacks. Aucun serveur n’est ajouté dans ce MVP.

Le widget lit le statut UMP au chargement. Les changements de consentement sont accessibles depuis Progression. Le contenu et les erreurs publicitaires ne doivent jamais masquer une séance.

## Déploiement et indicateurs

Comparer un groupe sans publicité et un groupe rewarded volontaire, puis seulement tester la bannière. Mesurer taux de remplissage, eCPM, revenu par utilisateur actif, erreurs et temps de chargement ; observer simultanément la réalisation des pauses, J7/J30 et les retours utilisateurs. Revenu estimé = somme des impressions servies par format × eCPM / 1000. Aucun eCPM n’est supposé ici.

## Documentation vérifiée

- Rewarded Flutter : https://developers.google.com/admob/flutter/rewarded
- UMP Flutter : https://developers.google.com/admob/flutter/privacy
- Politique des récompenses : https://support.google.com/admob/answer/7313578
- Interstitiels : https://support.google.com/admob/answer/6201362
- SSV : https://developers.google.com/admob/android/ssv
- AppLovin MAX : https://developers.applovin.com/en/max/getting-started/
- Unity Ads en médiation : https://docs.unity.com/en-us/grow/ads/mediation/unity-ads-in-mediation
- Apple : https://developer.apple.com/app-store/review/guidelines/
