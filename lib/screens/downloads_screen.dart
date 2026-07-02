import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/downloads_provider.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});
  @override
  State<DownloadsScreen> createState() => _S();
}

class _S extends State<DownloadsScreen> {
  String _sort = 'date';

  @override
  Widget build(BuildContext context) {
    final d = context.watch<DownloadsProvider>();
    final items = d.allDownloaded();
    items.sort((a, b) {
      switch (_sort) {
        case 'name':
          return a.key.compareTo(b.key);
        case 'size':
          return (b.value.bytes ?? 0).compareTo(a.value.bytes ?? 0);
        default:
          return (b.value.completedAt ?? DateTime(0))
              .compareTo(a.value.completedAt ?? DateTime(0));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          PopupMenuButton<String>(
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => const [
                    PopupMenuItem(value: 'name', child: Text('Sort by name')),
                    PopupMenuItem(value: 'size', child: Text('Sort by size')),
                    PopupMenuItem(value: 'date', child: Text('Sort by date')),
                  ]),
          IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                            title: const Text('Delete all downloads?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(c, false),
                                  child: const Text('Cancel')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(c, true),
                                  child: const Text('Delete')),
                            ]));
                if (ok == true) {
                  for (final e in [...items]) {
                    await d.delete(e.key);
                  }
                }
              }),
        ],
      ),
      body: items.isEmpty
          ? const Center(child: Text('No downloads yet.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (c, i) {
                final e = items[i];
                final mb =
                    ((e.value.bytes ?? 0) / (1024 * 1024)).toStringAsFixed(1);
                return ListTile(
                  leading: const Icon(Icons.insert_drive_file),
                  title: Text(e.key),
                  subtitle: Text('$mb MB'),
                  trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => d.delete(e.key)),
                );
              }),
    );
  }
}
