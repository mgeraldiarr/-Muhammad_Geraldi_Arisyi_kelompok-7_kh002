# Blueprint Sistem Absensi & Monitoring Siswa Berbasis Face Recognition (SMP & SMA)

---

## 1. Pendahuluan & Latar Belakang

Sistem ini dirancang untuk mendigitalkan proses pencatatan kehadiran siswa di tingkat SMP dan SMA menggunakan teknologi **Pengenalan Wajah (Face Recognition)** yang bekerja secara **instan (langsung hadir)**, sekaligus memberikan transparansi penuh kepada orang tua murid secara *real-time*.

Fitur utama sistem meliputi:
1. **Otentikasi Spesifik & Praktis**:
   - **Guru**: Login menggunakan **NUPTK** + Password.
   - **Orang Tua**: Login menggunakan **NIS / NISN Murid** + Password.
   - **Pemulihan Kata Sandi**: Fitur *Lupa Kata Sandi* via pengiriman **Kode Verifikasi (OTP)** ke akun **Gmail** terdaftar.
2. **Manajemen Akun oleh Admin Sekolah**: Admin / Tata Usaha (TU) mengelola akun Guru dan Orang Tua, serta menghubungkan akun orang tua ke data siswa/anaknya.
3. **Fallback Presensi Manual oleh Guru**: Memungkinkan guru menandai kehadiran secara manual (Hadir, Sakit, Izin, Alpa) jika server, jaringan, atau kamera mengalami kendala.
4. **Pengawasan Jadwal & Mata Pelajaran**: Guru dapat melihat dan memverifikasi jadwal mengajar serta mata pelajaran aktif.
5. **Modul Pengelolaan Nilai**: Guru menginput nilai akademik yang terdiri dari **Tugas**, **UTS**, dan **UAS**, yang dapat dipantau langsung oleh orang tua siswa.

---

## 2. Aktor & Peran Pengguna (User Roles)

### Tabel Peran dan Kredensial Login

| Peran | Kredensial Login | Tanggung Jawab Utama | Platform Akses |
| :--- | :--- | :--- | :--- |
| **Admin Sekolah / TU** | Email / Username + Password | • Manajemen Akun Pengguna (Guru & Orang Tua).<br>• Manajemen data master siswa (foto wajah master), kelas, mata pelajaran, dan jadwal.<br>• Monitoring laporan presensi dan nilai sekolah. | Web Dashboard |
| **Guru / Pengajar** | **NUPTK** + Password | • Login cepat menggunakan NUPTK.<br>• Memfasilitasi scan wajah siswa di kelas (otomatis langsung hadir).<br>• **Input absensi manual** jika terjadi kendala teknis.<br>• Melihat jadwal mengajar aktif.<br>• **Menginput nilai (Tugas, UTS, UAS)**.<br>• Reset sandi mandiri via Gmail OTP jika lupa password. | Mobile App (Android/iOS) |
| **Orang Tua Murid** | **NIS / NISN Siswa** + Password | • Login mudah menggunakan NIS anak.<br>• Memantau status kehadiran harian anak secara *real-time*.<br>• Melihat jadwal pelajaran mingguan.<br>• **Melihat kartu nilai anak (Tugas, UTS, UAS)**.<br>• Reset sandi mandiri via Gmail OTP jika lupa password. | Mobile App (Android/iOS) |

---

## 3. Alur Proses Bisnis Utama

### 3.1. Alur Login & Lupa Kata Sandi (Gmail OTP)

```mermaid
sequenceDiagram
    autonumber
    actor User as Guru / Orang Tua
    participant App as Mobile App
    participant Server as Backend API
    participant Mail as Layanan Gmail (SMTP)
    participant DB as Database

    alt Skenario 1: Login Akun
        User->>App: Input NUPTK (Guru) atau NIS (Orang Tua) + Password
        App->>Server: POST /api/auth/login
        Server->>DB: Validasi kredensial
        Server-->>App: Login Sukses (Token Sesi)
    else Skenario 2: Lupa Kata Sandi (Reset via Gmail OTP)
        User->>App: Klik "Lupa Kata Sandi" -> Masukkan Gmail
        App->>Server: POST /api/auth/forgot-password (email)
        Server->>DB: Cek user & generate 6-digit kode OTP
        Server->>Mail: Kirim kode verifikasi ke Gmail pengguna
        Server-->>App: "Kode OTP dikirim ke Gmail Anda"
        User->>App: Input Kode OTP & Password Baru
        App->>Server: POST /api/auth/reset-password (email, otp, new_password)
        Server->>DB: Validasi OTP & perbarui password
        Server-->>App: "Password berhasil diperbarui!"
    end
```

---

### 3.2. Alur Absensi Wajah (Langsung Hadir) & Fallback Manual Guru

```mermaid
sequenceDiagram
    autonumber
    actor Siswa as Siswa
    participant App as Mobile App
    participant Server as Backend Server
    participant DB as Database
    actor Guru as Guru Pengajar
    actor Ortu as Orang Tua

    rect rgb(240, 248, 255)
    Note over Siswa, DB: Skenario Utama: Scan Wajah (Langsung Hadir)
    Siswa->>App: Arahkan wajah ke kamera
    App->>Server: Kirim frame wajah & ID jadwal aktif
    Server->>Server: Face matching dengan foto master siswa
    Server->>DB: Catat presensi: Status "HADIR" (Langsung)
    Server-->>App: Notifikasi Instan: "Ahmad Fauzi - HADIR" (Beep/Getar)
    Server->>Ortu: Push Notif: "Anak telah hadir di kelas"
    end

    rect rgb(255, 250, 240)
    Note over Guru, DB: Skenario Fallback: Input Manual Guru (Jika Server/Jaringan Bermasalah)
    Guru->>App: Buka menu Presensi Kelas (Jadwal Aktif)
    Guru->>App: Tandai status manual siswa (Hadir / Sakit / Izin / Alpa)
    App->>Server: Simpan absensi manual (metode: manual_teacher)
    Server->>DB: Perbarui data presensi kelas
    end
```

