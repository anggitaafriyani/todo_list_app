1) Telah dianalisis flow profile: ProfilePage -> ProfileController -> ProfileService -> Firestore.
2) Temuan bug utama: ProfileController.onInit langsung return jika `authC.currentUserId` masih kosong (auth state belum siap), sehingga stream profile tidak pernah tersubscribe.
3) Plan implement: perbaiki ProfileController agar subscribe stream berdasarkan perubahan auth user (listen ke auth state), sehingga profile selalu ter-load setelah login.
4) Update file: lib/app/controllers/profile_controller.dart.
5) Validasi: hot restart, tes simpan profil, dan cek Firestore doc `user_profiles/{uid}` terupdate.
