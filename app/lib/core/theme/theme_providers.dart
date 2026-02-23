import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_theme.dart';

class ThemeVariantNotifier extends Notifier<ThemeVariant> {
  @override
  ThemeVariant build() => ThemeVariant.pure;

  void setVariant(ThemeVariant value) => state = value;
}

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode value) => state = value;
}

final themeVariantProvider =
    NotifierProvider<ThemeVariantNotifier, ThemeVariant>(
  ThemeVariantNotifier.new,
);

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
