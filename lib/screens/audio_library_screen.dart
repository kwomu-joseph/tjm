import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/download_button.dart';

class AudioLibraryScreen extends StatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  State<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends State<AudioLibraryScreen> {
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();

    // Filter audio tracks based on title or speaker matching the search query
    final filteredAudios = lib.audios.where((a) {
      final query = _searchQuery.toLowerCase();
      final matchesTitle = a.title.toLowerCase().contains(query);
      final matchesSpeaker = a.speaker.toLowerCase().contains(query);
      return matchesTitle || matchesSpeaker;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search title or speaker...',
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              )
            : const Text('Audio Library'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: filteredAudios.isEmpty
          ? const Center(
              child: Text(
                'No audio files found matching your search.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filteredAudios.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (c, i) {
                // Pulls data from the dynamically filtered collection
                final a = filteredAudios[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset('assets/images/logos.png',
                              width: 44, height: 44, fit: BoxFit.cover)),
                      const SizedBox(width: 11),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(a.title,
                                style: Theme.of(c).textTheme.titleMedium),
                            Text('Speaker: ${a.speaker}'),
                            const SizedBox(height: 5),
                            DownloadButton(
                                id: a.id,
                                url: a.downloadUrl,
                                kind: 'audio',
                                ext: 'mp3',
                                openLabel: 'Play',
                                onOpen: () =>
                                    context.push('/audio/player?id=${a.id}')),
                          ])),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}
