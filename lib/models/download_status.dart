enum DownloadState { notDownloaded, downloading, failed, downloaded }

class DownloadInfo {
  final DownloadState state;
  final double progress; // 0..1
  final String? localPath;
  final int? bytes;
  final DateTime? completedAt;
  const DownloadInfo({
    this.state = DownloadState.notDownloaded,
    this.progress = 0,
    this.localPath,
    this.bytes,
    this.completedAt,
  });

  DownloadInfo copyWith({
    DownloadState? state,
    double? progress,
    String? localPath,
    int? bytes,
    DateTime? completedAt,
  }) =>
      DownloadInfo(
        state: state ?? this.state,
        progress: progress ?? this.progress,
        localPath: localPath ?? this.localPath,
        bytes: bytes ?? this.bytes,
        completedAt: completedAt ?? this.completedAt,
      );
}
