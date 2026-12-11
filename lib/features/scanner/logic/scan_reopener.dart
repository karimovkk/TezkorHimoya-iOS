import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/doc_requests/doc_scanner.dart';
import 'package:tezkor_himoya_app/features/scanner/data/jpeg_info.dart';
import 'package:tezkor_himoya_app/features/scanner/logic/scan_files.dart';
import 'package:tezkor_himoya_app/features/scanner/pdf_tools/data/scan_pdf_reader.dart';

/// "Skanerlarim"dagi hujjatni qayta ochish (2026-12-02, CamScanner'dagidek — ro'yxatda bosilgan hujjat tahrir
/// qilinadigan sahifalar bo'lib ochiladi): ilova yozgan PDF'ning asl JPEG varaqlari ([ScanPdfReader], qayta
/// siqilmaydi) vaqtinchalik `scan_pages/` papkasiga — tahrir sahifasi yopilganda o'chiriladi. Fon isolate'da.
/// Testlarda soxtasi ([scanReopenerProvider]).
class ScanReopener {
  ScanReopener(this._files);

  final ScanFiles _files;

  /// Varaqlar (PDF'dagi burilishi bilan). O'qib bo'lmasa (boshqa ilova PDF'i, buzilgan) — null.
  Future<DocScanPages?> pages(String pdfPath) async {
    final dir = await _files.newWorkDir();
    try {
      final out = await Isolate.run(() => extract(pdfPath, dir.path));
      if (out.isEmpty) {
        await _drop(dir);
        return null;
      }
      return DocScanPages(pages: out, total: out.length);
    } catch (_) {
      await _drop(dir);
      return null;
    }
  }

  static Future<void> _drop(Directory dir) async {
    try {
      await dir.delete(recursive: true);
    } catch (_) {}
  }

  /// Sinxron (isolate ichida): varaqlar va ularning o'lchami.
  static List<DocScanPage> extract(String pdfPath, String outDir) {
    final pages = ScanPdfReader.extractToFiles(pdfPath, outDir);
    return [
      for (final p in pages)
        () {
          final f = File(p.path);
          final bytes = f.readAsBytesSync();
          final info = JpegInfo.parse(bytes);
          return DocScanPage(
            path: p.path,
            width: info?.width ?? 0,
            height: info?.height ?? 0,
            bytes: bytes.length,
            turns: p.turns % 4,
          );
        }(),
    ];
  }
}

final scanReopenerProvider = Provider<ScanReopener>((ref) => ScanReopener(ref.read(scanFilesProvider)));
