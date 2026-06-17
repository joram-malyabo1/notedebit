// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'block/theme_bloc.dart';
import 'block/theme_state.dart';
import 'Views/LoginPage.dart'; // Assurez-vous que le chemin vers LoginPage est correct

void main() {
  runApp(
    BlocProvider<ThemeBloc>(
      create: (_) => ThemeBloc(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) {
        return MaterialApp(
          title: 'DGRNK App',
          debugShowCheckedModeBanner: false,
          theme: state.themeData, // Applique le thème configuré par le BLoC
          home: const LoginPhonePage(),
        );
      },
    );
  }
}