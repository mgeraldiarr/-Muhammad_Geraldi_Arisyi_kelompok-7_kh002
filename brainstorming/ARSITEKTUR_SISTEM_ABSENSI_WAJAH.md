# Dokumen Arsitektur Sistem (System Architecture Document)
## Sistem Absensi Wajah, Verifikasi Guru, dan Penilaian Siswa (SMP & SMA)

Dokumen ini mendokumentasikan spesifikasi teknis arsitektur perangkat lunak, desain database relasional, pipeline pemrosesan *face recognition*, kontrak REST API, serta arsitektur keamanan sistem.

---

## 1. Arsitektur Tingkat Tinggi (High-Level Architecture)

Sistem dirancang menggunakan arsitektur **Client-Server Terpusat (Centralized Hub)** dengan pola RESTful API:

```mermaid
flowchart TD
    subgraph Client_Layer["📱 Client Layer"]
        GuruApp["Flutter Mobile App<br>(Peran: Guru / Pengajar)<br>• Login NUPTK<br>• Camera ML Kit Face Scan<br>• Presensi Manual & Nilai"]
        OrtuApp["Flutter Mobile App<br>(Peran: Orang Tua Murid)<br>• Login NIS Murid<br>• Live Dashboard Kehadiran<br>• Kartu Nilai (Tugas/UTS/UAS)"]
        AdminWeb["Web Dashboard (TU)<br>(FilamentPHP / Blade)<br>• Import Excel Siswa & Guru<br>• Registrasi Foto Wajah Master<br>• Kelola Jadwal & Laporan"]
    end

    subgraph API_Gateway["🛡️ API Gateway & Middleware (Laravel)"]
        Sanctum["Laravel Sanctum<br>(Bearer Token Auth)"]
        Throttle["Rate Limiter & OTP Protection"]
    end

    subgraph Service_Layer["⚙️ Application & Service Layer"]
        AuthService["Authentication & OTP Service"]
        ImportService["Bulk Excel Import Service (Maatwebsite)"]
        AttendanceService["Attendance & Verification Engine"]
        GradeService["Academic Grading Engine"]
        FaceService["Face Embedding & Matching Service"]
    end

    subgraph Data_Storage["🗄️ Database & Cloud Services"]
        MySQL[("MySQL Relational Database<br>(XAMPP / Port 3306)")]
        GmailSMTP["Google Gmail SMTP<br>(OTP Verification Mailer)"]
        FCM["Firebase Cloud Messaging<br>(Push Notification)"]
        Storage["Local / S3 Storage<br>(Foto Master & Bukti Absensi)"]
    end

    GuruApp -- "HTTPS / JSON API" --> Sanctum
    OrtuApp -- "HTTPS / JSON API" --> Sanctum
    AdminWeb -- "Internal Request" --> Service_Layer

    Sanctum --> Throttle --> Service_Layer
    Service_Layer <--> MySQL
    AuthService --> GmailSMTP
    AttendanceService --> FCM
    GradeService --> FCM
    FaceService <--> Storage
```

---

## 2. Rincian Tumpukan Teknologi (Technology Stack)

| Lapisan (Layer) | Teknologi / Library | Fungsi Utama |
| :--- | :--- | :--- |
| **Mobile Frontend** | **Flutter (Dart 3)** | Aplikasi multi-role (Guru & Orang Tua) untuk Android & iOS. |
| **On-Device Vision** | `google_mlkit_face_detection` | Mendeteksi wajah secara *real-time* di layar kamera HP. |
| **Face Feature Vector** | `tflite_flutter` (MobileFaceNet) | Ekstraksi 192/512 vektor embedding wajah untuk *instant matching*. |
| **Backend Framework** | **Laravel 11 / 12 (PHP 8.5)** | Penyedia REST API dan logika bisnis sistem terpusat. |
| **Web Admin Panel** | **FilamentPHP v3** | Dashboard admin elegan untuk manajemen data master dan import Excel. |
| **Excel Parser** | `maatwebsite/excel` | Pemrosesan bulk import data guru, siswa, dan orang tua. |
| **Database** | **MySQL (XAMPP)** | Database relasional untuk menyimpan 11 tabel berelasi. |
| **Email Service** | **Gmail SMTP (PHPMailer / Symfony Mailer)** | Pengiriman kode OTP 6-digit untuk pemulihan kata sandi. |
| **Notifikasi Real-Time** | **Firebase Cloud Messaging (FCM)** | Push notification otomatis ke HP orang tua. |

