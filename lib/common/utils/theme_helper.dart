import 'package:flutter/material.dart';

abstract final class ThemeHelper {
  static Color getTextColor(final BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color getCardColor(final BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;
}
