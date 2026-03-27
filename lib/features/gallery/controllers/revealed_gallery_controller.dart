import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:math';
import '../../../data/models/event_model.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/repositories/supabase_service.dart';

class RevealedGalleryController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final Rx<EventModel?> event = Rx<EventModel?>(null);
  final RxList<PhotoModel> photos = <PhotoModel>[].obs;
  final RxList<FolderModel> folders = <FolderModel>[].obs;
  final RxString selectedCollection = 'All'.obs;
  final RxBool isLoading = true.obs;

  // Slideshow state
  final RxInt currentSlideIndex = 0.obs;
  final RxBool isSlideShowPlaying = true.obs;
  Timer? _slideShowTimer;
  final Random _random = Random();

  @override
  void onInit() {
    super.onInit();
    _handleArguments();
  }

  @override
  void onClose() {
    _slideShowTimer?.cancel();
    super.onClose();
  }

  Future<void> _handleArguments() async {
    if (Get.arguments is EventModel) {
      event.value = Get.arguments as EventModel;
      await fetchEventData();
    } else if (Get.arguments is Map<String, dynamic>) {
      final args = Get.arguments as Map<String, dynamic>;
      if (args.containsKey('eventId')) {
        await fetchEventById(args['eventId']);
      }
    }
  }

  Future<void> fetchEventById(String eventId) async {
    isLoading.value = true;
    try {
      final fetchedEvent = await _supabaseService.getEvent(eventId);
      event.value = fetchedEvent;
      await fetchEventData();
    } catch (e) {
      debugPrint('[RevealedGalleryController] Error fetching event by ID: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchEventData() async {
    if (event.value == null) return;

    isLoading.value = true;
    try {
      final eventId = event.value!.id;

      // Fetch event details
      final fetchedEvent = await _supabaseService.getEvent(eventId);
      event.value = fetchedEvent;

      // Fetch photos
      final fetchedPhotos = await _supabaseService.getEventPhotos(eventId);
      photos.value = fetchedPhotos;

      // Fetch folders (collections)
      final fetchedFolders = await _supabaseService.getEventFolders(eventId);
      folders.value = fetchedFolders;

      // Start slideshow if we have photos
      if (photos.isNotEmpty) {
        _startSlideShow();
      }
    } catch (e, st) {
      debugPrint('[RevealedGalleryController] Error fetching event data: $e');
      debugPrint(st.toString());
    } finally {
      isLoading.value = false;
    }
  }

  List<PhotoModel> get filteredPhotos {
    if (selectedCollection.value == 'All') {
      return photos;
    }
    return photos.where((photo) {
      return photo.folderId != null &&
          folders.any(
            (folder) =>
                folder.id == photo.folderId &&
                folder.name == selectedCollection.value,
          );
    }).toList();
  }

  int get photoCount => photos.length;

  int get collectionCount {
    if (selectedCollection.value == 'All') return photoCount;
    return filteredPhotos.length;
  }

  List<Map<String, dynamic>> get collections {
    final allCollections = <Map<String, dynamic>>[
      {'name': 'All', 'count': photoCount, 'id': 'all'},
    ];

    for (final folder in folders) {
      final count = photos.where((p) => p.folderId == folder.id).length;
      allCollections.add({
        'name': folder.name,
        'count': count,
        'id': folder.id,
      });
    }

    return allCollections;
  }

  // Slideshow controls
  void _startSlideShow() {
    _slideShowTimer?.cancel();
    if (photos.isEmpty) return;

    _slideShowTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (isSlideShowPlaying.value && photos.isNotEmpty) {
        currentSlideIndex.value = (currentSlideIndex.value + 1) % photos.length;
      }
    });
  }

  void toggleSlideShowPlayback() {
    isSlideShowPlaying.value = !isSlideShowPlaying.value;
    if (isSlideShowPlaying.value) {
      _startSlideShow();
    } else {
      _slideShowTimer?.cancel();
    }
  }

  // Random animation type for slideshow
  int getRandomAnimationType() {
    return _random.nextInt(3); // 0: slide left, 1: slide right, 2: fade
  }
}
