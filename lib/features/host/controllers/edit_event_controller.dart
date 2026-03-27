import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/supabase_service.dart';
import 'host_dashboard_controller.dart';
import '../../../shared/utils/snackbar_helper.dart';

class EditEventController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final Rx<EventModel?> event = Rx<EventModel?>(null);

  final nameController = TextEditingController();
  final Rx<DateTime> startTime = DateTime.now().obs;
  final Rx<DateTime> endTime = DateTime.now().obs;
  final RxInt rollSize = 24.obs;
  final Rx<RevealTiming> revealTiming = RevealTiming.nextDay.obs;
  final Rx<DateTime?> revealAt = Rx<DateTime?>(null);
  final RxBool allowGuestFolderSelection = true.obs;
  final RxList<String> selectedFilmStocks = <String>[].obs;
  final RxList<String> customFolders = <String>[].obs;
  final Rx<File?> coverImage = Rx<File?>(null);
  final RxBool isLoading = false.obs;

  void loadEventData(EventModel eventModel) {
    event.value = eventModel;
    nameController.text = eventModel.name;
    startTime.value = eventModel.startTime;
    endTime.value = eventModel.endTime;
    rollSize.value = eventModel.rollSize;
    revealTiming.value = eventModel.revealTiming;
    revealAt.value = eventModel.revealAt;
    allowGuestFolderSelection.value = eventModel.allowGuestFolderSelection;
    selectedFilmStocks.value = eventModel.allowedFilmStocks;
    customFolders.value = ['Main Event', 'Behind The Scenes'];
  }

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

  Future<bool> updateEvent() async {
    if (nameController.text.isEmpty) {
      SnackbarHelper.error('Error', 'Please enter an event name');
      return false;
    }

    if (selectedFilmStocks.isEmpty) {
      SnackbarHelper.error('Error', 'Please select at least one film filter');
      return false;
    }

    final currentEvent = event.value;
    if (currentEvent == null) return false;

    isLoading.value = true;
    try {
      final updatedEvent = currentEvent.copyWith(
        name: nameController.text.trim(),
        startTime: startTime.value,
        endTime: endTime.value,
        revealTiming: revealTiming.value,
        revealAt: revealAt.value,
        rollSize: rollSize.value > 100
            ? 0
            : rollSize.value, // 0 means unlimited
        allowGuestFolderSelection: allowGuestFolderSelection.value,
        filmStockName: selectedFilmStocks.join(','),
      );

      await _supabaseService.updateEvent(currentEvent.id, {
        'name': updatedEvent.name,
        'start_time': updatedEvent.startTime.toIso8601String(),
        'end_time': updatedEvent.endTime.toIso8601String(),
        'reveal_timing': updatedEvent.revealTiming.dbValue,
        'reveal_at': updatedEvent.revealAt?.toIso8601String(),
        'roll_size': updatedEvent.rollSize,
        'allow_guest_folder_selection': updatedEvent.allowGuestFolderSelection,
        'film_stock_name': updatedEvent.filmStockName,
      });

      if (coverImage.value != null) {
        final coverUrl = await _supabaseService.uploadEventCover(
          currentEvent.id,
          coverImage.value!,
        );
        await _supabaseService.updateEvent(currentEvent.id, {
          'cover_url': coverUrl,
        });
      }

      SnackbarHelper.success('Success', 'Event updated successfully!');

      await Future.delayed(const Duration(milliseconds: 300));

      if (Get.isRegistered<HostDashboardController>()) {
        Get.find<HostDashboardController>().fetchEvents();
      }

      return true;
    } catch (e, st) {
      debugPrint('[EditEventController] Error updating event: $e');
      debugPrint(st.toString());
      SnackbarHelper.error('Error', 'Failed to update event. Please try again.');
      return false;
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
