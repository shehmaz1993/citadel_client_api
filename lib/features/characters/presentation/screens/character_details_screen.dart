import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/entities.dart';
import '../providers/character_notifier.dart';
import '../widgets/info_tile.dart';

class CharacterDetailScreen extends ConsumerWidget {
  final Character character;

  const CharacterDetailScreen({super.key, required this.character});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the notifier to react to changes (Favorite/Edit/Reset)
    final characterState = ref.watch(characterNotifierProvider);

    // 2. Extract the latest version of THIS character from the stream
    final latestCharacter = characterState.maybeWhen(
      data: (list) => list.firstWhere(
            (c) => c.id == character.id,
        orElse: () => character,
      ),
      orElse: () => character,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF0B0D0F),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              latestCharacter.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: latestCharacter.isFavorite ? Colors.red : Colors.white,
            ),
            onPressed: () => ref
                .read(characterNotifierProvider.notifier)
                .toggleFavorite(latestCharacter.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Image for smooth transition from the Grid
            Hero(
              tag: 'avatar_${latestCharacter.id}',
              child: CachedNetworkImage(
                imageUrl: latestCharacter.imageUrl,
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.45,
                fit: BoxFit.cover,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    latestCharacter.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    latestCharacter.status.toUpperCase(),
                    style: TextStyle(
                      color: latestCharacter.status == 'Alive'
                          ? Colors.green
                          : Colors.red,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Character Information Grid
                  InfoTile(label: 'SPECIES', value: latestCharacter.species, icon: Icons.fingerprint,),
                  InfoTile(label: 'GENDER', value: latestCharacter.gender, icon: Icons.face_retouching_natural,),
                  InfoTile(label: 'TYPE', value: latestCharacter.type.isEmpty ? 'Unknown' : latestCharacter.type, icon: Icons.type_specimen,),
                  InfoTile(label: 'ORIGIN', value: latestCharacter.originName, icon: Icons.public,),
                  InfoTile(label: 'LOCATION', value: latestCharacter.locationName, icon: Icons.location_on_outlined,),

                  const SizedBox(height: 40),

                  // PRIMARY ACTION: EDIT
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _showEditBottomSheet(context, ref, latestCharacter),
                      child: const Text(
                        'EDIT CHARACTER',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),

                  // SECONDARY ACTION: RESET (Requirement 6)
                  if (latestCharacter.isLocalEdit)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: TextButton.icon(
                        onPressed: () => _showResetDialog(context, ref, latestCharacter.id),
                        icon: const Icon(Icons.restore, color: Colors.redAccent, size: 18),
                        label: const Text(
                          'RESET TO ORIGINAL DATA',
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIC: EDIT BOTTOM SHEET ---
  void _showEditBottomSheet(BuildContext context, WidgetRef ref, Character character) {
    final nameCtrl = TextEditingController(text: character.name);
    final speciesCtrl = TextEditingController(text: character.species);
    final typeCtrl = TextEditingController(text: character.type);
    final originCtrl = TextEditingController(text: character.originName);
    final locationCtrl = TextEditingController(text: character.locationName);
    String selectedStatus = character.status;
    String selectedGender = character.gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1D21),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder( // Needed for dropdown updates
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24, right: 24, top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Edit Character',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                _buildTextField(nameCtrl, 'Name'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown(
                        'Status',
                        selectedStatus,
                        ['Alive', 'Dead', 'Unknown'],
                            (val) => setModalState(() => selectedStatus = val!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDropdown(
                        'Gender',
                        selectedGender,
                        ['Male', 'Female', 'Genderless', 'Unknown'],
                            (val) => setModalState(() => selectedGender = val!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTextField(speciesCtrl, 'Species'),
                const SizedBox(height: 16),
                _buildTextField(typeCtrl, 'Type'),
                const SizedBox(height: 16),
                _buildTextField(originCtrl, 'Origin'),
                const SizedBox(height: 16),
                _buildTextField(locationCtrl, 'Location'),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
                    onPressed: () async {
                      final updated = character.copyWith(
                        name: nameCtrl.text.trim(),
                        status: selectedStatus,
                        species: speciesCtrl.text.trim(),
                        type: typeCtrl.text.trim(),
                        gender: selectedGender,
                        originName: originCtrl.text.trim(),
                        locationName: locationCtrl.text.trim(),
                      );

                      await ref.read(characterNotifierProvider.notifier).updateCharacter(updated);
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- LOGIC: RESET DIALOG ---
  void _showResetDialog(BuildContext context, WidgetRef ref, int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D21),
        title: const Text('Reset Character?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will remove all your local edits and restore data from the API.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              ref.read(characterNotifierProvider.notifier).resetCharacter(id);
              Navigator.pop(context);
            },
            child: const Text('RESET', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  // --- UI HELPERS ---
  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF6366F1))),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: items.contains(value) ? value : items.last,
      dropdownColor: const Color(0xFF1A1D21),
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
      ),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      onChanged: onChanged,
    );
  }
}