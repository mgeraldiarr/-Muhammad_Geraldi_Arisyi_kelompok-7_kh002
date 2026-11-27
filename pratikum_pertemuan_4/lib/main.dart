import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Firebase harus diinisialisasi sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

// =============================================================================
// Perhitungan ukuran berdasarkan NIM 20240801054
// Digit terakhir NIM (d) = 4
//
// | Properti           | Rumus      | Perhitungan  | Hasil |
// | ------------------ | ---------- | ------------ | ----- |
// | Padding card       | 16 + d     | 16 + 4       | 20 px |
// | Rounded card       | 8 + d      | 8 + 4        | 12 px |
// | Tinggi tombol      | 40 + d     | 40 + 4       | 44 px |
// | Rounded tombol     | 4 + d      | 4 + 4        | 8 px  |
// =============================================================================
const double d = 4;

const double cardPadding = 16 + d; // 20
const double cardRadius = 8 + d; // 12
const double buttonHeight = 40 + d; // 44
const double buttonRadius = 4 + d; // 8

// =============================================================================
// Aturan input berdasarkan identitas mahasiswa
// Nama   : Muhammad Geraldi Arisyi  -> inisial nama depan = "M"
// NIM    : 20240801054              -> digit terakhir 4 = GENAP
//
// - Nama Barang harus diawali inisial nama depan ("M")
// - NIM genap -> Kode Barang berupa bilangan bulat, minimal 6 angka,
//   dan diakhiri 2 angka terakhir NIM ("54")
// =============================================================================
const String inisialNamaDepan = 'M';
const String akhiranKodeBarang = '54';
const int minPanjangKode = 6;

String? validasiNamaBarang(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Nama barang wajib diisi';
  if (!text.toUpperCase().startsWith(inisialNamaDepan)) {
    return 'Nama barang harus diawali huruf "$inisialNamaDepan"';
  }
  return null;
}

String? validasiTanggal(String? value, String label) {
  if ((value?.trim() ?? '').isEmpty) return '$label wajib diisi';
  return null;
}

String? validasiKodeBarang(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Kode barang wajib diisi';
  // NIM genap -> harus bilangan bulat (hanya angka, tanpa titik/koma)
  if (!RegExp(r'^\d+$').hasMatch(text) || int.tryParse(text) == null) {
    return 'Kode barang harus berupa bilangan bulat';
  }
  if (text.length < minPanjangKode) {
    return 'Kode barang minimal $minPanjangKode angka';
  }
  // Angka 0 di depan akan hilang saat dikonversi ke int
  if (text.startsWith('0')) return 'Kode barang tidak boleh diawali angka 0';
  if (!text.endsWith(akhiranKodeBarang)) {
    return 'Kode barang harus diakhiri "$akhiranKodeBarang"';
  }
  return null;
}

