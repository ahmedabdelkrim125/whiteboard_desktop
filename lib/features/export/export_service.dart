import 'dart:io';
import 'dart:ui' as ui;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportService {
  static final ExportService _instance = ExportService._();
  factory ExportService() => _instance;
  ExportService._();

  /// Export canvas as PNG
  Future<String?> exportAsPng(ui.Image image) async {
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final bytes = byteData.buffer.asUint8List();
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/whiteboard_$timestamp.png');
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Export canvas as JPG
  Future<String?> exportAsJpg(ui.Image image) async {
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return null;

      // Convert RGBA to JPEG using image codec
      final codec = await ui.instantiateImageCodec(
        byteData.buffer.asUint8List(),
        targetWidth: image.width,
        targetHeight: image.height,
      );
      final frame = await codec.getNextFrame();
      final pngData = await frame.image.toByteData(format: ui.ImageByteFormat.png);

      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/whiteboard_$timestamp.jpg');
      await file.writeAsBytes(pngData!.buffer.asUint8List());
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Export as PDF
  Future<void> exportAsPdf(ui.Image image) async {
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;

    final bytes = byteData.buffer.asUint8List();
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (ctx) => pw.Center(
          child: pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
        ),
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename: 'whiteboard_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Save board state as JSON
  Future<String?> saveBoardState(Map<String, dynamic> state) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/board_$timestamp.json');
      await file.writeAsString(state.toString());
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Get saved boards list
  Future<List<FileSystemEntity>> getSavedBoards() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir
        .listSync()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
  }
}