import 'package:flutter/material.dart';

import '../widgets/custom_bottom_nav.dart';
import 'character_list_screen.dart';
import 'favourite_screen.dart';
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CharacterListScreen(),
    const FavoritesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index < 2) { // The purple button is index 2, handles something else
            setState(() => _currentIndex = index);
          }
        },
      ),
    );
  }
}