---

## 3. Desain Skema Database (Database Schema & ERD)

```mermaid
erDiagram
    USERS ||--|| TEACHERS : "profil"
    USERS ||--|| PARENTS : "profil"
    USERS ||--o{ PASSWORD_RESET_TOKENS : "token"

    CLASSES ||--o{ STUDENTS : "berisi"
    CLASSES ||--o{ SCHEDULES : "dijadwalkan"
    SUBJECTS ||--o{ SCHEDULES : "terdaftar pada"
    TEACHERS ||--o{ SCHEDULES : "mengajar pada"

    PARENTS ||--o{ PARENT_STUDENTS : "wali dari"
    STUDENTS ||--o{ PARENT_STUDENTS : "anak dari"

    STUDENTS ||--o{ ATTENDANCES : "memiliki riwayat"
    SCHEDULES ||--o{ ATTENDANCES : "sesi absensi"
    TEACHERS ||--o{ ATTENDANCES : "pencatat manual"

    STUDENTS ||--o{ GRADES : "memperoleh"
    SUBJECTS ||--o{ GRADES : "mata pelajaran"
    TEACHERS ||--o{ GRADES : "pemberi nilai"
    CLASSES ||--o{ GRADES : "kelas penilaian"

    USERS {
        bigint id PK
        string email UK "Gmail terdaftar"
        string username UK "NUPTK / NIS / Admin"
        string password "Bcrypt Hash"
        enum role "admin, teacher, parent"
        boolean is_active "Default true"
        timestamps created_at_updated_at
    }

    PASSWORD_RESET_TOKENS {
        string email FK
        string token "6-digit OTP"
        timestamp expires_at "Valid 10 menit"
        boolean is_used "Default false"
    }

    TEACHERS {
        bigint id PK
        bigint user_id FK
        string nuptk UK "16 digit NUPTK"
        string full_name
        string phone_number
        timestamps created_at_updated_at
    }

    PARENTS {
        bigint id PK
        bigint user_id FK
        string full_name
        string phone_number
        timestamps created_at_updated_at
    }

    CLASSES {
        bigint id PK
        string name "Contoh: 8-A"
        string grade "7, 8, 9, 10, 11, 12"
        string academic_year "Contoh: 2026/2027"
    }

    SUBJECTS {
        bigint id PK
        string name "Contoh: Matematika"
        string code "Contoh: MTK-01"
    }

    STUDENTS {
        bigint id PK
        string nis UK "Nomor Induk Siswa"
        string full_name
        date birth_date "Tanggal Lahir (DD-MM-YYYY)"
        bigint class_id FK
        string photo_url "Foto Referensi Master"
        text face_embedding "Vektor Fitur Wajah (JSON)"
        boolean is_active
        timestamps created_at_updated_at
    }

    PARENT_STUDENTS {
        bigint parent_id FK
        bigint student_id FK
    }

    SCHEDULES {
        bigint id PK
        bigint class_id FK
        bigint subject_id FK
        bigint teacher_id FK
        enum day_of_week "Senin, Selasa, Rabu, Kamis, Jumat, Sabtu"
        time start_time
        time end_time
    }

    ATTENDANCES {
        bigint id PK
        bigint student_id FK
        bigint schedule_id FK
        date date
        time check_in_time
        enum status "Hadir, Sakit, Izin, Alpa"
        enum method "face_scan, manual_teacher"
        bigint input_by_teacher_id FK "Nullable"
        string captured_photo_url "Foto Bukti Wajah"
        float confidence_score "Tingkat Kemiripan (0-1.0)"
        timestamps created_at_updated_at
    }

    GRADES {
        bigint id PK
        bigint student_id FK
        bigint subject_id FK
        bigint teacher_id FK
        bigint class_id FK
        enum assessment_type "Tugas, UTS, UAS"
        string title "Contoh: Tugas 1 Aljabar"
        decimal score "Nilai 0.00 - 100.00"
        text teacher_notes "Catatan Evaluasi Guru"
        date assessment_date
        timestamps created_at_updated_at
    }
```

