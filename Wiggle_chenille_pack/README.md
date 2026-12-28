# Wiggle — film chenille, 43 secondes

## Livrables
- Wiggle_chenille_43s_social.mp4 : TikTok / Instagram, voix « lien dans la bio ».
- Wiggle_chenille_43s_linkedin.mp4 : voix « lien dans la publication ».
- couverture.jpg : couverture verticale.
- sous_titres_social.srt et sous_titres_linkedin.srt : transcription de la voix.
- storyboard.jpg : les huit séquences du film.

Format : 1080 × 1920, 24 images/s, H.264 + AAC. Voix française synthétique locale (Microsoft Julie), bruitages synthétisés originaux, sans musique tierce. Montage en motion design : scènes illustrées, pas de tournage réel. Les interfaces et la sortie de la mascotte du téléphone sont des illustrations publicitaires.

## Éléments
Logo officiel fourni par le projet : assets/icon/logo.png. Quatre variantes d’animation créées avec l’outil intégré ImageGen à partir de ce logo, conservées dans chenille_states.png. Original inchangé. La chenille dort, se réveille, se contracte et fête la victoire. Sa transformation est expressive, sans promesse de transformation physiologique.

Prompt ImageGen : « Use case: identity-preserve. Create ONE production sprite sheet asset for animating this exact Wiggle caterpillar mascot in a short advertisement. Preserve recognizable lime-green segmented body, dark green outlines, two short antennae, huge friendly dark eyes, tiny feet and textured illustration style from reference. Remove ALL lettering, logo word, background, glow cloud and decorations. True transparent alpha background. Layout: 2 by 2 equal cells on a square canvas, generous transparent gutters, each full caterpillar entirely inside its cell, same scale and facing right. Top left: sleeping curled slightly, eyes closed. Top right: awake cheerful, antennae up. Bottom left: gently squeezed body with closed eyes demonstrating relaxed isometric movement, happy not strained. Bottom right: celebratory upright head, joyful eyes and open smile, body lifted slightly, no added arms or wings. Exactly four complete caterpillars, no text, no border, no ground plane, no shadows outside silhouettes. This is one animation sprite sheet, not a collage of scenes. Keep brand identity closely matching input. »

## Publication
Le CTA demande de télécharger Wiggle : utiliser ces exports lorsque l’application est effectivement disponible, et ajouter le lien réel dans la bio ou la publication. Aucun badge App Store n’a été ajouté. Vérifier les superpositions de boutons et la couverture dans l’aperçu de chaque réseau.

Légende proposée :
« Ton agenda prévoit des réunions. Prévoit-il une pause pour toi ? 🐛 Avec Wiggle, fais une place au mouvement : des pauses discrètes, des défis et des petites victoires. Découvre l’app : [lien réel]. #Wiggle #VieDeBureau #PauseActive #Télétravail »

## Santé et limites
Le texte décrit une association entre sédentarité et risques, sans assimiler le fait de rester assis au tabagisme et sans chiffre de vieillissement inventé. Les exercices sont des démonstrations abrégées, pas des séances complètes validées. Les mouvements assis ne sont pas présentés comme un substitut à la marche.
Source : https://www.who.int/news-room/fact-sheets/detail/physical-activity/

## Réédition
scenes.json contient la narration et les titres ; create_voice.ps1 synthétise les segments audio ; render_chenille.py réalise le montage et les exports. L’encodeur FFmpeg est dans tools/video_deps. Les fichiers intermédiaires restent disponibles pour les ajustements.
