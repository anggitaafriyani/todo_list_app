- [x] Analisis repo & alur profil (controller/service/model/view)

- [x] Identifikasi masalah potensial: hydration/sync controller di ProfilePage bergantung `isNotEmpty` dan bisa bentrok saat save
- [x] Edit `lib/app/views/profile/profile_page.dart`: perbaiki hydration/sync controller dari stream agar deterministik
- [x] Edit `ProfilePage` agar saat proses save tidak ada overwrite sebelum data Firestore refresh

- [x] Jalankan aplikasi / quick test: edit profil → simpan → buka ulang profil


