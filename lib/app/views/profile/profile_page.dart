import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../utils/app_colors.dart';
import 'profile_edit_row.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final authC = Get.find<AuthController>();
  final profileC = Get.find<ProfileController>();

  final _displayNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _isEditing = false;
  bool _isHydrated = false;

  void _startEditing() {
    setState(() {
      _isEditing = true;
    });
  }

  Future<void> _save() async {
    // Simpan dulu, baru lepas mode edit.
    // Ini mencegah stream menimpa text field sebelum Firestore commit selesai.
    final nextDisplayName = _displayNameCtrl.text;
    final nextAddress = _addressCtrl.text;
    final nextPhone = _phoneCtrl.text;

    profileC.displayName.value = nextDisplayName;
    profileC.address.value = nextAddress;
    profileC.phone.value = nextPhone;

    await profileC.saveProfile();

    setState(() {
      _isEditing = false;
      _isHydrated = true;
    });
  }

  @override
  void initState() {
    super.initState();
    // Tidak mengaktifkan edit saat textfield berubah.
    // Edit hanya diaktifkan melalui tombol.
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final email = authC.user.value?.email ?? '-';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : '?';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // TITLE
              Text(
                'Profil',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: 0.2,
                ),
              ),

              const SizedBox(height: 28),

              // PROFILE CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.buttonGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: Colors.white.withOpacity(0.25),
                      child: Text(
                        initial,
                        style: GoogleFonts.poppins(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // FORM
              Obx(() {
                final displayName = profileC.displayName.value;
                final address = profileC.address.value;
                final phone = profileC.phone.value;

                // Hydrate sekali saat data pertama kali tersedia.
                // Jangan bergantung pada kondisi isNotEmpty supaya nilai kosong pun bisa tersinkron.
                if (!_isHydrated) {
                  _displayNameCtrl.text = displayName;
                  _addressCtrl.text = address;
                  _phoneCtrl.text = phone;
                  _isHydrated = true;
                }

                // Saat mode view, sinkronkan ulang dari stream.
                if (!_isEditing && _isHydrated) {
                  if (_displayNameCtrl.text != displayName) {
                    _displayNameCtrl.text = displayName;
                  }
                  if (_addressCtrl.text != address) {
                    _addressCtrl.text = address;
                  }
                  if (_phoneCtrl.text != phone) {
                    _phoneCtrl.text = phone;
                  }
                }

                return Column(
                  children: [
                    ProfileEditRow(
                      icon: Icons.person_outline,
                      label: 'Nama Pengguna',
                      controller: _displayNameCtrl,
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 14),
                    ProfileEditRow(
                      icon: Icons.location_on_outlined,
                      label: 'Alamat',
                      controller: _addressCtrl,
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 14),
                    ProfileEditRow(
                      icon: Icons.phone_outlined,
                      label: 'No HP',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      enabled: _isEditing,
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: profileC.isLoading.value
                            ? null
                            : () async {
                                if (!_isEditing) {
                                  _startEditing();
                                  return;
                                }
                                await _save();
                              },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: profileC.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Simpan' : 'edit profil',
                                style: GoogleFonts.dmSans(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 22),

              // LOG OUT
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: authC.logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(
                    'Log out',
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.red.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
