import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('downloads'); // metadata per item id
  await Hive.openBox('settings'); // player prefs, last item, etc.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.aretetjm.audio.channel',
    androidNotificationChannelName: 'Arete TJM Audio',
    androidNotificationOngoing: true,
  );
  runApp(const AreteApp());
}
