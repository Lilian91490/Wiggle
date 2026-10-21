import 'package:flutter/material.dart';

/// Palette et styles centralisés de Wiggle.
class WiggleTheme {
  // Couleurs de marque
  static const Color bg = Color(0xFF0B0B1A);
  static const Color bgSoft = Color(0xFF14142B);
  static const Color surface = Color(0xFF1C1C38);
  static const Color primary = Color(0xFFFF6B35); // orange punchy
  static const Color secondary = Color(0xFF06D6A0); // vert vif
  static const Color accent = Color(0xFF7B6CF6); // violet
  static const Color pink = Color(0xFFFF4D6D);

  static const Color textPrimary = Color(0xFFF5F5FA);
  static const Color textSecondary = Color(0xFF9A9AB8);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF7B6CF6), Color(0xFFFF6B35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0B0B1A), Color(0xFF14142B)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData get dark {
    final base = ThemeData.from(
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
      useMaterial3: true,
    );
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      textTheme: base.textTheme.apply(
        fontFamily: 'Poppins',
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
    );
  }

  // Styles de texte réutilisables
  static const TextStyle title = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    color: textSecondary,
    height: 1.4,
  );

  static List<BoxShadow> glow(Color c) => [
        BoxShadow(
          color: c.withValues(alpha: 0.35),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];
}
