import 'package:flutter/foundation.dart';
import '../models/audio_item.dart';
import '../models/pdf_item.dart';
import '../models/gallery_item.dart';
import '../services/sample_data.dart';

class LibraryProvider extends ChangeNotifier {
  List<AudioItem> audios = [];
  List<PdfItem> pdfs = [];
  List<GalleryItem> galleries = [];

  Future<void> load() async {
    audios = SampleData.audios;
    pdfs = SampleData.pdfs;
    galleries = SampleData.galleries;
    notifyListeners();
  }

  AudioItem audio(String id) => audios.firstWhere((a) => a.id == id);
  PdfItem pdf(String id) => pdfs.firstWhere((p) => p.id == id);
  GalleryItem gallery(String id) => galleries.firstWhere((g) => g.id == id);
}
