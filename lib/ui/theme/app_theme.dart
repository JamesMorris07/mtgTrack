import 'package:flutter/material.dart';

/// Color palette ported from QBase's `style.css`.
class QColors {
  QColors._();

  static const Color accent = Color(0xFF50BBF0); // -q-accent-color
  static const Color accent2 = Color(0xFF76D760); // -q-accent-color-2
  static const Color accent3 = Color(0xFFFB9494); // -q-accent-color-3
  static const Color rejectClickBg = Color(0xFFCD4D4D); // -q-reject-click-bg
  static const Color rejectClickBorder = Color(0xFF780202); // -q-reject-click-border
  static const Color border = Color(0xFF111111); // -q-border-color
  static const Color toggledBorder = Colors.black; // -q-toggled-border-color
  static const Color text = Color(0xFF222222); // -q-text-color
  static const Color toolbarText = Color(0xFFDDDDDD); // -q-toolbar-text-color
  static const Color window = Color(0xFFD5D0C3); // -q-window-color
  static const Color toolbar = Color(0xFF391800); // -q-toolbar-color

  /// Mimics JavaFX CSS "derive(color, percent)"
  ///
  /// Positive [percent] (e.g. 0.20) lightens the color; negative [percent]
  /// (e.g. -0.35) darkens it
  static Color derive(Color color, double percent) {
    if (percent == 0) return color;
    final target = percent > 0 ? Colors.white : Colors.black;
    return Color.lerp(color, target, percent.abs().clamp(0.0, 1.0))!;
  }
}

class MtgTrackTheme {
  static ThemeData get qTheme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 27, 175, 249),
          primary: QColors.accent,
          secondary: QColors.accent2,
          tertiary: QColors.accent3,
          surface: QColors.window,
          outline: QColors.border,
          onSurface: QColors.text,
          error: QColors.rejectClickBg,
          brightness: Brightness.light,
        ),
      );
}