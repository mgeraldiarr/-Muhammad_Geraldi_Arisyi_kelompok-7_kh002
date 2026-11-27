// Konfigurasi angka berdasarkan NIM.
//
// NIM            : 20240801054
// 3 digit akhir  : 054
// Nilai N        : 045  (angka tengah "5" digeser ke belakang)
//
// Sesuai contoh pada modul (NIM 202312345 -> ID User = 1499 + 345),
// perhitungan ID memakai 3 digit terakhir NIM:
//   ID User  = 1499 + 54 = 1553
//   ID Admin =  792 + 54 =  846
class NimConfig {
  static const String nim = '20240801054';
  static const String nama = 'Muhammad Geraldi Arisyi';

  /// Tiga digit terakhir NIM.
  static const int tigaDigitAkhir = 54; // "054"

  /// Nilai N (angka tengah digeser ke belakang): "054" -> "045".
  static const String nilaiN = '045';

  static const int userId = 1499 + tigaDigitAkhir; // 1553
  static const int adminId = 792 + tigaDigitAkhir; // 846
}
