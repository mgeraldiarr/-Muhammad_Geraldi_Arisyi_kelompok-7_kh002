# Dokumen Spesifikasi Desain UX (User Experience)
## Sistem Absensi Wajah, Verifikasi Guru, dan Penilaian Siswa: Smart School (SMP & SMA)

**Referensi Desain Figma Resmi:** [Figma Design - pemmob](https://www.figma.com/design/1FR3rY6gK4UyihXOJ1VENl/pemmob?node-id=0-1)  
**Branding Aplikasi:** **Smart School** (*"Sekolah pintar, masa depan hebat"*)

Dokumen ini merinci rancangan pengalaman pengguna (*User Experience Design*), arsitektur informasi, alur interaksi (*user flows*), serta panduan antarmuka (*wireframe guidelines*) untuk aplikasi mobile dan dashboard web sesuai referensi desain Figma.

---

## 1. Persona Pengguna & Kebutuhan Utama

### 1. **Guru Pengajar (Mobile App)**
* **Kebutuhan Utama:**
  * Masuk ke aplikasi dengan cepat tanpa harus mengetik email panjang -> **Solusi:** Login menggunakan **NUPTK (16 digit)** + Password.
  * Mencatat kehadiran puluhan siswa di awal jam pelajaran dalam waktu < 2 menit tanpa mengganggu waktu mengajar -> **Solusi:** **Pemindaian Wajah Otomatis (Langsung Hadir)** disertai umpan balik suara (*beep*) dan getaran.
  * Memiliki jalan keluar jika internet/server sekolah sedang tidak stabil -> **Solusi:** **Fallback Presensi Manual** (tombol Hadir, Sakit, Izin, Alpa).
  * Menginput nilai harian (Tugas), UTS, dan UAS dengan antarmuka yang ringkas -> **Solusi:** **Form Input Nilai Skala 0-100** per kelas dan mapel.

### 2. **Orang Tua Murid (Mobile App)**
* **Kebutuhan Utama:**
  * Masuk dengan mudah tanpa perlu membuat akun mandiri yang rumit -> **Solusi:** Login menggunakan **NIS Murid (Anak)** + Password default dari sekolah.
  * Mengetahui kepastian apakah anak sudah sampai di sekolah dengan tenang -> **Solusi:** **Badge Status Real-time** (*Sudah Hadir pukul 08:15 WIB via Scan Wajah*).
  * Mengetahui perkembangan nilai akademik anak tanpa harus menunggu pembagian rapor akhir semester -> **Solusi:** **Kartu Nilai Akademik (Tugas, UTS, UAS)** transparan per mata pelajaran.
  * Reset sandi jika lupa kata sandi -> **Solusi:** **Verifikasi OTP 6 digit ke akun Gmail terdaftar**.

### 3. **Admin Sekolah / TU (Web Dashboard)**
* **Kebutuhan Utama:**
  * Mengelola akun guru dan orang tua murid secara terpusat (buat akun, reset password jika ada yang terkendala).
  * Menautkan akun orang tua ke data siswa (anak) yang bersekolah di sana.
  * Merekam foto referensi master wajah siswa saat tahun ajaran baru atau mutasi siswa.

---

## 2. Arsitektur Informasi & Peta Navigasi (Sitemap)

```mermaid
flowchart TD
    subgraph MobileGuru["📱 Mobile App: Guru"]
        G_Login["Login NUPTK"]
        G_Forgot["Lupa Sandi (Gmail OTP)"]
        G_Scan["Kamera Face Scan (Langsung Hadir)"]
        G_Manual["Presensi Manual (Fallback)"]
        G_Grades["Input Nilai (Tugas, UTS, UAS)"]
        G_Profile["Jadwal Mengajar & Akun"]
    end

    subgraph MobileOrtu["📱 Mobile App: Orang Tua"]
        O_Login["Login NIS Murid"]
        O_Forgot["Lupa Sandi (Gmail OTP)"]
        O_Home["Dashboard Status Kehadiran Hari Ini"]
        O_Grades["Kartu Nilai & Evaluasi Guru"]
        O_Schedule["Jadwal Pelajaran Mingguan"]
        O_Notif["Pusat Notifikasi Masuk & Nilai"]
    end

    subgraph WebAdmin["💻 Web Admin: TU Sekolah"]
        A_Login["Login Admin"]
        A_Teachers["Kelola Akun Guru (NUPTK & Profil)"]
        A_Parents["Kelola Akun Ortu & Tautan Siswa"]
        A_Students["Master Siswa & Registrasi Wajah"]
        A_Schedules["Jadwal & Rombel"]
        A_Reports["Laporan Kehadiran & Rekap Nilai"]
    end
```

---

## 3. Detail Alur Interaksi Kunci (*Key User Flows*)

### 1. Alur Presensi Wajah Siswa (Guru)
1. Guru membuka tab **Scan Wajah** pada jadwal mata pelajaran yang sedang aktif.
2. Kamera aktif dengan bingkai panduan wajah (*face guide frame*).
3. Siswa berdiri di depan kamera (jarak 0.5 - 1 meter).
4. **Deteksi & Matching Instan:**
   - Bingkai berubah warna menjadi **Hijau**.
   - Bunyi notifikasi *Ding* / getar singkat.
   - Banner pop-up muncul: `Ahmad Fauzi (NIS: 20241001) - LANGSUNG HADIR`.
5. Siswa langsung masuk kelas; guru siap memindai siswa berikutnya tanpa perlu klik tombol baru.

### 2. Alur Fallback Presensi Manual (Saat Server/Koneksi Bermasalah)
1. Jika kamera tidak dapat mendeteksi wajah atau server sedang *down*, guru menggeser ke tab **Presensi Manual**.
2. Sistem menampilkan daftar seluruh siswa di kelas tersebut.
3. Guru dapat langsung menekan tombol status:
   - `[ Hadir ]` (Warna Hijau)
   - `[ Sakit ]` (Warna Kuning/Oranye)
   - `[ Izin ]` (Warna Biru)
   - `[ Alpa ]` (Warna Merah)
4. Guru menekan tombol **Simpan & Kunci Presensi Kelas**.

### 3. Alur Pengelolaan Nilai Siswa (Guru)
1. Guru memilih menu **Kelola Nilai**.
2. Memilih **Kelas** (cth: 8-A) dan **Mata Pelajaran** (cth: Matematika).
3. Memilih Kategori:
   - `[ Tugas ]`
   - `[ UTS ]`
   - `[ UAS ]`
4. Mengetik nama asesmen (cth: *"Tugas 1 - Aljabar"*).
5. Memasukkan angka nilai siswa (0 - 100) dan catatan evaluasi singkat.
6. Menekan tombol **Publikasikan Nilai**. Nilai langsung terhubung ke dashboard orang tua murid.

### 4. Alur Lupa Kata Sandi (Pemulihan via Gmail OTP)
1. Pengguna (Guru/Orang Tua) menekan teks link **"Lupa Kata Sandi?"** di halaman login.
2. Memasukkan alamat **Gmail** yang terdaftar di database sekolah.
3. Menekan tombol **Kirim Kode OTP**.
4. Sistem mengirimkan **6-digit kode verifikasi** ke kotak masuk Gmail.
5. Pengguna memasukkan kode 6 digit dan kata sandi baru.
6. Kata sandi terbarui, dan pengguna dialihkan kembali ke layar login dengan pesan sukses.

---

## 4. Panduan Desain Visual & Komponen UI (Design System)

### Palet Warna Fungsional
* **Brand Utama Guru:** *Indigo Blue* (`#4F46E5`) -> Memberikan kesan profesional, edukatif, dan fokus.
* **Brand Utama Orang Tua:** *Emerald Green* (`#059669`) -> Memberikan kesan aman, tenang, dan transparan.
* **Status Indikator:**
  * **Hadir:** Hijau Emerald (`#10B981`)
  * **Sakit:** Kuning Amber (`#F59E0B`)
  * **Izin:** Biru Langit (`#3B82F6`)
  * **Alpa / Tidak Hadir:** Merah Rose (`#EF4444`)
  * **Live Tracking:** Dot Hijau Berdenyut (*Pulse Animation*)

### Tipografi & Ergonomi Layar Sentuh
* Ukuran font minimum untuk teks tombol adalah **12px** (`text-xs`) dengan kontras tinggi.
* Target sentuh (*touch target*) tombol status manual berukuran minimal **44px × 44px** agar nyaman ditekan menggunakan satu tangan saat guru berkeliling kelas.
