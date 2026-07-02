import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/audio_library_screen.dart';
import '../screens/audio_player_screen.dart';
import '../screens/pdf_library_screen.dart';
import '../screens/pdf_viewer_screen.dart';
import '../screens/gallery_library_screen.dart';
import '../screens/gallery_viewer_screen.dart';
import '../screens/downloads_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/audio', builder: (_, __) => const AudioLibraryScreen()),
    GoRoute(
        path: '/audio/player',
        builder: (c, s) =>
            AudioPlayerScreen(itemId: s.uri.queryParameters['id']!)),
    GoRoute(path: '/pdf', builder: (_, __) => const PdfLibraryScreen()),
    GoRoute(
        path: '/pdf/view',
        builder: (c, s) =>
            PdfViewerScreen(itemId: s.uri.queryParameters['id']!)),
    GoRoute(path: '/gallery', builder: (_, __) => const GalleryLibraryScreen()),
    GoRoute(
        path: '/gallery/view',
        builder: (c, s) =>
            GalleryViewerScreen(itemId: s.uri.queryParameters['id']!)),
    GoRoute(path: '/downloads', builder: (_, __) => const DownloadsScreen()),
  ],
);
