import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/nim_config.dart';
import '../models/user.dart';
import 'local_json_storage.dart';

/// Service untuk operasi CRUD data User (GET, POST, PUT, PATCH, DELETE).
class UserService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String patchSuffix = ' - Flutter Developer';

  static final LocalJsonStorage _storage = LocalJsonStorage(
    fileName: 'users.json',
    storageKey: 'users_json',
    seed: _fetchInitialUsers,
  );

  /// Data awal diambil dari JSONPlaceholder (GET /users).
  /// Jika offline, memakai data cadangan.
  static Future<List<Map<String, dynamic>>> _fetchInitialUsers() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/users'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List;
        return decoded
            .map((e) => User.fromJson(Map<String, dynamic>.from(e)).toJson())
            .toList();
      }
    } catch (_) {
      // Abaikan error jaringan, pakai data cadangan.
    }
    return _defaultUsers.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<String> getJsonFilePath() => _storage.filePath();

  // ---------------------------------------------------------------------------
  // GET: mengambil seluruh data User
  // ---------------------------------------------------------------------------
  static Future<List<User>> getUsers() async {
    final data = await _storage.read();
    return data.map(User.fromJson).toList();
  }

  // ---------------------------------------------------------------------------
  // GET: mengambil satu data User berdasarkan ID
  // ---------------------------------------------------------------------------
  static Future<User> getUser(int id) async {
    final data = await _storage.read();
    final found = data.where((e) => e['id'] == id);
    if (found.isEmpty) {
      throw Exception('User dengan ID $id tidak ditemukan');
    }
    return User.fromJson(found.first);
  }

  // ---------------------------------------------------------------------------
  // POST: menambahkan User baru dengan ID dari NIM (1499 + N)
  // ---------------------------------------------------------------------------
  static Future<User> createUser({
    required String name,
    required String email,
    String city = 'Jakarta',
  }) async {
    final data = await _storage.read();
    const id = NimConfig.userId;

    if (data.any((e) => e['id'] == id)) {
      throw Exception('User dengan ID $id sudah ada');
    }

    final user = User(id: id, name: name, email: email, city: city);
    data.add(user.toJson());
    await _storage.write(data);
    return user;
  }

  // ---------------------------------------------------------------------------
  // PUT: memperbarui nama dan email User
  // ---------------------------------------------------------------------------
  static Future<User> updateUser(int id, String name, String email) async {
    final data = await _storage.read();
    final index = data.indexWhere((e) => e['id'] == id);
    if (index == -1) {
      throw Exception('Gagal PUT: User dengan ID $id tidak ditemukan');
    }

    final old = User.fromJson(data[index]);
    final updated = User(id: id, name: name, email: email, city: old.city);
    data[index] = updated.toJson();
    await _storage.write(data);
    return updated;
  }

  // ---------------------------------------------------------------------------
  // PATCH: memperbarui nama User dengan menambahkan " - Flutter Developer"
  // ---------------------------------------------------------------------------
  static Future<User> patchUser(int id) async {
    final data = await _storage.read();
    final index = data.indexWhere((e) => e['id'] == id);
    if (index == -1) {
      throw Exception('Gagal PATCH: User dengan ID $id tidak ditemukan');
    }

    final old = User.fromJson(data[index]);
    final newName = old.name.endsWith(patchSuffix)
        ? old.name
        : '${old.name}$patchSuffix';
    final patched = User(
      id: old.id,
      name: newName,
      email: old.email,
      city: old.city,
    );
    data[index] = patched.toJson();
    await _storage.write(data);
    return patched;
  }

  // ---------------------------------------------------------------------------
  // DELETE: menghapus User berdasarkan ID
  // ---------------------------------------------------------------------------
  static Future<bool> deleteUser(int id) async {
    final data = await _storage.read();
    final before = data.length;
    data.removeWhere((e) => e['id'] == id);
    if (data.length == before) return false;
    await _storage.write(data);
    return true;
  }

  /// Mengembalikan data User ke kondisi awal.
  static Future<void> resetToDefault() => _storage.reset();

  static const List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'email': 'Sincere@april.biz',
      'city': 'Gwenborough',
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'email': 'Shanna@melissa.tv',
      'city': 'Wisokyburgh',
    },
    {
      'id': 3,
      'name': 'Clementine Bauch',
      'email': 'Nathan@yesenia.net',
      'city': 'McKenziehaven',
    },
    {
      'id': 4,
      'name': 'Patricia Lebsack',
      'email': 'Julianne.OConner@kory.org',
      'city': 'South Elvis',
    },
    {
      'id': 5,
      'name': 'Chelsey Dietrich',
      'email': 'Lucio_Hettinger@annie.ca',
      'city': 'Roscoeview',
    },
    {
      'id': 6,
      'name': 'Mrs. Dennis Schulist',
      'email': 'Karley_Dach@jasper.info',
      'city': 'South Christy',
    },
    {
      'id': 7,
      'name': 'Kurtis Weissnat',
      'email': 'Telly.Hoeger@billy.biz',
      'city': 'Howemouth',
    },
    {
      'id': 8,
      'name': 'Nicholas Runolfsdottir V',
      'email': 'Sherwood@rosamond.me',
      'city': 'Aliyaview',
    },
    {
      'id': 9,
      'name': 'Glenna Reichert',
      'email': 'Chaim_McDermott@dana.io',
      'city': 'Bartholomebury',
    },
    {
      'id': 10,
      'name': 'Clementina DuBuque',
      'email': 'Rey.Padberg@karina.biz',
      'city': 'Lebsackbury',
    },
  ];
}
