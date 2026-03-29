import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/character_notifier.dart';
import '../widgets/character_grid_item.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/error_state.dart';
import '../widgets/loading_state.dart';

class CharacterListScreen extends ConsumerStatefulWidget {
  const CharacterListScreen({super.key});

  @override
  ConsumerState<CharacterListScreen> createState() => _CharacterListScreenState();
}

class _CharacterListScreenState extends ConsumerState<CharacterListScreen> {
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Requirement 2.1: Detect when user is near bottom to fetch next page
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(characterNotifierProvider.notifier).fetchNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final characterState = ref.watch(characterNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D0F), // Deep black background from UI
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Characters',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: characterState.when(
        data: (characters) {
          if (characters.isEmpty) {
            return const Center(child: Text("No characters found", style: TextStyle(color: Colors.white)));
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: GridView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, // 3 Columns like the inspiration image
                crossAxisSpacing: 12,
                mainAxisSpacing: 24,
                childAspectRatio: 0.65, // Adjust for image + name + status text
              ),
              itemCount: characters.length,
              itemBuilder: (context, index) {
                final character = characters[index];
                return CharacterGridItem(
                  character: character,
                  onTap: () {
                    // TODO: Navigate to Detail Screen
                  },
                );
              },
            ),
          );
        },
        loading: () => const LoadingView(),
        error: (err, stack) {
          print(err);
          return ErrorView(
            error: err.toString(),
            onRetry: () => ref.refresh(characterNotifierProvider),
          );
        }
      ),
      /*bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          // Logic for Favorites toggle can go here
        },
      ),*/
    );
  }
}