import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/download_button.dart';

class PdfLibraryScreen extends StatefulWidget {
  const PdfLibraryScreen({super.key});

  @override
  State<PdfLibraryScreen> createState() => _PdfLibraryScreenState();
}

class _PdfLibraryScreenState extends State<PdfLibraryScreen> {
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

    // Filter books based on title or description matching the search query
    final filteredPdfs = lib.pdfs.where((p) {
      final query = _searchQuery.toLowerCase();
      final matchesTitle = p.title.toLowerCase().contains(query);
      final matchesDescription = p.description.toLowerCase().contains(query);
      return matchesTitle || matchesDescription;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: const InputDecoration(
                  hintText: 'Search title or description...',
                  hintStyle: TextStyle(color: Colors.white60),
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              )
            : const Text('PDF Library'),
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
      body: filteredPdfs.isEmpty
          ? const Center(
              child: Text(
                'No PDFs found matching your search.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filteredPdfs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (c, i) {
                // Now pulls data from the dynamically filtered collection
                final p = filteredPdfs[i];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: const Icon(Icons.picture_as_pdf, size: 40),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.title,
                                style: const TextStyle(fontSize: 17),
                              ),
                              Text(
                                p.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color.fromARGB(115, 255, 255, 255),
                                ),
                              ),
                              DownloadButton(
                                id: p.id,
                                url: p.downloadUrl,
                                kind: 'pdf',
                                ext: 'pdf',
                                openLabel: 'Open PDF',
                                onOpen: () =>
                                    context.push('/pdf/view?id=${p.id}'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
