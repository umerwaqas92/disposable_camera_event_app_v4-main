import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/controllers/subscription_controller.dart';
import 'host_dashboard_controller.dart';
import '../../../shared/utils/snackbar_helper.dart';

class CreateEventController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final nameController = TextEditingController();
  final Rx<DateTime> startTime = DateTime.now()
      .add(const Duration(hours: 1))
      .obs;
  final Rx<DateTime> endTime = DateTime.now().add(const Duration(hours: 6)).obs;
  final RxInt rollSize = 24.obs;
  final Rx<RevealTiming> revealTiming = RevealTiming.nextDay.obs;
  final Rx<DateTime?> revealAt = Rx<DateTime?>(null);
  final RxBool allowGuestFolderSelection = true.obs;
  // Initialize with at least one stock selected
  final RxList<String> selectedFilmStocks = ['Vintage 90s'].obs;
  final RxList<String> customFolders = ['Main Event', 'Behind The Scenes'].obs;
  final Rx<File?> coverImage = Rx<File?>(null);
  final RxBool isLoading = false.obs;

  Future<void> pickCoverImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image != null) {
      coverImage.value = File(image.path);
    }
  }

  void toggleFilmStock(String stockName) {
    if (selectedFilmStocks.contains(stockName)) {
      // Don't allow deselecting the last one
      if (selectedFilmStocks.length > 1) {
        selectedFilmStocks.remove(stockName);
      }
    } else {
      selectedFilmStocks.add(stockName);
    }
  }

  void updateStartTime(DateTime dt) {
    startTime.value = dt;
    if (endTime.value.isBefore(dt)) {
      endTime.value = dt.add(const Duration(hours: 5));
    }
  }

  void updateEndTime(DateTime dt) {
    endTime.value = dt;
    // If reveal timing is custom and revealAt is before new endTime, update it
    if (revealTiming.value == RevealTiming.custom &&
        revealAt.value != null &&
        revealAt.value!.isBefore(dt.add(const Duration(hours: 1)))) {
      revealAt.value = dt.add(const Duration(hours: 1));
    }
  }

  void updateRevealAt(DateTime dt) {
    // Ensure revealAt is at least 1 hour after endTime
    if (dt.isBefore(endTime.value.add(const Duration(hours: 1)))) {
      revealAt.value = endTime.value.add(const Duration(hours: 1));
      SnackbarHelper.warning(
        'Note',
        'Reveal time must be at least 1 hour after event ends',
      );
    } else {
      revealAt.value = dt;
    }
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      6,
      (index) => chars[Random().nextInt(chars.length)],
    ).join();
  }

  Future<void> createEvent() async {
    if (nameController.text.isEmpty) {
      SnackbarHelper.error('Error', 'Please enter an event name');
      return;
    }

    if (selectedFilmStocks.isEmpty) {
      SnackbarHelper.error('Error', 'Please select at least one film filter');
      return;
    }

    final user = _supabaseService.currentUser;
    if (user == null) return;

    // 1. Check if user can create event (has credits)
    final subscriptionController = Get.find<SubscriptionController>();
    final canCreate = await subscriptionController.canCreateEvent();

    if (!canCreate) {
      // Show custom paywall
      final purchased = await subscriptionController.showPaywallAndCheck();
      if (!purchased) {
        // User cancelled or purchase failed
        return;
      }
    }

    isLoading.value = true;
    try {
      // 2. Determine participants_type and which credit to use
      // Prioritize unlimited participants credits over regular credits
      final String participantsType;
      final String paymentType;

      if (subscriptionController.unlimitedParticipantsCreditsRemaining.value > 0) {
        participantsType = 'unlimited';
        paymentType = 'single_event'; // Still single event, just unlimited participants
      } else if (subscriptionController.oneEventCreditsRemaining.value > 0) {
        participantsType = '100';
        paymentType = 'single_event';
      } else {
        // Should not reach here if canCreateEvent check passed
        SnackbarHelper.error('Error', 'No valid credits found. Please try again.');
        isLoading.value = false;
        return;
      }

      // 3. Prepare Event Model
      final event = EventModel(
        id: '', // Temporary, will be replaced by DB
        hostId: user.id,
        name: nameController.text.trim(),
        startTime: startTime.value,
        endTime: endTime.value,
        revealTiming: revealTiming.value,
        revealAt: revealAt.value,
        rollSize: rollSize.value > 100
            ? 0
            : rollSize.value, // 0 means unlimited
        allowGuestFolderSelection: allowGuestFolderSelection.value,
        // Join selected stocks with comma
        filmStockName: selectedFilmStocks.join(','),
        inviteCode: _generateInviteCode(),
        participantsType: participantsType,
        createdAt: DateTime.now(),
      );

      // 4. Save Event to DB with payment type
      final savedEvent = await _supabaseService.createEvent(
        event,
        paymentType: paymentType,
      );

      // 5. Upload Cover Image if exists
      var finalEvent = savedEvent;
      if (coverImage.value != null) {
        final coverUrl = await _supabaseService.uploadEventCover(
          savedEvent.id,
          coverImage.value!,
        );

        // Update the event record with the new cover URL
        await _supabaseService.updateEvent(savedEvent.id, {
          'cover_url': coverUrl,
        });

        // Update local object for navigation
        finalEvent = savedEvent.copyWith(coverUrl: coverUrl);
      }

      // 6. Create Folders
      for (final folderName in customFolders) {
        await _supabaseService.createFolder(savedEvent.id, folderName);
      }

      // 7. Consume the appropriate credit
      if (participantsType == 'unlimited') {
        await subscriptionController.consumeUnlimitedParticipantsCredit();
        debugPrint('[CreateEvent] Unlimited participants credit consumed');
      } else {
        await subscriptionController.consumeOneEventCredit();
        debugPrint('[CreateEvent] One event credit consumed');
      }

      // Show success and navigate
      SnackbarHelper.success('Success', 'Event created successfully!');

      // Navigate to event details share screen
      // We pass the created event so it can be displayed immediately
      Get.offNamed(AppRoutes.eventDetails, arguments: finalEvent);

      // Refresh dashboard if it exists
      if (Get.isRegistered<HostDashboardController>()) {
        Get.find<HostDashboardController>().fetchEvents();
      }
    } catch (e, st) {
      debugPrint('[CreateEventController] Error creating event: $e');
      debugPrint(st.toString());
      SnackbarHelper.error('Error', 'Failed to create event. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}
