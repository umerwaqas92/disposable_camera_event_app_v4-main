import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/models/local_photo_model.dart';
import '../../../data/repositories/local_photo_repository.dart';
import '../../../data/repositories/supabase_service.dart';
import '../controllers/host_dashboard_controller.dart';
import '../../../shared/utils/snackbar_helper.dart';

class HostPhotoReviewController extends GetxController {
  final LocalPhotoRepository _localRepo = Get.find<LocalPhotoRepository>();
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  // Event
  final Rx<EventModel?> event = Rx<EventModel?>(null);

  // Photos grouped by folder
  final photosByFolder = <String?, List<LocalPhotoModel>>{}.obs;

  // Folder data
  final RxList<FolderModel> folders = <FolderModel>[].obs;

  // Total photo count
  final RxInt totalPhotoCount = 0.obs;

  // Upload state
  final RxBool isUploading = false.obs;
  final RxInt uploadProgress = 0.obs;
  final RxString uploadStatus = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadEvent();
  }

  @override
  void onClose() {
    photosByFolder.clear();
    super.onClose();
  }

  Future<void> _loadEvent() async {
    try {
      final args = Get.arguments as Map<String, dynamic>?;
      if (args == null || !args.containsKey('eventId')) {
        throw Exception('Event ID not provided');
      }

      final eventId = args['eventId'] as String;
      event.value = await _supabaseService.getEvent(eventId);

      // Load folders and local photos in parallel
      await Future.wait([_loadFolders(), _loadLocalPhotos()]);

      _updateTotalCount();
    } catch (e, st) {
      debugPrint('[HostPhotoReviewController] Error loading event: $e');
      debugPrint(st.toString());
      SnackbarHelper.error('Error', 'Failed to load event. Please try again.');
      Get.back();
    }
  }

  Future<void> _loadFolders() async {
    if (event.value == null) return;

    try {
      folders.value = await _supabaseService.getEventFolders(event.value!.id);
    } catch (e, st) {
      debugPrint('[HostPhotoReviewController] Error loading folders: $e');
      debugPrint(st.toString());
    }
  }

  Future<void> _loadLocalPhotos() async {
    if (event.value == null) return;

    try {
      final grouped = await _localRepo.getLocalPhotos(event.value!.id);
      photosByFolder.assignAll(grouped);
    } catch (e, st) {
      debugPrint('[HostPhotoReviewController] Error loading local photos: $e');
      debugPrint(st.toString());
    }
  }

  void _updateTotalCount() {
    totalPhotoCount.value = photosByFolder.values.fold(
      0,
      (sum, list) => sum + list.length,
    );
  }

  String getFolderName(String? folderId) {
    if (folderId == null) return 'General';
    final folder = folders.firstWhereOrNull((f) => f.id == folderId);
    return folder?.name ?? 'General';
  }

  int getFolderCount(String folderId) {
    return photosByFolder[folderId]?.length ?? 0;
  }

  Future<void> deletePhoto(LocalPhotoModel photo) async {
    try {
      await _localRepo.deletePhoto(photo.eventId, photo.id);

      // Remove from list
      final list = photosByFolder[photo.folderId];
      if (list != null) {
        list.remove(photo);
        if (list.isEmpty) {
          photosByFolder.remove(photo.folderId);
        }
      }

      _updateTotalCount();

      SnackbarHelper.success(
        'Photo Deleted',
        'Photo removed from review',
      );
    } catch (e, st) {
      debugPrint('[HostPhotoReviewController] Error deleting photo: $e');
      debugPrint(st.toString());
      SnackbarHelper.error('Error', 'Failed to delete photo. Please try again.');
    }
  }

  Future<void> uploadAllPhotos() async {
    if (event.value == null) return;

    final allPhotos = photosByFolder.values.expand((e) => e).toList();
    if (allPhotos.isEmpty) {
      SnackbarHelper.warning(
        'No Photos',
        'No photos to upload',
      );
      return;
    }

    isUploading.value = true;
    uploadStatus.value = 'Preparing upload...';

    int uploaded = 0;
    final total = allPhotos.length;

    try {
      for (final photo in allPhotos) {
        try {
          uploadStatus.value = 'Uploading photo ${uploaded + 1} of $total';

          // 1. Upload to Supabase storage
          final file = File(photo.localPath);
          final userId = _supabaseService.currentUser?.id ?? '';

          await _supabaseService.uploadPhoto(
            eventId: photo.eventId,
            userId: userId,
            file: file,
            folderId: photo.folderId,
          );

          // 2. Update progress
          uploaded++;
          uploadProgress.value = ((uploaded / total) * 100).toInt();
        } catch (e) {
          debugPrint(
            '[HostPhotoReviewController] Failed to upload ${photo.id}: $e',
          );
          // Continue with next photo
        }
      }

      // 3. Clean up local files
      await _localRepo.clearEventPhotos(event.value!.id);

      // 4. Refresh dashboard count and reload data
      if (Get.isRegistered<HostDashboardController>()) {
        final dashboard = Get.find<HostDashboardController>();
        await dashboard.refreshCounts(event.value!.id);
        await dashboard
            .fetchEvents(); // Reload events to get updated photo counts
      }

      // 5. Show success
      SnackbarHelper.success(
        'Upload Complete',
        '$uploaded photo${uploaded == 1 ? '' : 's'} uploaded to ${event.value!.name}',
      );

      // 6. Navigate back to dashboard (clear all screens above)
      Get.offAllNamed(AppRoutes.hostDashboard);
    } catch (e, st) {
      debugPrint('[HostPhotoReviewController] Error uploading photos: $e');
      debugPrint(st.toString());
      SnackbarHelper.error(
        'Upload Error',
        'Upload failed. Please check your connection and try again.',
      );
    } finally {
      isUploading.value = false;
    }
  }
}
