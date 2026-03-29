import 'package:flutter/material.dart';

import '../../features/characters/domain/entities/entities.dart';
import '../../features/characters/presentation/screens/character_details_screen.dart';
import '../../features/characters/presentation/screens/main_scaffold.dart';
import 'app_route.dart';


class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // The 'settings.arguments' is where we pass our Character object
    final args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const MainScaffold());

      case AppRoutes.detail:
      // Validation: Ensure we actually passed a Character object
        if (args is Character) {
          return MaterialPageRoute(
            builder: (_) => CharacterDetailScreen(character: args),
          );
        }
        return _errorRoute();

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return const Scaffold(
        body: Center(child: Text('Route not found!')),
      );
    });
  }
}