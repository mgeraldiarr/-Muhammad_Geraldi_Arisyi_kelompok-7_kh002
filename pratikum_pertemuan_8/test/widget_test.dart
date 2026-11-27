import 'package:flutter/material.dart';
import 'package:flutter_api/config/nim_config.dart';
import 'package:flutter_api/main.dart';
import 'package:flutter_api/models/admin.dart';
import 'package:flutter_api/models/user.dart';
import 'package:flutter_api/services/admin_service.dart';
import 'package:flutter_api/services/user_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await UserService.resetToDefault();
    await AdminService.resetToDefault();
  });

  test('ID dihitung dari NIM 20240801054', () {
    expect(NimConfig.userId, 1553);
    expect(NimConfig.adminId, 846);
  });

  group('Model', () {
    test('User.fromJson membaca address.city (format JSONPlaceholder)', () {
      final u = User.fromJson({
        'id': 1,
        'name': 'A',
        'email': 'a@x.com',
        'address': {'city': 'Bandung'},
      });
      expect(u.city, 'Bandung');
    });

    test('Admin.fromJson mengonversi JSON menjadi objek Admin', () {
      final a = Admin.fromJson({
        'id': '846',
        'name': 'Geraldi',
        'email': 'g@x.com',
        'department': 'TI',
      });
      expect(a.id, 846);
      expect(a.department, 'TI');
    });
  });

  group('UserService CRUD', () {
    test('GET getUsers & getUser', () async {
      final users = await UserService.getUsers();
      expect(users.length, 10);
      expect((await UserService.getUser(1)).name, 'Leanne Graham');
    });

    test('POST createUser memakai ID dari NIM (1553)', () async {
      final u = await UserService.createUser(name: 'Geraldi', email: 'g@x.com');
      expect(u.id, 1553);
      expect((await UserService.getUser(1553)).name, 'Geraldi');
    });

    test('PUT updateUser mengganti nama dan email', () async {
      final u = await UserService.updateUser(1, 'Baru', 'baru@x.com');
      expect(u.name, 'Baru');
      expect(u.email, 'baru@x.com');
      expect(u.city, 'Gwenborough'); // city tidak berubah
    });

    test('PATCH patchUser menambahkan " - Flutter Developer"', () async {
      final u = await UserService.patchUser(2);
      expect(u.name, 'Ervin Howell - Flutter Developer');
    });

    test('DELETE deleteUser menghapus User', () async {
      expect(await UserService.deleteUser(3), isTrue);
      expect(() => UserService.getUser(3), throwsException);
      expect(await UserService.deleteUser(3), isFalse);
    });
  });

  group('AdminService', () {
    test('getAdmins & getAdmin(846)', () async {
      expect((await AdminService.getAdmins()).length, 6);
      final a = await AdminService.getAdmin(NimConfig.adminId);
      expect(a.name, NimConfig.nama);
    });

    test('deleteAdmin(846) menghapus Admin', () async {
      expect(await AdminService.deleteAdmin(846), isTrue);
      expect((await AdminService.getAdmins()).length, 5);
      expect(() => AdminService.getAdmin(846), throwsException);
    });
  });

  // Memberi waktu agar I/O nyata (SharedPreferences) selesai, lalu render.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Tampilan daftar User & Admin, lalu hapus Admin 846', (
    tester,
  ) async {
    // Layar setinggi HP agar semua kartu Admin ter-render.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    await settle(tester);
    expect(find.text('Daftar User'), findsOneWidget);
    expect(find.text('Leanne Graham'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await settle(tester);
    expect(find.text('Daftar Admin'), findsOneWidget);
    expect(find.text(NimConfig.nama), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('delete-admin-846')));
    await tester.tap(find.byKey(const Key('delete-admin-846')));
    await settle(tester);
    await tester.tap(find.text('Hapus'));
    await settle(tester);
    expect(find.text(NimConfig.nama), findsNothing);
    expect(find.text('Budi Santoso'), findsOneWidget);
  });
}
