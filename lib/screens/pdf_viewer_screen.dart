import 'dart:async'; // Added for the auto-fade timer
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:provider/provider.dart';
import '../providers/downloads_provider.dart';

class PdfViewerScreen extends StatefulWidget {
  final String itemId;
  const PdfViewerScreen({super.key, required this.itemId});
  @override
  State<PdfViewerScreen> createState() => _S();
}

class _S extends State<PdfViewerScreen> {
  PdfControllerPinch? _ctrl;

  // Variables to manage the auto-fade sidebar behavior
  bool _showSidebar = false;
  Timer? _fadeTimer;

  @override
  void initState() {
    super.initState();
    final path =
        context.read<DownloadsProvider>().info(widget.itemId).localPath!;
    _ctrl = PdfControllerPinch(document: PdfDocument.openFile(path));

    // Listen to changes to handle auto-fading visibility
    _ctrl!.pageListenable.addListener(_onPageScroll);
  }

  void _onPageScroll() {
    if (!mounted) return;
    // Show the sidebar immediately when scrolling/turning pages
    if (!_showSidebar) {
      setState(() {
        _showSidebar = true;
      });
    }
    // Reset and restart the 2-second timer to fade it back out
    _fadeTimer?.cancel();
    _fadeTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showSidebar = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _ctrl!.pageListenable.removeListener(_onPageScroll);
    _fadeTimer?.cancel();
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Viewer')),
      body: _ctrl == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                // Your original viewer stays completely untouched
                PdfViewPinch(controller: _ctrl!),

                // Overlaid side-slider panel with auto-fade animation
                Positioned(
                  top: 40,
                  bottom: 40,
                  right: 8,
                  child: AnimatedOpacity(
                    opacity: _showSidebar ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _ctrl!.pageListenable,
                      builder: (context, currentPage, _) {
                        final totalPages = _ctrl!.pagesCount ?? 1;
                        final safePage = currentPage.clamp(1, totalPages);

                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 1. Tiny Floating Bubble Text Indicator
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$safePage / $totalPages',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // 2. The Slider Navigation Track
                            Container(
                              width: 36,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: RotatedBox(
                                quarterTurns: 1,
                                child: SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 3,
                                    activeTrackColor: Colors.white,
                                    inactiveTrackColor: Colors.white24,
                                    thumbColor: Colors.white,
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 7,
                                    ),
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 14,
                                    ),
                                  ),
                                  child: Slider(
                                    value: safePage.toDouble(),
                                    min: 1.0,
                                    max: totalPages.toDouble(),
                                    divisions:
                                        totalPages > 1 ? totalPages - 1 : 1,
                                    onChanged: (val) {
                                      // Kept interactive so user drag instantly triggers visibility updates
                                      _onPageScroll();
                                      _ctrl!.jumpToPage(val.toInt());
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
