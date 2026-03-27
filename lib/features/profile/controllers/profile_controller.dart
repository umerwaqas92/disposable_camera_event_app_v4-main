import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

class ProfileController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final Rxn<UserProfile> profile = Rxn<UserProfile>();
  final RxBool isLoading = false.obs;
  final RxBool autoSaveToRoll = true.obs;
  final RxBool flashDefaultOn = false.obs;

  final RxInt eventCount = 0.obs;
  final RxInt photoCount = 0.obs;
  final RxInt rollCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshData();
  }

  Future<void> refreshData() async {
    await Future.wait([fetchProfile(), fetchStats()]);
  }

  Future<void> fetchProfile() async {
    final user = _supabaseService.currentUser;
    if (user == null) return;

    try {
      isLoading.value = true;
      final result = await _supabaseService.getProfile(user.id);
      profile.value = result;
    } catch (e) {
      print('Error fetching profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchStats() async {
    final user = _supabaseService.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch Event Count (Events where user is host)
      final events = await _supabaseService.getHostEvents(user.id);
      eventCount.value = events.length;

      // 2. Fetch Photo Count (Total photos by user)
      final photos = await _supabaseService.getUserPhotos(user.id);
      photoCount.value = photos.length;

      // 3. Fetch Roll Count (Unique events user has participated in)
      final rolls = await _supabaseService.getUserRolls(user.id);
      rollCount.value = rolls.length;
    } catch (e) {
      print('Error fetching stats: $e');
    }
  }

  String get displayName {
    if (profile.value?.fullName != null &&
        profile.value!.fullName!.isNotEmpty) {
      return profile.value!.fullName!;
    }
    return _supabaseService.currentUser?.email?.split('@')[0] ?? 'User';
  }

  String get email => _supabaseService.currentUser?.email ?? '';
  String? get avatarUrl => profile.value?.avatarUrl;

  // Profile Picture Management
  Future<void> uploadProfilePicture() async {
    try {
      // Show image source selection dialog
      final XFile? pickedFile = await _showImageSourceDialog();
      if (pickedFile == null) return;

      isLoading.value = true;
      final file = File(pickedFile.path);

      // Upload the image
      final userId = _supabaseService.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      debugPrint(
        '[ProfileController] Uploading profile picture for user: $userId',
      );
      final avatarUrlString = await _supabaseService.uploadProfilePicture(
        userId,
        file,
      );
      debugPrint(
        '[ProfileController] Upload successful. New URL: $avatarUrlString',
      );

      // Update local profile or fetch it if it was null
      if (profile.value != null) {
        profile.value = UserProfile(
          id: profile.value!.id,
          email: profile.value!.email,
          fullName: profile.value!.fullName,
          avatarUrl: avatarUrlString,
          createdAt: profile.value!.createdAt,
        );
        profile.refresh();
      } else {
        await fetchProfile();
      }

      SnackbarHelper.success(
          'Success', 'Profile picture updated successfully');
    } catch (e, st) {
      debugPrint('[ProfileController] Error uploading profile picture: $e');
      debugPrint(st.toString());
      SnackbarHelper.error(
          'Error', 'Failed to upload profile picture. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<XFile?> _showImageSourceDialog() async {
    return await Get.bottomSheet<XFile?>(
      Container(
        padding: const EdgeInsets.only(
          left: 16,
          top: 16,
          right: 16,
          bottom: 32,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Choose Image Source',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            // Options
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text(
                'Gallery',
                style: TextStyle(color: Colors.black87),
              ),
              onTap: () async {
                final image = await _supabaseService.pickImageFromGallery();
                Get.back(result: image);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text(
                'Camera',
                style: TextStyle(color: Colors.black87),
              ),
              onTap: () async {
                final image = await _supabaseService.pickImageFromCamera();
                Get.back(result: image);
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  // Account Deletion
  Future<void> deleteAccount() async {
    try {
      final confirmed = await _showDeleteConfirmationDialog();
      if (!confirmed) return;

      isLoading.value = true;

      final userId = _supabaseService.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabaseService.deleteAccount(userId);

      Get.offAllNamed('/welcome'); // Navigate to welcome screen
      SnackbarHelper.success('Success', 'Account deleted successfully');
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to delete account. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> _showDeleteConfirmationDialog() async {
    final completer = Completer<bool>();

    await Get.bottomSheet(
      Container(
        padding: const EdgeInsets.only(
          left: 16,
          top: 16,
          right: 16,
          bottom: 32,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Delete Account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Content
            const Text(
              'Are you sure you want to delete your account? This action cannot be undone and will permanently delete all your events, photos, and data.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Buttons
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Get.back();
                      completer.complete(false);
                    },
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Get.back();
                      completer.complete(true);
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );

    return completer.future;
  }
}
