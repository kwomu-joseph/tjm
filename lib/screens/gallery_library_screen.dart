import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/download_button.dart';

class GalleryLibraryScreen extends StatelessWidget {
  const GalleryLibraryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Image Gallery')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: lib.galleries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (c, i) {
          final g = lib.galleries[i];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(g.thumbnail,
                        width: 80, height: 80, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(g.name, style: Theme.of(c).textTheme.titleMedium),
                      Text('${g.imageCount} Photos'),
                      const SizedBox(height: 8),
                      DownloadButton(
                          id: g.id,
                          url: g.downloadUrl,
                          kind: 'gallery',
                          ext: 'zip',
                          openLabel: 'View Gallery',
                          onOpen: () =>
                              context.push('/gallery/view?id=${g.id}')),
                    ])),
              ]),
            ),
          );
        },
      ),
    );
  }
}
