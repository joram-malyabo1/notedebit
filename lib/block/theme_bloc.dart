// lib/block/theme_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  bool isDark = false;

  // Configuration du thème clair par défaut
  static final ThemeData _lightTheme = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF5F6F9),
    cardColor: Colors.white,
    dividerColor: Colors.black12,
  );

  // Configuration du thème sombre par défaut
  static final ThemeData _darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardColor: const Color(0xFF1E1E1E),
    dividerColor: Colors.white12,
  );

  ThemeBloc() : super(ThemeState(themeData: _lightTheme)) {
    on<ToggleThemeEvent>((event, emit) {
      isDark = !isDark;
      emit(ThemeState(themeData: isDark ? _darkTheme : _lightTheme));
    });
  }
}