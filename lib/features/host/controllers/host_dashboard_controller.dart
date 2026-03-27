import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

class HostDashboardController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final RxList<EventModel> activeEvents = <EventModel>[].obs;
  final RxList<EventModel> pastEvents = <EventModel>[].obs;
  final RxBool isLoading = false.obs;

  // Photo and guest counts for each event
  final RxMap<String, int> photoCounts = <String, int>{}.obs;
  final RxMap<String, int> guestCounts = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    final user = _supabaseService.currentUser;
    if (user == null) return;

    isLoading.value = true;
    try {
      final allEvents = await _supabaseService.getHostEvents(user.id);

      activeEvents.value = allEvents.where((e) => !e.isRevealed).toList();
      pastEvents.value = allEvents.where((e) => e.isRevealed).toList();

      // Load counts for all events
      await _loadCounts(allEvents);
    } catch (e, st) {
      debugPrint('[HostDashboardController] Error fetching events: $e');
      debugPrint(st.toString());
      SnackbarHelper.error('Error', 'Failed to load events. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCounts(List<EventModel> events) async {
    for (final event in events) {
      try {
        final photoCount = await _supabaseService.getEventPhotoCount(event.id);
        final guestCount = await _supabaseService.getEventMemberCount(event.id);
        photoCounts[event.id] = photoCount;
        guestCounts[event.id] = guestCount;
      } catch (e) {
        debugPrint(
          '[HostDashboardController] Error loading counts for ${event.id}: $e',
        );
        photoCounts[event.id] = 0;
        guestCounts[event.id] = 0;
      }
    }
  }

  int getPhotoCount(String eventId) {
    return photoCounts[eventId] ?? 0;
  }

  int getGuestCount(String eventId) {
    return guestCounts[eventId] ?? 0;
  }

  Future<void> refreshCounts(String eventId) async {
    try {
      final photoCount = await _supabaseService.getEventPhotoCount(eventId);
      final guestCount = await _supabaseService.getEventMemberCount(eventId);
      photoCounts[eventId] = photoCount;
      guestCounts[eventId] = guestCount;
    } catch (e) {
      debugPrint('[HostDashboardController] Error refreshing counts: $e');
    }
  }
}
