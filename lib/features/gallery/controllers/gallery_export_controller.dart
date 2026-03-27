import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import 'package:archive/archive_io.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/photo_model.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

class GalleryExportController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  final Rx<EventModel?> event = Rx<EventModel?>(null);
  final RxList<PhotoModel> photos = <PhotoModel>[].obs;
  final RxDouble exportProgress = 0.0.obs;
  final RxBool isExporting = false.obs;
  final RxString statusMessage = 'Preparing export...'.obs;

  @override
  void onInit() {
    super.onInit();
    _handleArguments();
  }

  void _handleArguments() {
    if (Get.arguments is EventModel) {
      event.value = Get.arguments as EventModel;
      _fetchPhotos();
    } else if (Get.arguments is Map<String, dynamic>) {
      final args = Get.arguments as Map<String, dynamic>;
      if (args.containsKey('event')) {
        event.value = args['event'] as EventModel;
        _fetchPhotos();
      }
    }
  }

  Future<void> _fetchPhotos() async {
    if (event.value == null) return;
    try {
      final fetchedPhotos = await _supabaseService.getEventPhotos(
        event.value!.id,
      );
      photos.value = fetchedPhotos;
    } catch (e) {
      debugPrint('[GalleryExportController] Error fetching photos: $e');
    }
  }

  Future<void> startExport() async {
    if (photos.isEmpty) {
      SnackbarHelper.error('Error', 'No photos to export');
      return;
    }

    isExporting.value = true;
    exportProgress.value = 0.0;
    statusMessage.value = 'Downloading photos...';

    try {
      final List<XFile> xFiles = [];
      final tempDir = await getTemporaryDirectory();
      final eventDir = Directory(
        '${tempDir.path}/${event.value?.name ?? 'Event'}_${DateTime.now().millisecondsSinceEpoch}',
      );
      await eventDir.create(recursive: true);

      for (int i = 0; i < photos.length; i++) {
        final photo = photos[i];
        statusMessage.value =
            'Downloading photo ${i + 1} of ${photos.length}...';

        final response = await http.get(Uri.parse(photo.photoUrl));
        if (response.statusCode == 200) {
          final fileName = 'photo_${i + 1}.jpg';
          final file = File('${eventDir.path}/$fileName');
          await file.writeAsBytes(response.bodyBytes);
          xFiles.add(XFile(file.path));
        }

        exportProgress.value = (i + 1) / photos.length;
      }

      statusMessage.value = 'Preparing share sheet...';

      if (xFiles.isNotEmpty) {
        await Share.shareXFiles(
          xFiles,
          text: 'Photos from ${event.value?.name ?? 'the event'}',
        );
      }

      statusMessage.value = 'Export completed!';
    } catch (e) {
      debugPrint('[GalleryExportController] Export error: $e');
      statusMessage.value = 'Error: $e';
      SnackbarHelper.error('Export Failed', 'Export failed. Please try again.');
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> startZipExport() async {
    if (photos.isEmpty) {
      await _fetchPhotos();
      if (photos.isEmpty) {
        SnackbarHelper.error('Error', 'No photos to export');
        return;
      }
    }

    isExporting.value = true;
    exportProgress.value = 0.0;
    statusMessage.value = 'Downloading photos for ZIP...';

    try {
      final tempDir = await getTemporaryDirectory();
      final String eventName = event.value?.name ?? 'Event';
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String folderName = '${eventName}_$timestamp';
      final eventDir = Directory('${tempDir.path}/$folderName');
      await eventDir.create(recursive: true);

      // 1. Download all photos
      for (int i = 0; i < photos.length; i++) {
        final photo = photos[i];
        statusMessage.value = 'Downloading ${i + 1}/${photos.length}...';

        final response = await http.get(Uri.parse(photo.photoUrl));
        if (response.statusCode == 200) {
          final fileName = 'photo_${i + 1}.jpg';
          final file = File('${eventDir.path}/$fileName');
          await file.writeAsBytes(response.bodyBytes);
        }
        exportProgress.value =
            (i + 1) / photos.length * 0.8; // Use 80% for download
      }

      // 2. Create ZIP
      statusMessage.value = 'Creating ZIP archive...';
      final encoder = ZipFileEncoder();
      final zipPath = '${tempDir.path}/$folderName.zip';
      encoder.create(zipPath);
      await encoder.addDirectory(eventDir);
      encoder.close();

      exportProgress.value = 1.0;
      statusMessage.value = 'Sharing ZIP archive...';

      // 3. Share ZIP
      await Share.shareXFiles(
        [XFile(zipPath)],
        text: 'ZIP archive of photos from $eventName',
        subject: '$eventName Photos ZIP',
      );

      statusMessage.value = 'ZIP Export completed!';
    } catch (e) {
      debugPrint('[GalleryExportController] ZIP Export error: $e');
      statusMessage.value = 'Error: $e';
      SnackbarHelper.error('ZIP Export Failed', 'Export failed. Please try again.');
    } finally {
      isExporting.value = false;
    }
  }
}
