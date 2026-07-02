import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:hive/hive.dart';
import '../models/audio_item.dart';

class PlayerProvider extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();
  final _settings = Hive.box('settings');
  AudioItem? current;

  Future<void> init() async {
    player.speedStream.listen((s) => _settings.put('speed', s));
    player.positionStream.listen((p) {
      if (current != null)
        _settings.put('pos_${current!.id}', p.inMilliseconds);
    });
    final savedSpeed = _settings.get('speed', defaultValue: 1.0) as double;
    await player.setSpeed(savedSpeed);
  }

  Future<void> playItem(AudioItem item, String localPath) async {
    current = item;
    await player.setAudioSource(AudioSource.file(
      localPath,
      tag: MediaItem(
        id: item.id,
        album: 'Arete TJM',
        title: item.title,
        artist: item.speaker,
      ),
    ));
    final saved = _settings.get('pos_${item.id}', defaultValue: 0) as int;
    if (saved > 0) await player.seek(Duration(milliseconds: saved));
    _settings.put('lastItem', item.id);
    await player.play();
    notifyListeners();
  }

  Future<void> togglePlay() async =>
      player.playing ? player.pause() : player.play();

  Future<void> skip(Duration d) async {
    final p = player.position + d;
    await player.seek(p < Duration.zero ? Duration.zero : p);
  }

  Future<void> setSpeed(double s) => player.setSpeed(s);
  Future<void> setShuffle(bool s) async {
    await player.setShuffleModeEnabled(s);
    _settings.put('shuffle', s);
  }

  Future<void> setRepeat(LoopMode m) async {
    await player.setLoopMode(m);
    _settings.put('repeat', m.index);
  }

  Timer? _sleepTimer;
  void sleepIn(Duration d) {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(d, () => player.pause());
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    player.dispose();
    super.dispose();
  }
}
