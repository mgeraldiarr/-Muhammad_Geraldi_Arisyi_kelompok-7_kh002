import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tugas_layout_flutter/main.dart';

void main() {
  group('Validasi input', () {
    test('Nama barang wajib diisi dan diawali M', () {
      expect(validasiNamaBarang(''), isNotNull);
      expect(validasiNamaBarang('Keyboard'), isNotNull);
      expect(validasiNamaBarang('Mouse'), isNull);
      expect(validasiNamaBarang('monitor'), isNull);
    });

    test('Tanggal wajib diisi', () {
      expect(validasiTanggal('  ', 'Tanggal masuk'), isNotNull);
      expect(validasiTanggal('16-10-2026', 'Tanggal masuk'), isNull);
    });

    test('Kode barang: bilangan bulat, min 6 angka, diakhiri 54', () {
      expect(validasiKodeBarang(''), isNotNull);
      expect(validasiKodeBarang('1001.54'), isNotNull);
      expect(validasiKodeBarang('abc154'), isNotNull);
      expect(validasiKodeBarang('1154'), isNotNull);
      expect(validasiKodeBarang('100155'), isNotNull);
      expect(validasiKodeBarang('012354'), isNotNull);
      expect(validasiKodeBarang('100154'), isNull);
    });

    test('Jumlah stok: bilangan bulat dan tidak negatif', () {
      expect(validasiJumlahStok(''), isNotNull);
      expect(validasiJumlahStok('-1'), isNotNull);
      expect(validasiJumlahStok('2.5'), isNotNull);
      expect(validasiJumlahStok('0'), isNull);
      expect(validasiJumlahStok('25'), isNull);
    });
  });

  testWidgets('Form tampil dengan 5 field dan menolak input kosong',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.text('Simpan Barang'), findsOneWidget);

    await tester.tap(find.text('Simpan Barang'));
    await tester.pump();

    expect(find.text('Nama barang wajib diisi'), findsOneWidget);
    expect(find.text('Kode barang wajib diisi'), findsOneWidget);
    expect(find.text('Jumlah stok wajib diisi'), findsOneWidget);
  });
}
