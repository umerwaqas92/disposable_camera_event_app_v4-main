import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:convert';
import '../models/local_photo_model.dart';

class LocalPhotoRepository {
  static const String _photosDirName = 'event_photos';
  static const String _metadataFileName = 'photos_metadata.json';

  Future<Directory> _getPhotosDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(path.join(appDir.path, _photosDirName));

    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    return photosDir;
  }

  Future<File> _getMetadataFile(String eventId) async {
    final photosDir = await _getPhotosDirectory();
    final eventDir = Directory(path.join(photosDir.path, eventId));

    if (!await eventDir.exists()) {
      await eventDir.create(recursive: true);
    }

    return File(path.join(eventDir.path, _metadataFileName));
  }

  Future<List<LocalPhotoModel>> _loadMetadata(String eventId) async {
    try {
      final file = await _getMetadataFile(eventId);
      if (!await file.exists()) {
        return [];
      }

      final jsonString = await file.readAsString();
      final List<dynamic> jsonList = json.decode(jsonString);

      return jsonList
          .map((json) => LocalPhotoModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error loading metadata: $e');
      return [];
    }
  }

  Future<void> _saveMetadata(
    String eventId,
    List<LocalPhotoModel> photos,
  ) async {
    try {
      final file = await _getMetadataFile(eventId);
      final jsonString = json.encode(photos.map((p) => p.toJson()).toList());
      await file.writeAsString(jsonString);
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error saving metadata: $e');
      rethrow;
    }
  }

  Future<String> savePhoto(
    String eventId,
    String? folderId,
    File photoFile, {
    String filmStockName = 'Vintage 90s',
  }) async {
    try {
      // Generate unique ID
      final id = '${DateTime.now().millisecondsSinceEpoch}_$eventId';

      // Create event directory
      final photosDir = await _getPhotosDirectory();
      final eventDir = Directory(path.join(photosDir.path, eventId));
      if (!await eventDir.exists()) {
        await eventDir.create(recursive: true);
      }

      // Save photo file
      final fileExtension = path.extension(photoFile.path);
      final localPath = path.join(eventDir.path, '$id$fileExtension');

      final savedFile = await photoFile.copy(localPath);

      // Create metadata entry
      final photo = LocalPhotoModel(
        id: id,
        eventId: eventId,
        folderId: folderId,
        localPath: savedFile.path,
        capturedAt: DateTime.now(),
        isUploaded: false,
        filmStockName: filmStockName,
      );

      // Load existing metadata
      final existingPhotos = await _loadMetadata(eventId);

      // Add new photo
      existingPhotos.add(photo);

      // Save metadata
      await _saveMetadata(eventId, existingPhotos);

      debugPrint(
        '[LocalPhotoRepository] Saved photo: $id with film stock: $filmStockName',
      );
      return id;
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error saving photo: $e');
      rethrow;
    }
  }

  Future<Map<String?, List<LocalPhotoModel>>> getLocalPhotos(
    String eventId,
  ) async {
    try {
      final allPhotos = await _loadMetadata(eventId);

      // Group by folderId
      final Map<String?, List<LocalPhotoModel>> grouped = {};
      for (final photo in allPhotos) {
        final folderId = photo.folderId;
        if (!grouped.containsKey(folderId)) {
          grouped[folderId] = [];
        }
        grouped[folderId]!.add(photo);
      }

      return grouped;
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error getting local photos: $e');
      return {};
    }
  }

  Future<List<LocalPhotoModel>> getFolderPhotos(
    String eventId,
    String folderId,
  ) async {
    try {
      final allPhotos = await _loadMetadata(eventId);
      return allPhotos.where((p) => p.folderId == folderId).toList();
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error getting folder photos: $e');
      return [];
    }
  }

  Future<void> deletePhoto(String eventId, String photoId) async {
    try {
      final photos = await _loadMetadata(eventId);
      final photoToDelete = photos.firstWhere((p) => p.id == photoId);

      // Delete the file
      final file = File(photoToDelete.localPath);
      if (await file.exists()) {
        await file.delete();
      }

      // Remove from metadata
      photos.removeWhere((p) => p.id == photoId);

      // Save updated metadata
      await _saveMetadata(eventId, photos);

      debugPrint('[LocalPhotoRepository] Deleted photo: $photoId');
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error deleting photo: $e');
      rethrow;
    }
  }

  Future<void> clearEventPhotos(String eventId) async {
    try {
      // Delete event directory
      final photosDir = await _getPhotosDirectory();
      final eventDir = Directory(path.join(photosDir.path, eventId));

      if (await eventDir.exists()) {
        await eventDir.delete(recursive: true);
      }

      debugPrint('[LocalPhotoRepository] Cleared photos for event: $eventId');
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error clearing event photos: $e');
    }
  }

  Future<int> getPhotoCount(String eventId) async {
    try {
      final photos = await _loadMetadata(eventId);
      return photos.length;
    } catch (e) {
      debugPrint('[LocalPhotoRepository] Error getting photo count: $e');
      return 0;
    }
  }
}
