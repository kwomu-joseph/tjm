import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/gradient_background.dart';
import '../widgets/home_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        imageAsset: 'assets/images/background.jpg',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const SizedBox(height: 30),
            Image.asset('assets/images/logos.png', width: 110),
            const SizedBox(height: 16),
            const Text('Arete TJM',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Welcome to the Arete Family, The Jesus Movement",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 32),
            HomeCard(
                icon: Icons.music_note,
                title: 'Audio Library',
                description: 'Sermons & teachings.',
                onTap: () => context.push('/audio')),
            const SizedBox(height: 16),
            HomeCard(
                icon: Icons.picture_as_pdf,
                title: 'Book Library',
                description: 'Christian literature',
                onTap: () => context.push('/pdf')),
            const SizedBox(height: 16),
            HomeCard(
                icon: Icons.photo_library,
                title: 'Image Gallery',
                description: 'Church media',
                onTap: () => context.push('/gallery')),
            const SizedBox(height: 24),
            TextButton.icon(
                onPressed: () => context.push('/downloads'),
                icon: const Icon(Icons.folder, color: Colors.white),
                label: const Text('Downloaded files',
                    style: TextStyle(color: Colors.white))),
          ]),
        ),
      ),
    );
  }
}
