import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../models/user_profile_model.dart';
import '../services/profile_service.dart';
import '../utils/app_notifier.dart';
import './auth_controller.dart';

class ProfileController extends GetxController {
  final AuthController authC = Get.find<AuthController>();
  final ProfileService _profileService = ProfileService();

  final Rxn<UserProfileModel> profile = Rxn<UserProfileModel>();
  final RxBool isLoading = false.obs;

  // Editable fields
  final RxString displayName = ''.obs;
  final RxString address = ''.obs;
  final RxString phone = ''.obs;
  final RxString photoUrl = ''.obs;

  StreamSubscription<UserProfileModel?>? _profileSub;

  void _bindProfile(String uid) {
    // prevent multiple listeners
    _profileSub?.cancel();

    _profileSub = _profileService.streamProfile(uid).listen((p) {
      profile.value = p;
      displayName.value = p?.displayName ?? '';
      address.value = p?.address ?? '';
      phone.value = p?.phone ?? '';
      photoUrl.value = p?.photoUrl ?? '';
    });
  }

  @override
  void onInit() {
    super.onInit();

    // Auth state bisa belum siap saat controller init.
    // Ikuti perubahan auth untuk memastikan uid selalu tersedia.
    ever(authC.user, (user) {
      final uid = user?.uid ?? '';

      if (uid.isEmpty) {
        _profileSub?.cancel();
        _profileSub = null;
        profile.value = null;
        displayName.value = '';
        address.value = '';
        phone.value = '';
        photoUrl.value = '';
        return;
      }
      _bindProfile(uid);
    });
  }

  @override
  void onClose() {
    _profileSub?.cancel();
    _profileSub = null;
    super.onClose();
  }

  Future<void> saveProfile() async {
    final uid = authC.currentUserId;
    if (uid.isEmpty) {
      AppNotifier.showError('Error', 'UID user tidak ditemukan');
      return;
    }

    try {
      isLoading.value = true;
      await _profileService.upsertProfile(
        uid: uid,
        displayName: displayName.value.trim(),
        address: address.value.trim(),
        phone: phone.value.trim(),
        photoUrl: photoUrl.value.trim(),
      );
      AppNotifier.showSuccess('Berhasil', 'Profil berhasil diperbarui');
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('saveProfile error: $e');
      }
      AppNotifier.showError('Error', 'Gagal menyimpan profil: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
