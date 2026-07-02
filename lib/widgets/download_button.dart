import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/download_status.dart';
import '../providers/downloads_provider.dart';

class DownloadButton extends StatelessWidget {
  final String id, url, kind, ext;
  final VoidCallback onOpen;
  final String openLabel;
  const DownloadButton({
    super.key,
    required this.id,
    required this.url,
    required this.kind,
    required this.ext,
    required this.onOpen,
    required this.openLabel,
  });

  @override
  Widget build(BuildContext context) {
    final d = context.watch<DownloadsProvider>();
    final info = d.info(id);
    switch (info.state) {
      case DownloadState.downloaded:
        return FilledButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.play_arrow),
            label: Text(openLabel));
      case DownloadState.downloading:
        return Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
              width: 80, child: LinearProgressIndicator(value: info.progress)),
          const SizedBox(width: 8),
          Text('${(info.progress * 100).toInt()}%'),
          IconButton(
              icon: const Icon(Icons.close), onPressed: () => d.cancel(id)),
        ]);
      case DownloadState.failed:
        return TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            onPressed: () => d.start(id: id, url: url, kind: kind, ext: ext));
      case DownloadState.notDownloaded:
        return FilledButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Download'),
            onPressed: () => d.start(id: id, url: url, kind: kind, ext: ext));
    }
  }
}
