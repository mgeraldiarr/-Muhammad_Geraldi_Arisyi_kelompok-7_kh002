import '../config/nim_config.dart';
import '../models/admin.dart';
import 'local_json_storage.dart';

/// Service untuk data Admin: getAdmins(), getAdmin(id), deleteAdmin(id).
class AdminService {
  static final LocalJsonStorage _storage = LocalJsonStorage(
    fileName: 'admins.json',
    storageKey: 'admins_json',
    seed: () async =>
        _defaultAdmins.map((e) => Map<String, dynamic>.from(e)).toList(),
  );

  static Future<String> getJsonFilePath() => _storage.filePath();

  // ---------------------------------------------------------------------------
  // GET: mengambil seluruh data Admin
  // ---------------------------------------------------------------------------
  static Future<List<Admin>> getAdmins() async {
    final data = await _storage.read();
    return data.map(Admin.fromJson).toList();
  }

  // ---------------------------------------------------------------------------
  // GET: mengambil satu data Admin berdasarkan ID
  // ---------------------------------------------------------------------------
  static Future<Admin> getAdmin(int id) async {
    final data = await _storage.read();
    final found = data.where((e) => e['id'] == id);
    if (found.isEmpty) {
      throw Exception('Admin dengan ID $id tidak ditemukan');
    }
    return Admin.fromJson(found.first);
  }

  // ---------------------------------------------------------------------------
  // DELETE: menghapus data Admin berdasarkan ID
  // ---------------------------------------------------------------------------
  static Future<bool> deleteAdmin(int id) async {
    final data = await _storage.read();
    final before = data.length;
    data.removeWhere((e) => e['id'] == id);
    if (data.length == before) return false;
    await _storage.write(data);
    return true;
  }

  /// Mengembalikan data Admin ke kondisi awal.
  static Future<void> resetToDefault() => _storage.reset();

  /// Data awal Admin. Admin dengan ID 792 + N (846) adalah data milik NIM.
  static const List<Map<String, dynamic>> _defaultAdmins = [
    {
      'id': 792,
      'name': 'Rina Kartika',
      'email': 'rina.kartika@kampus.ac.id',
      'department': 'Akademik',
    },
    {
      'id': 801,
      'name': 'Budi Santoso',
      'email': 'budi.santoso@kampus.ac.id',
      'department': 'Keuangan',
    },
    {
      'id': 815,
      'name': 'Siti Rahmawati',
      'email': 'siti.rahma@kampus.ac.id',
      'department': 'Kemahasiswaan',
    },
    {
      'id': 830,
      'name': 'Andi Pratama',
      'email': 'andi.pratama@kampus.ac.id',
      'department': 'Sarana Prasarana',
    },
    {
      'id': NimConfig.adminId,
      'name': NimConfig.nama,
      'email': 'geraldi.arisyi@kampus.ac.id',
      'department': 'Teknologi Informasi',
    },
    {
      'id': 870,
      'name': 'Dewi Lestari',
      'email': 'dewi.lestari@kampus.ac.id',
      'department': 'Humas',
    },
  ];
}