String? validasiJumlahStok(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Jumlah stok wajib diisi';
  final jumlah = int.tryParse(text);
  if (jumlah == null) return 'Jumlah stok harus berupa bilangan bulat';
  if (jumlah < 0) return 'Jumlah stok tidak boleh negatif';
  return null;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme diterapkan melalui MaterialApp (lihat theme/app_theme.dart)
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pencatatan Stok Barang',
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();

  final _namaBarangController = TextEditingController();
  final _tanggalMasukController = TextEditingController();
  final _tanggalKeluarController = TextEditingController();
  final _kodeBarangController = TextEditingController();
  final _jumlahStokController = TextEditingController();

  bool _menyimpan = false;

  // Tanggal yang dipilih lewat kalender (disimpan ke Firestore sebagai teks)
  DateTime? _tanggalMasuk;
  DateTime? _tanggalKeluar;

  String _formatTanggal(DateTime t) =>
      '${t.day.toString().padLeft(2, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-${t.year}';

  Future<void> _pilihTanggal({required bool masuk}) async {
    final awal = masuk ? _tanggalMasuk : _tanggalKeluar;
    final dipilih = await showDatePicker(
      context: context,
      initialDate: awal ?? (masuk ? null : _tanggalMasuk) ?? DateTime.now(),
      // Tanggal keluar tidak bisa dipilih sebelum tanggal masuk
      firstDate: masuk ? DateTime(2000) : (_tanggalMasuk ?? DateTime(2000)),
      lastDate: DateTime(2100),
      helpText: masuk ? 'Pilih Tanggal Masuk' : 'Pilih Tanggal Keluar',
    );
    if (dipilih == null) return;

    setState(() {
      if (masuk) {
        _tanggalMasuk = dipilih;
        _tanggalMasukController.text = _formatTanggal(dipilih);
        // Kosongkan tanggal keluar jika jadi lebih awal dari tanggal masuk
        if (_tanggalKeluar != null && _tanggalKeluar!.isBefore(dipilih)) {
          _tanggalKeluar = null;
          _tanggalKeluarController.clear();
        }
      } else {
        _tanggalKeluar = dipilih;
        _tanggalKeluarController.text = _formatTanggal(dipilih);
      }
    });
  }

  @override
  void dispose() {
    _namaBarangController.dispose();
    _tanggalMasukController.dispose();
    _tanggalKeluarController.dispose();
    _kodeBarangController.dispose();
    _jumlahStokController.dispose();
    super.dispose();
  }

  Future<void> _simpanBarang() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _menyimpan = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      // Data diambil dari input pengguna; kode & jumlah dikonversi String -> int
      await FirebaseFirestore.instance.collection('stok_barang').add({
        'nama_barang': _namaBarangController.text.trim(),
        'tanggal_masuk': _tanggalMasukController.text.trim(),
        'tanggal_keluar': _tanggalKeluarController.text.trim(),
        'kode_barang': int.parse(_kodeBarangController.text.trim()),
        'jumlah_stok': int.parse(_jumlahStokController.text.trim()),
        'waktu': FieldValue.serverTimestamp(),
      });

      _formKey.currentState!.reset();
      _namaBarangController.clear();
      _tanggalMasukController.clear();
      _tanggalKeluarController.clear();
      _kodeBarangController.clear();
      _jumlahStokController.clear();
      _tanggalMasuk = null;
      _tanggalKeluar = null;

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Data barang berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('STOK BARANG'), centerTitle: true),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(cardPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Pencatatan Stok Barang',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),

                    // 1. Nama Barang (teks, diawali inisial "M")
                    TextFormField(
                      controller: _namaBarangController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Barang',
                        hintText: 'Diawali huruf M, contoh: Mouse',
                        border: OutlineInputBorder(),
                      ),
                      validator: validasiNamaBarang,
                    ),
                    const SizedBox(height: 12),

                    // 2. Tanggal Masuk Barang (teks, dipilih lewat kalender)
                    TextFormField(
                      controller: _tanggalMasukController,
                      readOnly: true,
                      onTap: () => _pilihTanggal(masuk: true),
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Masuk Barang',
                        hintText: 'Ketuk untuk memilih tanggal',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (v) => validasiTanggal(v, 'Tanggal masuk'),
                    ),
                    const SizedBox(height: 12),

                    // 3. Tanggal Keluar Barang (teks, dipilih lewat kalender)
                    TextFormField(
                      controller: _tanggalKeluarController,
                      readOnly: true,
                      onTap: () => _pilihTanggal(masuk: false),
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Keluar Barang',
                        hintText: 'Ketuk untuk memilih tanggal',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (v) => validasiTanggal(v, 'Tanggal keluar'),
                    ),
                    const SizedBox(height: 12),

                    // 4. Kode Barang (keyboard numerik)
                    TextFormField(
                      controller: _kodeBarangController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Kode Barang',
                        hintText: 'Min 6 angka, diakhiri 54. contoh: 100154',
                        border: OutlineInputBorder(),
                      ),
                      validator: validasiKodeBarang,
                    ),
                    const SizedBox(height: 12),

                    // 5. Jumlah Stok (keyboard numerik)
                    TextFormField(
                      controller: _jumlahStokController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Stok',
                        hintText: 'contoh: 25',
                        border: OutlineInputBorder(),
                      ),
                      validator: validasiJumlahStok,
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      height: buttonHeight,
                      child: ElevatedButton.icon(
                        onPressed: _menyimpan ? null : _simpanBarang,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(buttonRadius),
                          ),
                        ),
                        icon: _menyimpan
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(
                          _menyimpan ? 'Menyimpan...' : 'Simpan Barang',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
