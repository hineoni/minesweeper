import 'package:flutter/material.dart';

class BoardPalette {
  const BoardPalette({
    required this.closedStartColor,
    required this.closedEndColor,
    required this.openColor,
    required this.borderColor,
    required this.textColor,
    required this.flagColor,
    required this.mineColor,
  });

  final Color closedStartColor;
  final Color closedEndColor;
  final Color openColor;
  final Color borderColor;
  final Color textColor;
  final Color flagColor;
  final Color mineColor;

  String get key {
    return [
      closedStartColor.toARGB32(),
      closedEndColor.toARGB32(),
      openColor.toARGB32(),
      borderColor.toARGB32(),
      textColor.toARGB32(),
      flagColor.toARGB32(),
      mineColor.toARGB32(),
    ].join(':');
  }

  static BoardPalette fromColorScheme(ColorScheme colors) {
    return BoardPalette(
      closedStartColor: colors.primary,
      closedEndColor: colors.secondary,
      openColor: colors.surfaceContainerHighest,
      borderColor: colors.outline,
      textColor: colors.onSurface,
      flagColor: colors.tertiary,
      mineColor: colors.error,
    );
  }
}
