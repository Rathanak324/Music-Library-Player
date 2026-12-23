import 'package:flutter/material.dart';
import '../../service/music_library.dart';
class PlaylistNamingScreen extends StatefulWidget {
  const PlaylistNamingScreen({
    super.key,
    required this.musicLibraryService,
  });
  final MusicLibraryService musicLibraryService;
  @override
  State<PlaylistNamingScreen> createState() => _PlaylistNamingScreenState();
}
class _PlaylistNamingScreenState extends State<PlaylistNamingScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _create() {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Please enter a playlist name');
      return;
    }
    widget.musicLibraryService.addPlaylist(
      playlistName: name,
      description: description.isEmpty ? null : description,
    );
    Navigator.pop(context);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Playlist'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'Playlist name',
                errorText: _errorText,
              ),
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _create,
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}