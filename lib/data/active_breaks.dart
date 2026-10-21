import '../models/exercise.dart';

// Durées proposées, pas une prescription universelle.
const kActiveBreaks = <Exercise>[
  Exercise(
    id: "walk_break",
    name: "Marche dans le couloir",
    englishName: "Corridor walk",
    emoji: "🚶",
    instruction:
        "Marche à une allure confortable pendant deux minutes, téléphone rangé. Tu dois pouvoir parler facilement.",
    englishInstruction:
        "Walk comfortably for two minutes with your phone put away. You should be able to talk easily.",
    benefit:
        "Interrompt la position assise et mobilise les jambes. Des pauses répétées de marche ont réduit la réponse glycémique après repas dans des essais à court terme.",
    englishBenefit:
        "Breaks up sitting and uses the leg muscles. Repeated walking breaks reduced post-meal glucose responses in short-term trials.",
    source:
        "Dunstan 2012 · 19 adultes en surpoids / adults with overweight · 2 min / 20 min\nhttps://pubmed.ncbi.nlm.nih.gov/22374636/",
    durationSeconds: 120,
    discreet: false,
    breaksSitting: true,
    evidence: ExerciseEvidence.studied,
    category: ExerciseCategory.energie,
  ),
  Exercise(
    id: "calf_break",
    name: "Élévations de talons",
    englishName: "Standing calf raises",
    emoji: "🦶",
    instruction:
        "Avec un appui stable, monte lentement les talons puis redescends. Alterne petites séries et repos, sans bloquer la respiration.",
    englishInstruction:
        "Hold a stable support. Slowly raise and lower your heels. Alternate short sets and rest; keep breathing.",
    benefit:
        "Sollicite les mollets. Mouvement inclus dans un circuit étudié ; le bénéfice métabolique de cette minute seule n’est pas établi.",
    englishBenefit:
        "Works the calf muscles. Included in a studied circuit; the metabolic benefit of this minute alone is not established.",
    source:
        "Dempsey 2016 · 24 adultes avec diabète de type 2 / adults with type 2 diabetes\nhttps://pubmed.ncbi.nlm.nih.gov/27208318/",
    durationSeconds: 60,
    discreet: true,
    breaksSitting: true,
    evidence: ExerciseEvidence.circuit,
    category: ExerciseCategory.discret,
  ),
  Exercise(
    id: "glute_break",
    name: "Contractions des fessiers",
    englishName: "Gentle glute contractions",
    emoji: "🪑",
    instruction:
        "Assis, contracte doucement les fessiers trois secondes, puis relâche trois secondes. Respire normalement.",
    englishInstruction:
        "While seated, gently squeeze your glutes for three seconds, then relax for three seconds. Breathe normally.",
    benefit:
        "Activation musculaire discrète. Cette variante assise ne garantit pas une rupture de sédentarité ; effet métabolique isolé non démontré.",
    englishBenefit:
        "Discreet muscle activation. This seated version does not necessarily interrupt sedentary behaviour; isolated metabolic effects are unproven.",
    source:
        "Adaptation du circuit / Adapted from Dempsey 2016\nhttps://pubmed.ncbi.nlm.nih.gov/27208318/",
    durationSeconds: 60,
    discreet: true,
    breaksSitting: false,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.discret,
  ),
  Exercise(
    id: "ankle_break",
    name: "Mobilité des chevilles",
    englishName: "Ankle mobility",
    emoji: "🦶",
    instruction:
        "Assis, pieds au sol, lève alternativement les talons puis les pointes. Reste dans une amplitude confortable.",
    englishInstruction:
        "Sit with feet on the floor. Alternate lifting your heels and toes within a comfortable range.",
    benefit:
        "Mobilise les chevilles et varie les appuis. Mouvement de confort, sans preuve spécifique d’un effet métabolique.",
    englishBenefit:
        "Moves the ankles and varies foot contact. A comfort movement without specific evidence of metabolic effects.",
    source:
        "OMS / WHO 2020 : cadre général, pas de validation de ce geste / general guidance, not validation of this movement\nhttps://www.who.int/publications/i/item/9789240015128",
    durationSeconds: 60,
    discreet: true,
    breaksSitting: false,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.discret,
  ),
  Exercise(
    id: "shoulder_break",
    name: "Mobilité des épaules",
    englishName: "Shoulder mobility",
    emoji: "🔄",
    instruction:
        "Monte légèrement les épaules, relâche, puis rapproche doucement les omoplates. Ne force pas et ne cambre pas.",
    englishInstruction:
        "Gently lift and relax your shoulders, then bring your shoulder blades together. Do not strain or arch your back.",
    benefit:
        "Mobilise la ceinture scapulaire et varie la position. Ne remplace pas une pause de marche et ne corrige pas une posture à elle seule.",
    englishBenefit:
        "Moves the shoulder girdle and varies position. Does not replace walking or correct posture on its own.",
    source:
        "OMS / WHO 2020 : cadre général / general guidance\nhttps://www.who.int/publications/i/item/9789240015128",
    durationSeconds: 60,
    discreet: true,
    breaksSitting: false,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.discret,
  ),
  Exercise(
    id: "twist_break",
    name: "Rotation douce du buste",
    englishName: "Gentle trunk rotation",
    emoji: "🌀",
    instruction:
        "Assis, pieds au sol, tourne doucement le buste à droite puis à gauche. Ne tire pas sur le dossier.",
    englishInstruction:
        "Sit with feet on the floor. Gently turn your trunk right and left without pulling on the chair.",
    benefit:
        "Mobilité du tronc dans une amplitude confortable. Bénéfice de confort proposé, sans effet métabolique démontré.",
    englishBenefit:
        "Comfortable trunk mobility. Intended for comfort, without proven metabolic effects.",
    source:
        "OMS / WHO 2020 : cadre général / general guidance\nhttps://www.who.int/publications/i/item/9789240015128",
    durationSeconds: 60,
    discreet: true,
    breaksSitting: false,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.discret,
  ),
  Exercise(
    id: "squat_break",
    name: "Demi-squats avec appui",
    englishName: "Supported half squats",
    emoji: "🦵",
    instruction:
        "Tiens un support stable, recule un peu les hanches et fléchis légèrement les genoux. Redresse-toi lentement. Fais des pauses si nécessaire.",
    englishInstruction:
        "Hold a stable support. Move your hips back and bend your knees slightly. Stand up slowly; rest as needed.",
    benefit:
        "Sollicite cuisses et fessiers. Élément du circuit Dempsey, sans validation séparée de cette dose.",
    englishBenefit:
        "Works thighs and glutes. Part of the Dempsey circuit; this dose has not been validated separately.",
    source: "Dempsey 2016\nhttps://pubmed.ncbi.nlm.nih.gov/27208318/",
    durationSeconds: 60,
    discreet: false,
    breaksSitting: true,
    evidence: ExerciseEvidence.circuit,
    category: ExerciseCategory.energie,
  ),
  Exercise(
    id: "knee_break",
    name: "Montées de genoux douces",
    englishName: "Gentle knee raises",
    emoji: "🚶",
    instruction:
        "Debout, avec un appui si nécessaire, lève alternativement les genoux à faible hauteur. Sans courir ni sauter.",
    englishInstruction:
        "Stand with support if needed. Alternate low knee raises without running or jumping.",
    benefit:
        "Mobilise les membres inférieurs. Élément d’un circuit étudié, sans preuve d’un effet isolé identique.",
    englishBenefit:
        "Moves the lower limbs. Part of a studied circuit, without proof of an equivalent isolated effect.",
    source: "Dempsey 2016\nhttps://pubmed.ncbi.nlm.nih.gov/27208318/",
    durationSeconds: 60,
    discreet: false,
    breaksSitting: true,
    evidence: ExerciseEvidence.circuit,
    category: ExerciseCategory.energie,
  ),
  Exercise(
    id: "march_break",
    name: "Marche sur place",
    englishName: "March in place",
    emoji: "👟",
    instruction:
        "Fais de petits pas réguliers sur place, bras détendus. Garde un appui à proximité et une allure facile.",
    englishInstruction:
        "Take small regular steps in place with relaxed arms. Keep support nearby and an easy pace.",
    benefit:
        "Alternative pratique pour mobiliser les jambes dans peu d’espace. Extrapolation de la marche ; cette variante n’a pas été testée dans l’essai cité.",
    englishBenefit:
        "A practical way to move in a small space. Extrapolated from walking; this variant was not tested in the cited trial.",
    source:
        "Adaptation de la marche / Walking adaptation · Dunstan 2012\nhttps://pubmed.ncbi.nlm.nih.gov/22374636/",
    durationSeconds: 120,
    discreet: false,
    breaksSitting: true,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.energie,
  ),
  Exercise(
    id: "stairs_break",
    name: "Escaliers tranquilles",
    englishName: "Easy stairs",
    emoji: "🪜",
    instruction:
        "Monte tranquillement en tenant la rampe. Ne cours pas. Choisis la marche à plat si tes articulations ou ton équilibre le nécessitent.",
    englishInstruction:
        "Climb slowly while holding the handrail. Do not run. Choose level walking if needed for your joints or balance.",
    benefit:
        "Sollicite les jambes et augmente l’effort cardiovasculaire. Option plus exigeante, sans validation spécifique de cette dose comme pause antisédentarité.",
    englishBenefit:
        "Works the legs and increases cardiovascular effort. A more demanding option; this dose is not specifically validated as a sedentary break.",
    source:
        "OMS / WHO 2020 : cadre général / general guidance\nhttps://www.who.int/publications/i/item/9789240015128",
    durationSeconds: 120,
    discreet: false,
    breaksSitting: true,
    evidence: ExerciseEvidence.comfort,
    category: ExerciseCategory.energie,
  ),
];
