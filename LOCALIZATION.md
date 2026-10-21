# 🌍 Localización Multi-idioma - Wiggle

## Idiomas Soportados

La aplicación Wiggle ahora soporta los siguientes idiomas:

- 🇬🇧 **Inglés** (English) - `en`
- 🇪🇸 **Español** (Español) - `es`
- 🇫🇷 **Francés** (Français) - `fr`
- 🇩🇪 **Alemán** (Deutsch) - `de`
- 🇮🇹 **Italiano** (Italiano) - `it`
- 🇵🇹 **Portugués** (Português) - `pt`

## Estructura de Localización

```
lib/
├── l10n/
│   ├── app_en.arb    # English translations
│   ├── app_es.arb    # Spanish translations
│   ├── app_fr.arb    # French translations
│   ├── app_de.arb    # German translations
│   ├── app_it.arb    # Italian translations
│   └── app_pt.arb    # Portuguese translations
├── generated_localizations/
│   └── app_localizations.dart  # Generated automatically
├── services/
│   └── localization_helper.dart
└── main.dart
```

## Configuración

1. **pubspec.yaml**: Se ha añadido las dependencias:
   - `flutter_localizations` (SDK)
   - `intl: ^0.19.0`
   - `generate: true` en la sección flutter

2. **l10n.yaml**: Archivo de configuración para la generación de localizaciones

## Cómo Usar Localizaciones en tu Código

### Opción 1: Usando el extension helper (Recomendado)

```dart
import 'package:wiggle/services/localization_helper.dart';

class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Text(l10n.home);  // Muestra "Home", "Inicio", "Accueil", etc.
  }
}
```

### Opción 2: Usando AppLocalizations directamente

```dart
import 'package:wiggle/generated_localizations/app_localizations.dart';

class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(l10n.home);
  }
}
```

## Ejemplos de Strings Disponibles

Todos estos strings están disponibles en todos los idiomas:

```dart
context.l10n.appTitle           // "Wiggle"
context.l10n.home              // "Home", "Inicio", "Accueil", etc.
context.l10n.exercise          // "Exercise", "Ejercicio", "Exercice", etc.
context.l10n.stats             // "Statistics", "Estadísticas", "Statistiques", etc.
context.l10n.settings          // "Settings", "Configuración", "Paramètres", etc.
context.l10n.startExercise     // "Start Exercise", "Comenzar Ejercicio", etc.
context.l10n.skipExercise      // "Skip", "Saltar", "Passer", etc.
context.l10n.moveMore          // "Move more", "Muévete más", "Bougez plus", etc.
context.l10n.language          // "Language", "Idioma", "Langue", etc.
// ... y muchos más
```

## Agregar Nuevas Traducciones

### Paso 1: Agregar el string a app_en.arb

```json
{
  "myNewString": "My new translation"
}
```

### Paso 2: Agregar el mismo string a todos los otros archivos .arb

- app_es.arb: `"myNewString": "Mi nueva traducción"`
- app_fr.arb: `"myNewString": "Ma nouvelle traduction"`
- app_de.arb: `"myNewString": "Meine neue Übersetzung"`
- app_it.arb: `"myNewString": "La mia nuova traduzione"`
- app_pt.arb: `"myNewString": "Minha nova tradução"`

### Paso 3: Generar las clases de localización

```bash
flutter gen-l10n
```

O simplemente ejecuta:

```bash
flutter pub get
```

Esto generará automáticamente `lib/generated_localizations/app_localizations.dart`.

### Paso 4: Usar el nuevo string en tu código

```dart
final l10n = context.l10n;
Text(l10n.myNewString)
```

## Agregar un Nuevo Idioma

Para agregar un nuevo idioma (ej: Japonés):

1. **Crear archivo `app_ja.arb`** en `lib/l10n/`:
```json
{
  "appTitle": "ウィグル",
  "home": "ホーム",
  // ... traducir todos los strings
}
```

2. **Actualizar `main.dart`** en la lista de `supportedLocales`:
```dart
supportedLocales: const [
  Locale('en'),
  Locale('es'),
  Locale('fr'),
  Locale('de'),
  Locale('it'),
  Locale('pt'),
  Locale('ja'),  // Nuevo
],
```

3. **Generar las clases**:
```bash
flutter gen-l10n
```

## Cambiar el Idioma en Runtime

```dart
// Obtener el estado de WiggleApp
final appState = context.findAncestorStateOfType<_WiggleAppState>();

// Cambiar el idioma
appState?.setLocale(const Locale('es'));  // Cambiar a Español
appState?.setLocale(const Locale('en'));  // Cambiar a Inglés
```

## Notas Importantes

- Los archivos `.arb` son archivos JSON estándar
- Cada idioma debe tener exactamente los mismos keys
- Flutter genera automáticamente las clases cuando ejecutas `flutter pub get` o `flutter gen-l10n`
- El archivo template es `app_en.arb` (English)
- Las clases generadas se encuentran en `lib/generated_localizations/app_localizations.dart`

## Referencias

- [Flutter Internationalization](https://flutter.dev/docs/development/accessibility-and-localization/internationalization)
- [Application Resource Bundle (ARB) Format](https://github.com/google/app-resource-bundle/wiki/ApplicationResourceBundleSpecification)
- [Intl Package](https://pub.dev/packages/intl)
