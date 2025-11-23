import 'package:chatapp_flutter/data/locals/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart';

@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() {
    final prefs = ref.watch(localStorageServiceProvider);
    return prefs.getThemeMode();
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    ref.read(localStorageServiceProvider).saveThemeMode(mode);
  }

  void toggleTheme() {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    setThemeMode(newMode);
  }
}
