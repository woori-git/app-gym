# Absensi Gym Karyawan: versi Firebase

Paket ini berisi aplikasi Absensi Gym Karyawan yang siap dipasang di Firebase (paket gratis/Spark):

- **Firebase Hosting**: tempat aplikasinya, dengan alamat `https://PROJECT-ID.web.app`
- **Firebase Authentication**: login username dan password setiap pengguna
- **Cloud Firestore**: data absensi, karyawan, pengaturan, akun, dan foto (foto otomatis dikecilkan)
- **Aturan keamanan** (`firestore.rules`): peran Super Admin, Admin dan Staff dikunci di server

## Isi folder

| File | Fungsi |
|---|---|
| `public/index.html` | Aplikasinya (semua fitur: absen, trainer, foto, laporan, karyawan, pengaturan, 3 bahasa) |
| `public/firebase-config.js` | **Wajib diisi** dengan konfigurasi project Anda |
| `public/logo.png` | Logo Woori Consulting |
| `firestore.rules` | Aturan keamanan database |
| `firebase.json`, `.firebaserc`, `firestore.indexes.json` | Pengaturan deploy |

## Langkah pemasangan (sekali saja)

### 1. Siapkan komputer
1. Pasang **Node.js** versi LTS dari https://nodejs.org
2. Buka Command Prompt atau Terminal, lalu jalankan:
   ```
   npm install -g firebase-tools
   firebase login
   ```
   Login dengan akun Google yang memiliki project Firebase Anda.

### 2. Siapkan project di Firebase Console (https://console.firebase.google.com)
1. Buka project Anda.
2. **Authentication**: menu *Build → Authentication → Get started → Sign-in method → Email/Password → Enable → Save*.
   (Aplikasi memakai username; di belakang layar username diubah menjadi alamat `username@users.absensi-gym.app`, jadi tidak perlu email asli.)
3. **Firestore**: menu *Build → Firestore Database → Create database*. Pilih lokasi **asia-southeast2 (Jakarta)** dan mode **Production**.
4. **Konfigurasi web**: *Project settings* (ikon gerigi) → *General* → bagian *Your apps* → klik ikon **</>** (Web) → beri nama, misalnya "Absensi Gym" → *Register app*.
   Salin isi `firebaseConfig` yang muncul.

### 3. Isi konfigurasi
1. Buka `public/firebase-config.js`, lalu ganti semua nilainya dengan `firebaseConfig` dari langkah 2.4.
2. Buka `.firebaserc`, lalu ganti `PROJECT-ID` dengan **Project ID** Anda (terlihat di *Project settings → General*).

### 4. Deploy
Di dalam folder ini jalankan:
```
firebase deploy --only firestore:rules,hosting
```
Setelah selesai, terminal menampilkan alamat aplikasinya, misalnya `https://PROJECT-ID.web.app`.

### 5. Buat akun Super Admin dan impor karyawan (langsung setelah deploy)
1. Buka alamat aplikasi. Akan muncul layar **"Buat akun Super Admin"**.
2. Isi nama, username dan password. **Lakukan segera**, karena sampai akun pertama dibuat, siapa pun yang membuka alamat itu bisa membuatnya.
3. Buka **Pengaturan → 7. Karyawan → Impor karyawan (JSON)**, lalu pilih file **`karyawan-awal.json`** (dikirim terpisah, tidak ada di dalam paket ini). 71 karyawan akan masuk ke database.
4. Tambahkan Admin dan Staff di **Pengaturan → 8. Akun pengguna → + Tambah pengguna**.

> **Data karyawan tidak disimpan di dalam aplikasi.** Nama dan NIK hanya ada di Firestore dan hanya bisa dibaca setelah login. Simpan `karyawan-awal.json` di tempat aman dan **jangan upload ke GitHub**.

## Hak akses tiap peran

| Fitur | Super Admin | Admin | Staff |
|---|:-:|:-:|:-:|
| Absen latihan, pilih trainer & jenis latihan, unggah foto | ✓ | ✓ | ✓ |
| Lihat laporan & unduh rekap | ✓ | ✓ | ✓ |
| Hapus sesi & foto | ✓ | ✓ | – |
| Kelola karyawan, departemen, jam sesi, trainer, jenis latihan, perusahaan | ✓ | ✓ | – |
| Tambah/ubah/nonaktifkan pengguna, waktu kunci otomatis | ✓ | – | – |
| Ganti password sendiri | ✓ | ✓ | ✓ |

Aturan ini dicek oleh server Firestore, bukan hanya disembunyikan di tampilan.

## Catatan penting

