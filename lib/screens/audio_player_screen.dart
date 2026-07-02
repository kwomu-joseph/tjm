import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../providers/downloads_provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String itemId;
  const AudioPlayerScreen({super.key, required this.itemId});
  @override
  State<AudioPlayerScreen> createState() => _S();
}

class _S extends State<AudioPlayerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final lib = context.read<LibraryProvider>();
      final d = context.read<DownloadsProvider>();
      final p = context.read<PlayerProvider>();
      final item = lib.audio(widget.itemId);
      final path = d.info(widget.itemId).localPath;
      if (path != null && (p.current?.id != item.id)) {
        await p.playItem(item, path);
      }
    });
  }

  String _fmt(Duration d) =>
      '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
      '${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerProvider>();
    final item = p.current;
    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 20),
          if (item != null)
            ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset('assets/images/logos.png',
                    width: 240, height: 240, fit: BoxFit.cover)),
          const SizedBox(height: 20),
          Text(item?.title ?? '',
              style: Theme.of(context).textTheme.headlineSmall),
          Text(item?.speaker ?? ''),
          const SizedBox(height: 20),
          StreamBuilder<Duration>(
            stream: p.player.positionStream,
            builder: (c, s) {
              final pos = s.data ?? Duration.zero;
              final total = p.player.duration ?? Duration.zero;
              return Column(children: [
                Slider(
                    value: pos.inMilliseconds
                        .toDouble()
                        .clamp(0, total.inMilliseconds.toDouble()),
                    max: total.inMilliseconds
                        .toDouble()
                        .clamp(1, double.infinity),
                    onChanged: (v) =>
                        p.player.seek(Duration(milliseconds: v.toInt()))),
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(pos)),
                      Text(_fmt(total)),
                    ]),
              ]);
            },
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(
                icon: const Icon(Icons.replay_10),
                onPressed: () => p.skip(const Duration(seconds: -10))),
            StreamBuilder<bool>(
              stream: p.player.playingStream,
              builder: (c, s) {
                final playing = s.data ?? false;
                return IconButton(
                    iconSize: 64,
                    icon:
                        Icon(playing ? Icons.pause_circle : Icons.play_circle),
                    onPressed: p.togglePlay);
              },
            ),
            IconButton(
                icon: const Icon(Icons.forward_10),
                onPressed: () => p.skip(const Duration(seconds: 10))),
          ]),
          const SizedBox(height: 12),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(
                icon: Icon(p.player.shuffleModeEnabled
                    ? Icons.shuffle_on
                    : Icons.shuffle),
                onPressed: () => p.setShuffle(!p.player.shuffleModeEnabled)),
            IconButton(
                icon: const Icon(Icons.repeat_one),
                onPressed: () => p.setRepeat(LoopMode.one)),
            IconButton(
                icon: const Icon(Icons.repeat),
                onPressed: () => p.setRepeat(LoopMode.all)),
            PopupMenuButton<int>(
                icon: const Icon(Icons.bedtime),
                onSelected: (m) => p.sleepIn(Duration(minutes: m)),
                itemBuilder: (_) => const [
                      PopupMenuItem(value: 15, child: Text('15 min')),
                      PopupMenuItem(value: 30, child: Text('30 min')),
                      PopupMenuItem(value: 60, child: Text('60 min')),
                    ]),
          ]),
        ]),
      ),
    );
  }
}