---

### 3.3. Alur Pengelolaan Nilai Siswa (Tugas, UTS, UAS)

```mermaid
sequenceDiagram
    autonumber
    actor Guru as Guru Pengajar
    participant App as Mobile/Web App Guru
    participant Server as Backend Server
    participant DB as Database
    actor Ortu as Orang Tua

    Guru->>App: Buka menu "Input Nilai Siswa"
    Guru->>App: Pilih Mata Pelajaran & Kelas yang diampu
    Guru->>App: Pilih Kategori Penilaian: Tugas / UTS / UAS
    Guru->>App: Masukkan skor nilai siswa (0 - 100) & catatan (opsional)
    App->>Server: POST /api/teacher/grades (subject_id, class_id, type, scores[])
    Server->>DB: Simpan nilai ke tabel GRADES
    Server-->>App: Respon sukses: "Nilai berhasil disimpan"
    Server->>Ortu: Pembaruan kartu hasil nilai anak di dashboard orang tua
```

---

## 4. Desain Struktur Data & Database (ERD)

```mermaid
erDiagram
    USERS ||--|| TEACHERS : "profil guru"
    USERS ||--|| PARENTS : "profil orang tua"
    
    CLASSES ||--o{ STUDENTS : "memiliki siswa"
    CLASSES ||--o{ SCHEDULES : "memiliki jadwal"
    SUBJECTS ||--o{ SCHEDULES : "dijadwalkan"
    TEACHERS ||--o{ SCHEDULES : "mengajar"

    PARENTS ||--o{ PARENT_STUDENTS : "wali"
    STUDENTS ||--o{ PARENT_STUDENTS : "anak"

    STUDENTS ||--o{ ATTENDANCES : "catatan absensi"
    SCHEDULES ||--o{ ATTENDANCES : "sesi absensi"

    STUDENTS ||--o{ GRADES : "memiliki nilai"
    SUBJECTS ||--o{ GRADES : "nilai mapel"
    TEACHERS ||--o{ GRADES : "input nilai"
    CLASSES ||--o{ GRADES : "nilai kelas"

    USERS ||--o{ PASSWORD_RESET_TOKENS : "token reset"

    USERS {
        int id PK
        string email UK "Gmail terdaftar"
        string username UK "NUPTK / NIS / Username Admin"
        string password
        string role "admin / teacher / parent"
        boolean is_active
    }

    PASSWORD_RESET_TOKENS {
        string email FK
        string token "6-digit OTP"
        timestamp created_at "Valid 10 menit"
    }

    TEACHERS {
        int id PK
        int user_id FK
        string nuptk UK "NUPTK untuk Login"
        string full_name
        string phone_number
    }

    PARENTS {
        int id PK
        int user_id FK
        string full_name
        string phone_number
    }

    CLASSES {
        int id PK
        string name
        string grade
        string academic_year
    }

    SUBJECTS {
        int id PK
        string name
        string code
    }

    STUDENTS {
        int id PK
        string nis UK "NIS untuk Login Orang Tua"
        string full_name
        int class_id FK
        string photo_url "Foto Referensi Master"
        text face_embedding "Vektor Fitur Wajah"
    }

    PARENT_STUDENTS {
        int parent_id FK
        int student_id FK
    }

    SCHEDULES {
        int id PK
        int class_id FK
        int subject_id FK
        int teacher_id FK
        string day_of_week
        time start_time
        time end_time
    }

    ATTENDANCES {
        int id PK
        int student_id FK
        int schedule_id FK
        date date
        time check_in_time
        string status "Hadir / Sakit / Izin / Alpa"
        string method "face_scan / manual_teacher"
        int input_by_teacher_id FK "ID Guru jika manual"
        string captured_photo_url "Foto Bukti Saat Scan Wajah"
        float confidence_score
    }

    GRADES {
        int id PK
        int student_id FK
        int subject_id FK
        int teacher_id FK
        int class_id FK
        string assessment_type "Tugas / UTS / UAS"
        string title "Judul Penilaian"
        float score "Skor 0 - 100"
        text teacher_notes "Catatan Evaluasi"
        date assessment_date
    }
```

---

## 5. Rincian Fitur Utama

1. **Sistem Login Spesifik & Lupa Password OTP**:
   - Guru login menggunakan **NUPTK** + password.
   - Orang Tua login menggunakan **NIS / NISN murid** + password.
   - Fitur pemulihan akun menggunakan **Gmail** dengan pengiriman **6-digit Kode Verifikasi (OTP)**.
2. **Manajemen Akun Guru & Orang Tua oleh Admin**:
   - Pembuatan akun, reset password, dan penautan orang tua dengan data siswa.
3. **Absensi Wajah Instan**:
   - Pemindaian kamera otomatis mengenali wajah siswa dan seketika berstatus **Hadir**.
4. **Fallback Presensi Manual Guru**:
   - Guru dapat menandai status manual jika terjadi kendala teknis pada server atau kamera.
5. **Pengelolaan Nilai (Tugas, UTS, UAS)**:
   - Guru menginput nilai Tugas, UTS, dan UAS. Orang tua dapat memantau kartu nilai anak di aplikasi.
6. **Verifikasi Jadwal & Mata Pelajaran**:
   - Guru dapat melihat jadwal mingguan dan memantau sesi kelas aktif.
