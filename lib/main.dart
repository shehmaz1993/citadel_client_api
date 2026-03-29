import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_route.dart';
import 'core/router/route_generator.dart';
import 'features/characters/presentation/screens/character_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope( // Required for Riverpod
      child: RickAndMortyApp(),
    ),
  );
}

class RickAndMortyApp extends StatelessWidget {
  const RickAndMortyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rick & Morty Citadel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        // Match the background from your inspiration image
        scaffoldBackgroundColor: const Color(0xFF0B0D0F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // The purple button color
          brightness: Brightness.dark,
          surface: const Color(0xFF1A1D21), // The dark tile color
        ),
        // Customizing the AppBar to be transparent like the UI
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0D0F),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      initialRoute: AppRoutes.home,
      // 2. Connect the generator
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}