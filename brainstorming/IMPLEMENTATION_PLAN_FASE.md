# Rencana Implementasi Bertahap (Phased Implementation Plan)
## Sistem Absensi Wajah, Verifikasi Guru, dan Penilaian Siswa (SMP & SMA)

Dokumen ini merinci rencana kerja teknis yang dibagi menjadi **5 fase pengerjaan** yang sistematis dan terstruktur agar pengerjaan proyek berjalan cepat, mudah dieksekusi, dan minim *error*.

---

## Ringkasan Roadmap Pengerjaan

```mermaid
flowchart LR
    Fase1["Fase 1<br>Fondasi Backend,<br>Database & Import Excel"] --> Fase2["Fase 2<br>Otentikasi NUPTK, NIS<br>& Gmail OTP"]
    Fase2 --> Fase3["Fase 3<br>Core API Presensi Wajah,<br>Manual & Nilai"]
    Fase3 --> Fase4["Fase 4<br>Mobile App Flutter<br>(Guru & Ortu)"]
    Fase4 --> Fase5["Fase 5<br>Integrasi End-to-End<br>& Persiapan Demo"]
```

---

## FASE 1: Fondasi Backend, Database & Import Excel

**Tujuan:** Membangun server pusat, membuat 11 tabel database MySQL sesuai ERD, dan menyediakan fitur Web Admin untuk mengunggah data sekolah via file Excel.

### Rincian Tugas:
1. **Inisialisasi Project Laravel:**
   - Membuat direktori backend: `backend_absensi/`
   - Konfigurasi file `.env` (koneksi MySQL XAMPP port 3306, nama database: `db_absensi_sekolah`).
2. **Migrasi Database (11 Tabel):**
   - `users`: id, email, username, password, role, is_active.
   - `teachers`: id, user_id, nuptk, full_name, phone_number.
   - `parents`: id, user_id, full_name, phone_number.
   - `classes`: id, name, grade, academic_year.
   - `subjects`: id, name, code.
   - `students`: id, nis, full_name, birth_date, class_id, photo_url, face_embedding, is_active.
   - `parent_students`: parent_id, student_id.
   - `schedules`: id, class_id, subject_id, teacher_id, day_of_week, start_time, end_time.
   - `attendances`: id, student_id, schedule_id, date, check_in_time, status, method, input_by_teacher_id, captured_photo_url, confidence_score.
   - `grades`: id, student_id, subject_id, teacher_id, class_id, assessment_type (Tugas, UTS, UAS), title, score, teacher_notes, assessment_date.
   - `password_reset_tokens`: email, token, expires_at, is_used.
3. **Web Admin Dashboard (FilamentPHP):**
   - Instalasi FilamentPHP untuk panel admin instan.
   - Resource untuk manajemen: Guru, Siswa, Orang Tua, Kelas, Mata Pelajaran, dan Jadwal.
4. **Fitur Import Data Excel:**
   - Membuat template file Excel: `template_data_sekolah.xlsx`.
   - Menggunakan package `maatwebsite/excel` untuk mengimpor ratusan data guru dan siswa+wali murid dalam 1 kali upload.
5. **Database Seeder (Data Contoh Realistis):**
   - Menyiapkan seeder contoh untuk 1 Admin, 3 Guru, 1 Kelas (8-A), 10 Siswa, dan jadwal mingguan untuk keperluan pengujian.

**Target Output Fase 1:** Database siap, Web Admin bisa dibuka di browser, dan data sekolah bisa diimpor via Excel.

---

## FASE 2: Otentikasi Multi-Role & Pemulihan Akun via Gmail OTP

**Tujuan:** Menyediakan API otentikasi spesifik menggunakan NUPTK untuk Guru, NIS untuk Orang Tua, serta sistem OTP 6-digit ke Gmail jika lupa sandi.

### Rincian Tugas:
1. **Auth Service & Sanctum:**
   - Endpoint `POST /api/auth/teacher/login`:
     - Input: `nuptk` & `password`.
     - Output: Bearer Token & Profil Guru.
   - Endpoint `POST /api/auth/parent/login`:
     - Input: `nis` & `password`.
     - Output: Bearer Token, Profil Wali & Data Anak.
2. **Fitur Lupa Kata Sandi via Gmail OTP:**
   - Konfigurasi Gmail SMTP di `.env` (menggunakan Google App Password).
   - Endpoint `POST /api/auth/forgot-password`:
     - Input: `email`.
     - Generate kode OTP 6-digit acak (misal: `749201`).
     - Simpan di tabel `password_reset_tokens` dengan masa aktif 10 menit.
     - Kirim email berisi template kode verifikasi ke Gmail pemohon.
   - Endpoint `POST /api/auth/reset-password`:
     - Input: `email`, `otp_code`, `new_password`.
     - Validasi kecocokan kode dan waktu kedaluwarsa.
     - Enkripsi dan perbarui password user.

**Target Output Fase 2:** Guru bisa login via NUPTK, Ortu bisa login via NIS, dan kode OTP masuk ke Gmail asli saat uji coba lupa sandi.

---

## FASE 3: Core API Presensi Wajah, Fallback Manual & Nilai Siswa

**Tujuan:** Membangun seluruh logika bisnis absensi instan, mekanisme fallback manual guru, dan sistem input nilai Tugas/UTS/UAS.