- **Lupa password**: di paket gratis, password orang lain tidak bisa direset dari aplikasi. Nonaktifkan akunnya, lalu buat akun baru dengan username lain. Setiap pengguna bisa mengganti password-nya sendiri di **Pengaturan → Password saya**.
- **Login per tab**: login berlaku sampai tab/browser ditutup, dan terkunci otomatis setelah tidak dipakai (default 15 menit, bisa diubah Super Admin).
- **Foto**: foto dikecilkan otomatis (sekitar 100–300 KB per foto) dan disimpan di Firestore, karena paket gratis tidak memakai Firebase Storage. PDF maksimal 700 KB.
- **Kuota paket gratis**: Firestore gratis kira-kira 1 GB data, 50.000 baca dan 20.000 tulis per hari (cek angka terbaru di https://firebase.google.com/pricing). Aplikasi hanya memuat absensi 12 bulan terakhir supaya hemat kuota.
- **Data terpisah**: data di versi Firebase ini terpisah dari aplikasi di claude.ai. Versi ini dimulai dari kosong dengan 71 karyawan dari Excel.

## Hubungkan ke GitHub (deploy otomatis)

Setelah langkah ini, setiap kali Anda mengubah file lalu push ke branch `main`, GitHub otomatis men-deploy aplikasi dan aturan keamanan ke Firebase. Workflow-nya sudah ada di `.github/workflows/deploy.yml`.

### A. Buat repository dan upload kode
1. Di https://github.com/new buat repository baru, misalnya `absensi-gym`. Pilih **Private**, dan jangan centang README atau .gitignore.
2. Pastikan `public/firebase-config.js` dan `.firebaserc` sudah diisi (langkah 3 di atas). Konfigurasi web Firebase memang dirancang untuk publik, jadi aman di-commit. Keamanan data dijaga oleh `firestore.rules`.
3. Di folder ini jalankan (ganti `USERNAME`):
   ```
   git init
   git add .
   git commit -m "Absensi Gym Karyawan"
   git branch -M main
   git remote add origin https://github.com/USERNAME/absensi-gym.git
   git push -u origin main
   ```
   Tanpa Git? Di halaman repository klik **uploading an existing file**, lalu seret semua isi folder ini (termasuk folder `.github`).

### B. Buat kunci service account untuk GitHub
1. Buka https://console.cloud.google.com/iam-admin/serviceaccounts dan pilih project Firebase Anda.
2. **Create service account**, beri nama `github-deploy`.
3. Beri peran (role) berikut: **Firebase Hosting Admin**, **Firebase Rules Admin**, dan **Service Usage Consumer**. Atau cukup **Firebase Admin** jika ingin lebih sederhana.
4. Buka service account itu → tab **Keys** → **Add key → Create new key → JSON**. File JSON akan terunduh.
   **Jangan pernah meng-commit file ini ke GitHub.**

### C. Simpan kunci dan Project ID di GitHub
Di repository: **Settings → Secrets and variables → Actions**.
1. Tab **Secrets → New repository secret**
   - Name: `FIREBASE_SERVICE_ACCOUNT`
   - Secret: tempel **seluruh isi** file JSON dari langkah B.4
2. Tab **Variables → New repository variable**
   - Name: `FIREBASE_PROJECT_ID`
   - Value: Project ID Firebase Anda
3. Setelah tersimpan, hapus file JSON dari komputer Anda.

### D. Jalankan deploy pertama
Buka tab **Actions** di repository → **Deploy ke Firebase** → **Run workflow**. Tunggu sampai centang hijau, lalu buka `https://PROJECT-ID.web.app`.

Selanjutnya cukup edit file (misalnya `public/index.html`) lalu push ke `main`: deploy berjalan otomatis. Kalau gagal, buka tab **Actions** untuk melihat pesan errornya.

## Memperbarui aplikasi (manual)
Jika `public/index.html` diganti dengan versi baru, cukup jalankan lagi:
```
firebase deploy --only hosting
```
Jika `firestore.rules` diubah:
```
firebase deploy --only firestore:rules
```

## Alternatif: pakai GitHub Pages (tanpa service account)

Jika repository memakai GitHub Pages, aplikasinya bisa langsung dibuka dari GitHub:

1. Upload isi paket ini ke repository (struktur folder harus sama, termasuk `index.html` di luar dan `public/` di dalam).
2. Firebase Console → **Authentication → Settings → Authorized domains → Add domain** → isi `USERNAME.github.io` (misalnya `woori-git.github.io`).
3. Firebase Console → **Firestore → Rules** → hapus isinya, tempel seluruh isi file `firestore.rules`, lalu klik **Publish**.
4. Buka `https://USERNAME.github.io/NAMA-REPO/` → buat akun Super Admin → impor `karyawan-awal.json`.
5. Karena tidak memakai Firebase Hosting, matikan workflow deploy: tab **Actions → Deploy ke Firebase → ⋯ → Disable workflow**.

Setiap kali aturan di `firestore.rules` diubah, ulangi langkah 3.
