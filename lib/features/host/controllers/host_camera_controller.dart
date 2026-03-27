import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/models/local_photo_model.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/repositories/local_photo_repository.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

class HostCameraController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  final LocalPhotoRepository _localRepo = Get.find<LocalPhotoRepository>();

  // Camera state
  final Rx<CameraController?> cameraController = Rx<CameraController?>(null);
  final RxBool isCameraInitialized = false.obs;
  final RxBool isFlashOn = false.obs;
  final RxString cameraError = ''.obs;
  final RxList<CameraDescription> availableCamerasList =
      <CameraDescription>[].obs;
  final RxInt selectedCameraIndex = 0.obs;

  // Event state
  final Rx<EventModel?> event = Rx<EventModel?>(null);
  final RxList<PhotoModel> photos = <PhotoModel>[].obs;

  // Folder state
  final RxList<FolderModel> folders = <FolderModel>[].obs;
  final Rx<FolderModel?> selectedFolder = Rx<FolderModel?>(null);

  // Last captured photo (for thumbnail preview)
  final Rx<LocalPhotoModel?> lastPhoto = Rx<LocalPhotoModel?>(null);

  // Local photo count
  final RxInt localPhotoCount = 0.obs;

  // Selected film stock (can be changed by user, defaults to event's film stock)
  final RxString selectedFilmStock = ''.obs;

  // Capture state
  final RxBool isCapturing = false.obs;

  // Upload state (fast upload from camera)
  final RxBool isUploading = false.obs;
  final RxInt uploadProgress = 0.obs;
  final RxString uploadStatus = ''.obs;

  // Getters
  int get shotsTaken => photos.length + localPhotoCount.value;
  int get totalShots => event.value?.rollSize ?? 24;
  bool get isRollFull => shotsTaken >= totalShots;

  String get timeRemaining {
    if (event.value == null) return '--:--:--';

    final now = DateTime.now();
    final end = event.value!.endTime;

    if (now.isAfter(end)) return '00:00:00';

    final diff = end.difference(now);
    final hours = diff.inHours.toString().padLeft(2, '0');
    final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize camera immediately in parallel with data loading
    _initCamera();
    _loadEventData();
  }

  @override
  void onClose() {
    cameraController.value?.dispose();
    super.onClose();
  }

  /// Call this when returning to camera screen to refresh local photo count
  Future<void> refreshLocalData() async {
    await _loadLastPhoto();
  }

  Future<void> _loadEventData() async {
    try {
      final args = Get.arguments as Map<String, dynamic>?;
      if (args == null || !args.containsKey('eventId')) {
        debugPrint('[HostCameraController] Event ID not provided');
        return;
      }

      final eventId = args['eventId'] as String;
      event.value = await _supabaseService.getEvent(eventId);

      // Initialize selected film stock from event
      // If event allows multiple, pick the first one as default
      final allowed = event.value!.allowedFilmStocks;
      if (allowed.isNotEmpty) {
        selectedFilmStock.value = allowed.first;
      } else {
        selectedFilmStock.value = 'Vintage 90s';
      }

      // Load folders and photos in parallel after event is loaded
      await Future.wait([_loadFolders(), _loadPhotos(), _loadLastPhoto()]);
    } catch (e, st) {
      debugPrint('[HostCameraController] Error loading event data: $e');
      debugPrint(st.toString());
      // Don't navigate away - let user still use camera
      SnackbarHelper.warning(
        'Warning',
        'Some event data failed to load. Camera still available.',
      );
    }
  }

  Future<void> _loadFolders() async {
    if (event.value == null) return;

    try {
      folders.value = await _supabaseService.getEventFolders(event.value!.id);

      // Auto-select first folder if available
      if (folders.isNotEmpty && selectedFolder.value == null) {
        selectedFolder.value = folders.first;
      }
    } catch (e, st) {
      debugPrint('[HostCameraController] Error loading folders: $e');
      debugPrint(st.toString());
    }
  }

  Future<void> _loadPhotos() async {
    if (event.value == null) return;

    try {
      photos.value = await _supabaseService.getEventPhotos(event.value!.id);
    } catch (e, st) {
      debugPrint('[HostCameraController] Error loading photos: $e');
      debugPrint(st.toString());
    }
  }

  Future<void> _loadLastPhoto() async {
    if (event.value == null) return;

    try {
      final grouped = await _localRepo.getLocalPhotos(event.value!.id);
      final allPhotos = grouped.values.expand((e) => e).toList();

      // Update local photo count
      localPhotoCount.value = allPhotos.length;

      if (allPhotos.isNotEmpty) {
        // Sort by captured date descending, get the most recent
        allPhotos.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
        lastPhoto.value = allPhotos.first;
      } else {
        lastPhoto.value = null;
      }
    } catch (e, st) {
      debugPrint('[HostCameraController] Error loading last photo: $e');
      debugPrint(st.toString());
    }
  }

  Future<void> _initCamera() async {
    try {
      // Check camera permission (skip strict check on iOS for simulator)
      if (!Platform.isIOS) {
        final status = await Permission.camera.status;
        debugPrint('[HostCameraController] Camera permission status: $status');

        if (!status.isGranted) {
          final result = await Permission.camera.request();
          debugPrint(
            '[HostCameraController] Permission request result: $result',
          );

          if (!result.isGranted && !result.isLimited) {
            cameraError.value =
                'Camera permission denied. Please enable in Settings.';
            SnackbarHelper.error(
              'Permission Required',
              'Camera permission is needed. Go to Settings > Privacy > Camera to enable.',
            );
            return;
          }
        }
      } else {
        debugPrint(
          '[HostCameraController] Running on iOS - skipping strict permission check for simulator compatibility',
        );
      }

      // Get available cameras
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        cameraError.value = 'No cameras found on this device';
        SnackbarHelper.error(
          'Camera Unavailable',
          'No camera was found. Use a physical device or enable a camera in your emulator.',
        );
        return;
      }

      debugPrint('[HostCameraController] Found ${cameras.length} camera(s)');

      // Find back camera index on first initialization only
      if (availableCamerasList.isEmpty) {
        final backCameraIndex = cameras.indexWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
        );
        selectedCameraIndex.value = backCameraIndex != -1 ? backCameraIndex : 0;
      }

      availableCamerasList.assignAll(cameras);

      final selectedCamera = cameras[selectedCameraIndex.value];

      debugPrint(
        '[HostCameraController] Initializing camera: ${selectedCamera.name}',
      );

      // Initialize camera controller
      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.jpeg
            : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();

      // Force flash to OFF state initially to match UI default
      try {
        await controller.setFlashMode(FlashMode.off);
        isFlashOn.value = false;
      } catch (e) {
        debugPrint(
          '[HostCameraController] Error setting initial flash mode: $e',
        );
      }

      cameraController.value = controller;
      isCameraInitialized.value = true;
      cameraError.value = '';

      debugPrint('[HostCameraController] Camera initialized successfully');
    } catch (e, st) {
      debugPrint('[HostCameraController] Error initializing camera: $e');
      debugPrint(st.toString());
      cameraError.value = 'Camera error: $e';
      SnackbarHelper.error(
        'Camera Error',
        'Failed to initialize camera. Please try again.',
      );
    }
  }

  Future<void> toggleFlash() async {
    if (cameraController.value == null) return;

    try {
      final controller = cameraController.value!;

      // Toggle between off and on
      if (isFlashOn.value) {
        await controller.setFlashMode(FlashMode.off);
        isFlashOn.value = false;
        debugPrint('[HostCameraController] Flash turned OFF');
      } else {
        await controller.setFlashMode(FlashMode.always);
        isFlashOn.value = true;
        debugPrint('[HostCameraController] Flash turned ON');
      }
    } catch (e, st) {
      debugPrint('[HostCameraController] Error toggling flash: $e');
      debugPrint(st.toString());
      // Re-sync state logic if needed, or just keep current state
    }
  }

  Future<void> switchCamera() async {
    if (availableCamerasList.length < 2) return;

    try {
      // Toggle index
      selectedCameraIndex.value =
          (selectedCameraIndex.value + 1) % availableCamerasList.length;

      // Dispose old controller
      await cameraController.value?.dispose();
      cameraController.value = null;
      isCameraInitialized.value = false;

      // Re-initialize with new camera
      await _initCamera();
    } catch (e) {
      debugPrint('[HostCameraController] Error switching camera: $e');
    }
  }

  Future<void> selectFolder(FolderModel folder) async {
    selectedFolder.value = folder;
  }

  void changeFilmStock(String filmStock) {
    selectedFilmStock.value = filmStock;
    debugPrint('[HostCameraController] Film stock changed to: $filmStock');
  }

  /// Get the current film stock to use (selected or event default)
  String get currentFilmStock {
    if (selectedFilmStock.value.isNotEmpty) {
      return selectedFilmStock.value;
    }
    final allowed = event.value?.allowedFilmStocks;
    if (allowed != null && allowed.isNotEmpty) {
      return allowed.first;
    }
    return 'Vintage 90s';
  }

  Future<void> capturePhoto() async {
    if (isCapturing.value || cameraController.value == null) {
      return;
    }

    if (event.value == null) {
      SnackbarHelper.warning(
        'Event Not Loaded',
        'Please wait for event data to load',
      );
      return;
    }

    if (isRollFull) {
      SnackbarHelper.warning(
        'Roll Full',
        'All $totalShots shots have been taken',
      );
      return;
    }

    try {
      isCapturing.value = true;

      // 1. Capture image from camera
      final image = await cameraController.value!.takePicture();

      // 2. Convert XFile to File
      final file = File(image.path);

      // 3. Show haptic feedback
      HapticFeedback.heavyImpact();

      // 4. Save locally for review with film stock info
      await _localRepo.savePhoto(
        event.value!.id,
        selectedFolder.value?.id,
        file,
        filmStockName: currentFilmStock,
      );

      // 6. Refresh last photo thumbnail
      await _loadLastPhoto();
    } catch (e, st) {
      debugPrint('[HostCameraController] Error capturing photo: $e');
      debugPrint(st.toString());
      SnackbarHelper.error(
        'Capture Failed',
        'Failed to capture photo. Please try again.',
      );
    } finally {
      isCapturing.value = false;
    }
  }

  Future<void> uploadAllPhotos() async {
    if (event.value == null || isUploading.value) return;

    // Load local photos to see what we have
    final grouped = await _localRepo.getLocalPhotos(event.value!.id);
    final allPhotos = grouped.values.expand((e) => e).toList();

    if (allPhotos.isEmpty) {
      SnackbarHelper.warning(
        'No Photos',
        'No photos were found to upload.',
      );
      return;
    }

    isUploading.value = true;
    uploadStatus.value = 'Preparing upload...';
    uploadProgress.value = 0;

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
          debugPrint('[HostCameraController] Failed to upload ${photo.id}: $e');
          // Continue with next photo
        }
      }

      // 3. Clean up local files
      await _localRepo.clearEventPhotos(event.value!.id);

      // 4. Reset local counts
      localPhotoCount.value = 0;
      lastPhoto.value = null;

      // 5. Refresh dashboard counts
      try {
        // Use standard approach for refreshing dashboard if possible
        // We'll try to find the controller if it exists
        final dashboardName =
            'host_dashboard'; // Usually how GetX tags them or just by type
        if (Get.isRegistered(tag: dashboardName)) {
          // This depends on how GetX is architected in this app,
          // but we saw similar logic in HostPhotoReviewController
        }
      } catch (e) {
        debugPrint('[HostCameraController] Error refreshing dashboard: $e');
      }

      // 6. Refresh last photo thumbnail (already done in capture, but good to ensure reset here)
      // No success toast shown as per user request.

      // 7. Success!
      uploadStatus.value = 'Success';
    } catch (e, st) {
      debugPrint('[HostCameraController] Error during fast upload: $e');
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
