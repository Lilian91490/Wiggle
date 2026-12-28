# Wiggle — Bureau / Maison, version dynamique

Deux exports de 40 secondes en 1080 × 1920, 24 i/s, H.264 + AAC :
- `Wiggle_bureau_maison_40s_social.mp4` : TikTok et Reels, voix « lien dans la bio ».
- `Wiggle_bureau_maison_40s_linkedin.mp4` : voix « lien dans la publication ».

## Contenu
Chenille officielle du projet, avec les variantes déjà produites pour le film précédent. Univers violet bureau et vert maison, exercices illustrés, alternance rapide, zooms courts, cartes de catalogue, progression et CTA. Les démonstrations sont abrégées ; les XP correspondent à une séance complète. La revendication est « plus de 50 exercices », car 54 sont présents dans le projet, et non « des centaines ».

Voix française synthétique locale (Microsoft Julie). Percussions et effets synthétiques originaux, sans musique tierce. Les sous-titres principaux sont incrustés ; les fichiers SRT permettent de remplacer ou importer la transcription. Les interfaces sont illustrées, pas des captures de l’app.

## Publication
Ajouter le vrai lien de téléchargement dans la bio ou la publication et utiliser ce CTA lorsque l’app est effectivement disponible. Vérifier le cadrage et les surimpressions dans l’aperçu de chaque réseau. Aucun contenu n’a été publié automatiquement.

Légende :
« Au bureau, incognito. À la maison, en mouvement. 🐛 Plus de 50 exercices pour varier tes pauses, des défis et des petites victoires à collectionner. Découvre Wiggle : [lien réel]. #Wiggle #PauseActive #VieDeBureau #Télétravail »

## Sources modifiables
`scenes.json` : narration et titres.
`render_video.py` : montage, animation, synthèse des effets et export.
`create_voice.ps1` : génération de la voix française.
`couverture.jpg` et `storyboard.jpg` : couverture et aperçu des neuf séquences.

Les éléments d’identité proviennent de `assets/icon/logo.png` et `marketing/chenille_video/chenille_states.png` ; l’original n’a pas été modifié.