---

## 4. Pipeline Pengenalan Wajah (Face Recognition Pipeline)

```mermaid
flowchart LR
    A["Camera Stream<br>(30 FPS)"] --> B["Google ML Kit<br>Face Detection"]
    B -- "Face Bounding Box Found" --> C["Crop & Align<br>(112x112 px)"]
    C --> D["TFLite Model<br>(MobileFaceNet)"]
    D -- "Ekstraksi 192/512 Float Vektor" --> E["Cosine Similarity Matching<br>vs Master Embedding"]
    E -- "Score >= 0.80 (Cocok)" --> F["Status: LANGSUNG HADIR<br>(Audio Beep & API Sync)"]
    E -- "Score < 0.80" --> G["Ignore / Coba Frame Berikutnya"]
```

* **Perhitungan Kemiripan:**
  $$\text{Cosine Similarity} = \frac{\mathbf{A} \cdot \mathbf{B}}{\|\mathbf{A}\| \|\mathbf{B}\|}$$
  Jika nilai kemiripan $\ge 0.80$ (80%), maka siswa dinyatakan terverifikasi identitasnya.

---

## 5. Kontrak REST API Utama (Key API Endpoints)

### 5.1. Autentikasi & Reset Password
* `POST /api/auth/teacher/login`: Login Guru menggunakan `{ nuptk, password }`.
* `POST /api/auth/parent/login`: Login Orang Tua menggunakan `{ nis, password }`.
* `POST /api/auth/forgot-password`: Permohonan OTP menggunakan `{ email }`.
* `POST /api/auth/reset-password`: Reset sandi menggunakan `{ email, otp_code, new_password }`.

### 5.2. Presensi & Monitoring
* `POST /api/attendance/face-scan`: Sinkronisasi presensi hasil scan wajah `{ student_id, schedule_id, confidence, captured_photo }`.
* `POST /api/teacher/attendance/manual`: Input presensi manual guru `{ schedule_id, attendances: [{ student_id, status }] }`.
* `GET /api/teacher/attendance/session`: Mengambil rekap sesi aktif saat ini.
* `GET /api/parent/student-status`: Mengambil status kehadiran anak hari ini beserta riwayat per mata pelajaran.

### 5.3. Nilai Siswa (Tugas, UTS, UAS)
* `GET /api/teacher/grades`: Mengambil data nilai per kelas dan mata pelajaran.
* `POST /api/teacher/grades`: Menyimpan / memperbarui nilai `{ class_id, subject_id, assessment_type, title, scores: [{ student_id, score, notes }] }`.
* `GET /api/parent/student-grades`: Mengambil kartu nilai akademik anak (Tugas, UTS, UAS).

---

## 6. Arsitektur Keamanan (Security Architecture)

1. **Autentikasi Token (Sanctum):** Setiap sesi login menghasilkan token otentikasi unik yang disimpan di *Encrypted SharedPreferences* pada mobile.
2. **Perlindungan OTP:**
   * Masa berlaku kode OTP dibatasi maksimal **10 menit**.
   * Setelah 3 kali percobaan salah berturut-turut, OTP langsung dibatalkan (*Invalidated*).
3. **Pencegahan Double-Scan:**
   * Di tingkat database, terdapat aturan *Unique Index* `(student_id, schedule_id, date)` untuk memastikan 1 siswa tidak bisa terabsen dua kali pada jam pelajaran yang sama.
