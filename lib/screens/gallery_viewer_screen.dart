// Minimal viewer: lists images extracted from the downloaded zip into
// a folder of the same name. Extend with a real unzip step (e.g. `archive` pkg).
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import '../providers/downloads_provider.dart';

class GalleryViewerScreen extends StatelessWidget {
  final String itemId;
  const GalleryViewerScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final path = context.read<DownloadsProvider>().info(itemId).localPath;
    final dir = path != null ? Directory(path.replaceAll('.zip', '')) : null;
    final files = (dir != null && dir.existsSync())
        ? dir
            .listSync()
            .whereType<File>()
            .where((f) =>
                f.path.toLowerCase().endsWith('.jpg') ||
                f.path.toLowerCase().endsWith('.png'))
            .toList()
        : <File>[];

    if (files.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Gallery')),
        body: const Center(child: Text('No images extracted yet.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Gallery')),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 180, crossAxisSpacing: 8, mainAxisSpacing: 8),
        itemCount: files.length,
        itemBuilder: (c, i) => GestureDetector(
          onTap: () => Navigator.of(c).push(MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: Colors.black,
              body: PhotoViewGallery.builder(
                itemCount: files.length,
                pageController: PageController(initialPage: i),
                builder: (_, idx) => PhotoViewGalleryPageOptions(
                  imageProvider: FileImage(files[idx]),
                  minScale: PhotoViewComputedScale.contained,
                ),
              ),
            ),
          )),
          child: Hero(
              tag: files[i].path,
              child: Image.file(files[i], fit: BoxFit.cover)),
        ),
      ),
    );
  }
}
