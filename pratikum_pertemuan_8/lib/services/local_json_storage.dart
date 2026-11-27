import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan data JSON lokal yang dipakai bersama oleh UserService dan
/// AdminService. Di Web disimpan pada LocalStorage (SharedPreferences),
/// di Android/iOS/Desktop disimpan pada file `.json` di folder dokumen aplikasi.
class LocalJsonStorage {
  final String fileName;
  final String storageKey;

  /// Dipanggil sekali saat data belum ada, untuk mengisi data awal.
  final Future<List<Map<String, dynamic>>> Function() seed;

  const LocalJsonStorage({
    required this.fileName,
    required this.storageKey,
    required this.seed,
  });

  Future<String> filePath() async {
    if (kIsWeb) return 'Browser LocalStorage\nKey: "$storageKey"';
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/$fileName';
  }

  Future<io.File?> _file() async {
    if (kIsWeb) return null;
    final dir = await getApplicationDocumentsDirectory();
    return io.File('${dir.path}/$fileName');
  }

  List<Map<String, dynamic>> _decode(String source) =>
      (jsonDecode(source) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

  Future<List<Map<String, dynamic>>> read() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Android/iOS/Desktop: baca dari file JSON.
    if (!kIsWeb) {
      try {
        final file = await _file();
        if (file != null && await file.exists()) {
          final contents = await file.readAsString();
          if (contents.trim().isNotEmpty) return _decode(contents);
        }
      } catch (e) {
        debugPrint('Gagal membaca $fileName: $e');
      }
    }

    // 2. Web (atau cadangan jika file gagal dibaca): SharedPreferences.
    try {
      final cached = prefs.getString(storageKey);
      if (cached != null && cached.isNotEmpty) return _decode(cached);
    } catch (_) {}

    // 3. Data belum ada: isi dengan data awal.

    final initial = await seed();
    await write(initial);
    return initial;
  }

  Future<void> write(List<Map<String, dynamic>> data) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonString);

    if (!kIsWeb) {
      try {
        final file = await _file();
        await file?.writeAsString(jsonString);
      } catch (e) {
        debugPrint('Gagal menulis $fileName: $e');
      }
    }
  }

  Future<void> reset() async => write(await seed());
}
