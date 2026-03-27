import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

class EventDetailsController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final Rx<EventModel?> event = Rx<EventModel?>(null);
  final RxList<FolderModel> folders = <FolderModel>[].obs;
  final RxList<PhotoModel> allPhotos = <PhotoModel>[].obs;
  final RxInt totalPhotoCount = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool linkCopied = false.obs;

  @override
  void onInit() {
    super.onInit();
    _handleArguments();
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
      debugPrint('[EventDetailsController] Error fetching event by ID: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchEventData() async {
    if (event.value == null) return;

    isLoading.value = true;
    try {
      final eventId = event.value!.id;
      final fetchedEvent = await _supabaseService.getEvent(eventId);
      event.value = fetchedEvent;

      final fetchedFolders = await _supabaseService.getEventFolders(eventId);
      folders.value = fetchedFolders;

      final photos = await _supabaseService.getEventPhotos(eventId);
      allPhotos.value = photos;
      totalPhotoCount.value = photos.length;
    } catch (e, st) {
      debugPrint('[EventDetailsController] Error fetching event details: $e');
      debugPrint(st.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void copyInviteCode() {
    if (event.value == null) return;
    final shareUrl =
        'http://disposablecamera.NicheTrafficKit.com/join/${event.value!.inviteCode}';
    Clipboard.setData(ClipboardData(text: shareUrl));
    linkCopied.value = true;

    SnackbarHelper.success(
      'Copied',
      'Link copied to clipboard!',
    );

    Future.delayed(const Duration(seconds: 2), () {
      linkCopied.value = false;
    });
  }

  Future<void> shareEvent() async {
    if (event.value == null) return;
    final shareUrl =
        'http://disposablecamera.NicheTrafficKit.com/join/${event.value!.inviteCode}';
    final message =
        'Join my event "${event.value!.name}" on POV! Use this link to join: $shareUrl';

    await Share.share(message, subject: 'Join my event on POV');
  }

  Future<void> addFolder(String name) async {
    if (event.value == null || name.trim().isEmpty) return;
    try {
      final newFolder = await _supabaseService.createFolder(
        event.value!.id,
        name.trim(),
      );
      folders.add(newFolder);
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to add folder. Please try again.');
    }
  }

  Future<void> removeFolder(String folderId) async {
    // Prevent deleting the first folder
    if (folders.isNotEmpty && folders.first.id == folderId) {
      SnackbarHelper.restriction('Restriction', 'The first folder cannot be deleted.');
      return;
    }
    try {
      await _supabaseService.deleteFolder(folderId);
      folders.removeWhere((f) => f.id == folderId);
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to delete folder. Please try again.');
    }
  }

  Future<void> updateFolder(String folderId, String newName) async {
    if (newName.trim().isEmpty) return;
    try {
      await _supabaseService.updateFolder(folderId, newName.trim());
      final index = folders.indexWhere((f) => f.id == folderId);
      if (index != -1) {
        folders[index] = FolderModel(
          id: folders[index].id,
          eventId: folders[index].eventId,
          name: newName.trim(),
          createdAt: folders[index].createdAt,
        );
      }
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to update folder. Please try again.');
    }
  }

  int getFolderPhotoCount(String folderId) {
    return allPhotos.where((p) => p.folderId == folderId).length;
  }

  Future<void> toggleGuestSelection(bool value) async {
    if (event.value == null) return;
    try {
      final updatedEvent = event.value!.copyWith(
        allowGuestFolderSelection: value,
      );
      await _supabaseService.updateEvent(event.value!.id, {
        'allow_guest_folder_selection': value,
      });
      event.value = updatedEvent;
    } catch (e) {
      SnackbarHelper.error('Error', 'Failed to update setting. Please try again.');
    }
  }

  bool get isLive {
    if (event.value == null) return false;
    final now = DateTime.now();
    return now.isAfter(event.value!.startTime) &&
        now.isBefore(event.value!.endTime);
  }
}
