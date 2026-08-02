import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.dark);

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

final selectedDayProvider = StateProvider<DateTime>((ref) => _today());
final focusedDayProvider = StateProvider<DateTime>((ref) => _today());