### Rincian Tugas:
1. **API Presensi Wajah Instan:**
   - Endpoint `POST /api/attendance/face-scan`:
     - Menerima `student_id`, `schedule_id`, `confidence_score`, dan `captured_photo`.
     - Validasi anti *double-scan* pada sesi jam yang sama.
     - Langsung menyimpan status kehadiran: `Hadir`.
     - Mengembalikan respons instan: nama siswa, jam masuk, dan konfirmasi sukses.
2. **API Presensi Manual Guru (Fallback):**
   - Endpoint `GET /api/teacher/attendance/session`:
     - Mengambil daftar siswa di kelas yang sedang berlangsung beserta status kehadiran terkini.
   - Endpoint `POST /api/teacher/attendance/manual`:
     - Menerima perubahan status siswa (Hadir, Sakit, Izin, Alpa) jika server/kamera sedang bermasalah.
3. **API Modul Nilai (Tugas, UTS, UAS):**
   - Endpoint `GET /api/teacher/grades`:
     - Mengambil rekap nilai per kelas dan mata pelajaran.
   - Endpoint `POST /api/teacher/grades`:
     - Guru menginput/memperbarui nilai siswa (kategori: Tugas / UTS / UAS, skor: 0–100, catatan guru).
4. **API Monitoring Orang Tua:**
   - Endpoint `GET /api/parent/student-status`:
     - Mengambil status kehadiran anak hari ini secara *real-time* dan rincian per mata pelajaran.
   - Endpoint `GET /api/parent/student-grades`:
     - Mengambil kartu nilai akademik anak (Tugas, UTS, UAS) beserta catatan guru.

**Target Output Fase 3:** Seluruh fungsionalitas backend dan endpoint REST API selesai 100% dan teruji via Postman / cURL.

---

## FASE 4: Mobile App Flutter (Guru & Orang Tua)

**Tujuan:** Mengembangkan antarmuka aplikasi mobile Flutter yang responsif, modern, dan mudah digunakan sesuai prototipe UX.

### Rincian Tugas:
1. **Setup Project Flutter:**
   - Membuat direktori mobile: `mobile_absensi/`
   - Menambahkan *dependencies*: `camera`, `google_mlkit_face_detection`, `tflite_flutter`, `dio`, `shared_preferences`, `audioplayers`.
2. **Layar Autentikasi (Multi-Role Switcher):**
   - Tab 1: Form Login Guru (Input NUPTK & Password).
   - Tab 2: Form Login Orang Tua (Input NIS Murid & Password).
   - Dialog "Lupa Kata Sandi" dengan input Gmail & form input kode OTP 6-digit.
3. **Layar Fitur Guru:**
   - **Kamera Face Scan:** Tampilan kamera *live stream* dengan kotak panduan wajah (*bounding box*). Saat wajah terdeteksi, muncul animasi centang hijau dan bunyi *beep*, serta status langsung **HADIR**.
   - **Layar Presensi Manual:** Daftar siswa kelas dengan tombol cepat [Hadir] [Sakit] [Izin] [Alpa].
   - **Layar Input Nilai:** Pemilihan kelas, mata pelajaran, tab kategori (Tugas / UTS / UAS), dan input angka nilai 0–100.
4. **Layar Fitur Orang Tua:**
   - **Dashboard Status Kehadiran Hari Ini:** Kartu status utama dengan badge *Live Hadir di Sekolah* beserta rincian per jam pelajaran.
   - **Kartu Nilai Akademik:** Rincian nilai Tugas, UTS, dan UAS per mata pelajaran beserta catatan guru.

**Target Output Fase 4:** File APK Android dapat dijalankan di HP/emulator dan seluruh layar UI berfungsi dengan mulus.

---

## FASE 5: Integrasi End-to-End, Testing & Persiapan Demo Sidang

**Tujuan:** Menguji seluruh alur kerja dari hulu ke hilir dan menyusun skenario demo yang menarik di hadapan dosen penguji.

### Rincian Tugas:
1. **Pengujian Alur Lengkap (End-to-End):**
   - Admin upload file Excel siswa & guru di Web Admin.
   - Guru login via NUPTK di aplikasi HP.
   - Siswa melakukan scan wajah di kamera HP guru -> status **LANGSUNG HADIR**.
   - Orang tua login via NIS di HP lain -> melihat status kehadiran anak sudah ter-update secara *real-time*.
   - Guru menginput nilai Tugas 1 di HP -> Orang tua langsung melihat nilai tersebut di kartu hasil belajarnya.
   - Pengujian lupa password: minta OTP ke Gmail -> terima email -> ganti password baru.
2. **Penyusunan Lembar Skenario Demo:**
   - Membuat panduan langkah-demi-langkah demonstrasi sistem untuk presentasi kelompok ke dosen.

---

## Verification Plan

### Automated Tests
* Migrasi dan seeder database:
  ```bash
  php artisan migrate:fresh --seed
  ```
* Unit & Feature test API:
  ```bash
  php artisan test
  ```
* Flutter code analysis:
  ```bash
  flutter analyze
  ```

### Manual Verification
1. Verifikasi upload file Excel di Web Admin.
2. Verifikasi login NUPTK & NIS.
3. Verifikasi penerimaan kode OTP di Gmail asli.
4. Verifikasi deteksi wajah dan pencatatan absensi langsung hadir.
5. Verifikasi sinkronisasi nilai tugas/UTS/UAS ke HP orang tua.
