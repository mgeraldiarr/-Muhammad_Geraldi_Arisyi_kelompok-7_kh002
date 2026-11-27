# Product Requirements Document (PRD)
## Smart School: Sistem Absensi Wajah, Verifikasi Guru & Penilaian Siswa (SMP & SMA)

**Referensi Desain Figma:** [Figma Design - pemmob](https://www.figma.com/design/1FR3rY6gK4UyihXOJ1VENl/pemmob?node-id=0-1)  
**Aplikasi Mobile:** **Smart School** (*"Sekolah pintar, masa depan hebat"*)

---

## 1. Ringkasan Eksekutif & Latar Belakang (Executive Summary)

### 1.1. Latar Belakang Masalah
Pencatatan presensi kehadiran siswa di tingkat SMP dan SMA saat ini sering menghadapi kendala:
* **Metode Manual (Kertas):** Menghabiskan waktu belajar di awal kelas (10–15 menit) dan rentan terhadap manipulasi atau kelalaian.
* **Metode Kartu / QR Code Fisik:** Rentan hilang, tertinggal di rumah, atau dipinjamkan ke teman sekelas (*titip absen*).
* **Keterbatasan Informasi Orang Tua:** Orang tua murid seringkali tidak mengetahui apakah anaknya benar-benar sudah tiba di kelas secara tepat waktu.
* **Keterlambatan Transparansi Nilai:** Rekapitulasi nilai tugas, UTS, dan UAS baru diketahui di akhir semester saat pembagian rapor fisik, sehingga orang tua terlambat mengevaluasi penurunan performa belajar anak.

### 1.2. Tujuan Produk (Product Objectives)
Membangun solusi terintegrasi yang:
1. Mengotomatiskan pencatatan kehadiran menggunakan **Pengenalan Wajah (Face Recognition)** yang bekerja secara **instan (< 0.5 detik)** di kelas.
2. Menyediakan **Fallback Presensi Manual** bagi guru jika terjadi kendala teknis/jaringan.
3. Mempermudah tata usaha dengan fitur **Import Data Sekolah dari Excel** (Guru, Siswa, dan Wali Murid).
4. Memberikan skema login yang mudah dan aman: **NUPTK** untuk Guru dan **NIS Murid** untuk Orang Tua, didukung pemulihan kata sandi via **Gmail OTP 6 digit**.
5. Mengintegrasikan **Modul Penilaian Akademik** terpadu yang memuat komponen **Tugas**, **UTS**, dan **UAS**.

---

## 2. Pengguna Sasaran & Persona (Target Users & Personas)

### 2.1. Admin Sekolah / Petugas Tata Usaha (Web Dashboard)
* **Karakteristik:** Mengoperasikan laptop/PC sekolah untuk urusan administrasi.
* **Kebutuhan:** Upload massal data siswa dan guru dari file Excel PPDB/Dapodik, mengunggah foto master wajah siswa, mengatur jadwal mata pelajaran mingguan, dan mencetak laporan rekapitulasi.

### 2.2. Guru Pengajar (Mobile App)
* **Karakteristik:** Mengajar berpindah-pindah kelas, membutuhkan proses yang cepat sebelum memulai materi pelajaran.
* **Kebutuhan:** Login praktis dengan **NUPTK**, mengarahkan kamera HP ke siswa untuk presensi otomatis langsung hadir, dapat menandai manual siswa yang sakit/izin/alpa, dan menginput nilai Tugas/UTS/UAS per kelas.

### 2.3. Orang Tua Murid (Mobile App)
* **Karakteristik:** Sibuk bekerja, membutuhkan ketenangan pikiran terkait keberadaan dan keselamatan anak.
* **Kebutuhan:** Login mudah dengan **NIS Anak**, menerima notifikasi instan saat anak hadir di kelas, memantau jadwal pelajaran mingguan, dan melihat kartu hasil belajar anak (Tugas, UTS, UAS).

---

## 3. Ruang Lingkup Fitur (Feature Scope & Requirements)

### 3.1. Modul Web Admin (Tata Usaha)
* **FR-ADM-01 (Import Data Excel):** Admin dapat mengunggah file spreadsheet Excel (.xlsx/.csv) untuk memasukkan ratusan data guru (NUPTK, Nama, Gmail) serta data siswa dan orang tua (NIS, Nama Siswa, Kelas, Tanggal Lahir, Nama Wali, Gmail Wali) secara otomatis ke database.
* **FR-ADM-02 (Manajemen Akun Guru & Ortu):** Admin dapat melihat daftar akun terdaftar, mengedit profil, mengaktifkan/menonaktifkan akun, dan mereset kata sandi darurat.
* **FR-ADM-03 (Registrasi Foto Wajah Master):** Admin dapat mengunggah foto wajah referensi master siswa untuk diekstraksi menjadi data biometrik AI.
* **FR-ADM-04 (Manajemen Jadwal & Rombel):** Admin mengatur jadwal mata pelajaran harian/mingguan (Senin–Jumat) yang mengaitkan Kelas, Mata Pelajaran, Guru Pengampu, dan Slot Jam.
* **FR-ADM-05 (Laporan & Audit):** Ekspor rekapitulasi absensi bulanan dan nilai kelas ke format Excel/PDF.

### 3.2. Modul Guru (Mobile Application)
* **FR-GRU-01 (Autentikasi NUPTK):** Login menggunakan nomor NUPTK (16 digit) dan kata sandi.
* **FR-GRU-02 (Kamera Face Recognition - Langsung Hadir):** Memindai wajah siswa di kelas. Begitu wajah dikenali, status kehadiran otomatis tersimpan sebagai **HADIR** saat itu juga, disertai animasi centang hijau dan umpan balik suara (*beep*).
* **FR-GRU-03 (Presensi Manual Fallback):** Jika kamera/server bermasalah, guru dapat beralih ke daftar presensi manual kelas dan memilih status: Hadir, Sakit, Izin, atau Alpa.
* **FR-GRU-04 (Jadwal Mengajar):** Menampilkan jadwal mata pelajaran hari ini beserta indikator sesi yang sedang aktif.
* **FR-GRU-05 (Pengelolaan Nilai):** Memilih kelas & mata pelajaran, memilih kategori penilaian (**Tugas**, **UTS**, atau **UAS**), menginput skor (skala 0–100), dan menambahkan catatan evaluasi guru.
* **FR-GRU-06 (Lupa Kata Sandi via Gmail OTP):** Mengirimkan 6-digit kode OTP ke Gmail terdaftar untuk mereset kata sandi jika lupa.

### 3.3. Modul Orang Tua Murid (Mobile Application)
* **FR-ORT-01 (Autentikasi NIS Murid):** Login menggunakan nomor NIS anak dan kata sandi (default tanggal lahir `DDMMYYYY` atau password awal).
* **FR-ORT-02 (Dashboard Monitoring Real-Time):** Menampilkan status anak hari ini (*"Sudah di Sekolah - Hadir pukul 08:15 WIB via Scan Wajah"*).
* **FR-ORT-03 (Jadwal & Absensi Per Jam):** Menampilkan daftar mata pelajaran hari ini beserta status kehadiran per slot jam pelajaran.
* **FR-ORT-04 (Kartu Nilai Akademik):** Menampilkan rincian nilai Tugas, UTS, dan UAS per mata pelajaran secara transparan beserta catatan dari guru pengampu.
* **FR-ORT-05 (Pusat Notifikasi):** Menerima push notification saat anak berhasil terabsen di kelas dan saat ada nilai baru yang diumumkan.
* **FR-ORT-06 (Lupa Kata Sandi via Gmail OTP):** Mengirimkan 6-digit kode OTP ke Gmail orang tua untuk mereset kata sandi.

---

## 4. Kebutuhan Non-Fungsional (Non-Functional Requirements)

1. **Performa (Latency):**
   * Deteksi wajah di sisi mobile harus memberikan umpan balik dalam waktu **< 500 milidetik**.
   * Panggilan REST API untuk pencatatan presensi harus merespons dalam waktu **< 1 detik**.
2. **Ketersediaan & Keandalan (High Availability & Fallback):**
   * Jika server sekolah *offline* atau koneksi internet terputus, aplikasi tidak boleh *crash*, melainkan beralih ke antarmuka Presensi Manual Guru.
3. **Keamanan (Security & Privacy):**
   * Seluruh kata sandi dienkripsi menggunakan algoritma *Bcrypt*.
   * Komunikasi mobile-backend diamankan dengan token *Bearer (Laravel Sanctum)*.
   * Kode OTP Gmail dibatasi masa berlakunya selama **10 menit** dan hanya dapat digunakan 1 kali (*single-use*).
4. **Kompatibilitas Platform:**
   * Mobile App berjalan optimal di perangkat Android minimal versi 8.0 (Oreo) ke atas.
   * Web Admin responsif pada browser modern (Google Chrome, Microsoft Edge, Firefox).
