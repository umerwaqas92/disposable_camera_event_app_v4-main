import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import '../../shared/controllers/subscription_controller.dart';
import 'package:image_picker/image_picker.dart';
import '../models/event_model.dart';
import '../models/photo_model.dart';
import '../models/user_profile.dart';
import '../models/folder_model.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  void _logError(String method, dynamic error, [StackTrace? stackTrace]) {
    debugPrint('[SupabaseService] Error in $method: $error');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  // --- AUTH ---

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      debugPrint('[SupabaseService] Starting signUp for $email');
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      final user = response.user;
      debugPrint(
        '[SupabaseService] signUp response: user=${user?.id}, session=${response.session != null}',
      );

      if (user != null) {
        await _createProfile(id: user.id, email: email, fullName: fullName);
      }
      return response;
    } catch (e, st) {
      _logError('signUp', e, st);
      rethrow;
    }
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('[SupabaseService] Starting signIn for $email');
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e, st) {
      _logError('signIn', e, st);
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
      try {
        if (Get.isRegistered<SubscriptionController>()) {
          await Get.find<SubscriptionController>().logout();
        }
      } catch (e) {
        debugPrint('[SupabaseService] Error logging out of RevenueCat: $e');
      }
    } catch (e, st) {
      _logError('signOut', e, st);
      rethrow;
    }
  }

  Future<void> resetPasswordForEmail(String email) async {
    try {
      debugPrint('[SupabaseService] Requesting password reset for $email');
      await _client.auth.resetPasswordForEmail(email);
    } catch (e, st) {
      _logError('resetPasswordForEmail', e, st);
      rethrow;
    }
  }

  User? get currentUser => _client.auth.currentUser;

  // --- PROFILES ---

  Future<void> _createProfile({
    required String id,
    required String email,
    String? fullName,
  }) async {
    int attempts = 0;
    const maxAttempts = 5;

    debugPrint(
      '[SupabaseService] Attempting to create profile for $id ($email)',
    );

    while (attempts < maxAttempts) {
      try {
        await _client.from('dds_profiles').upsert({
          'id': id,
          'email': email,
          'full_name': fullName,
        });
        debugPrint('[SupabaseService] Profile created successfully for $id');
        return; // Success
      } catch (e) {
        attempts++;
        if (e is PostgrestException &&
            e.code == '23503' &&
            attempts < maxAttempts) {
          debugPrint(
            '[SupabaseService] FK constraint error (23503) during _createProfile. This is a known Supabase race condition. Retrying in ${attempts * 1000}ms... (Attempt $attempts/$maxAttempts)',
          );
          await Future.delayed(Duration(milliseconds: attempts * 1000));
          continue;
        }

        if (e is PostgrestException &&
            e.code == '23505' &&
            e.message.contains('dds_profiles_email_key') &&
            attempts < maxAttempts) {
          debugPrint(
            '[SupabaseService] Profile for email $email already exists with a different ID (23505). Cleaning up orphaned record and retrying...',
          );
          await _client.from('dds_profiles').delete().eq('email', email);
          continue;
        }

        debugPrint(
          '[SupabaseService] _createProfile failed permanently on attempt $attempts: $e',
        );
        _logError('_createProfile', e);
        rethrow;
      }
    }
  }

  Future<void> ensureProfileExists() async {
    final user = currentUser;
    if (user == null) return;

    try {
      // Check if profile exists
      final data = await _client
          .from('dds_profiles')
          .select('id')
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
        // Create profile from auth data
        await _createProfile(
          id: user.id,
          email: user.email ?? '',
          fullName: user.userMetadata?['full_name'],
        );
      }
    } catch (e, st) {
      _logError('ensureProfileExists', e, st);
      // We don't rethrow here because the caller (createEvent) might succeed
      // if the profile actually exists but the check failed for some reason.
      // But actually, it's safer to rethrow if we want to be sure.
      // Let's rethrow to avoid the FK error later which is harder to debug.
      rethrow;
    }
  }

  Future<UserProfile?> getProfile(String id) async {
    try {
      final data = await _client
          .from('dds_profiles')
          .select()
          .eq('id', id)
          .maybeSingle();
      if (data == null) return null;
      return UserProfile.fromJson(data);
    } catch (e, st) {
      _logError('getProfile', e, st);
      rethrow;
    }
  }

  // --- EVENTS ---

  Future<EventModel> createEvent(EventModel event,
      {String? paymentType}) async {
    try {
      // Ensure host profile exists before creating event to avoid FK constraint error
      await ensureProfileExists();

      final json = event.toJson();
      if (paymentType != null) {
        json['payment_type'] = paymentType;
      }

      final data = await _client.from('dds_events').insert(json).select().single();
      return EventModel.fromJson(data);
    } catch (e, st) {
      _logError('createEvent', e, st);
      rethrow;
    }
  }

  Future<EventModel> getEvent(String eventId) async {
    try {
      final data = await _client
          .from('dds_events')
          .select()
          .eq('id', eventId)
          .single();
      return EventModel.fromJson(data);
    } catch (e, st) {
      _logError('getEvent', e, st);
      rethrow;
    }
  }

  Future<void> updateEvent(String id, Map<String, dynamic> data) async {
    try {
      await _client.from('dds_events').update(data).eq('id', id);
    } catch (e, st) {
      _logError('updateEvent', e, st);
      rethrow;
    }
  }

  Future<List<EventModel>> getHostEvents(String hostId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_events')
          .select()
          .eq('host_id', hostId)
          .order('created_at', ascending: false);
      return data.map((e) => EventModel.fromJson(e)).toList();
    } catch (e, st) {
      _logError('getHostEvents', e, st);
      rethrow;
    }
  }

  Future<void> joinEvent(String inviteCode, String userId) async {
    try {
      // 1. Find event by invite code
      final eventData = await _client
          .from('dds_events')
          .select('id')
          .eq('invite_code', inviteCode)
          .maybeSingle();

      if (eventData == null) throw Exception('Invalid invite code');
      final eventId = eventData['id'];

      // 2. Add member
      await _client.from('dds_event_members').insert({
        'event_id': eventId,
        'user_id': userId,
        'role': 'guest',
      });
    } catch (e, st) {
      _logError('joinEvent', e, st);
      rethrow;
    }
  }

  // --- FOLDERS ---

  Future<FolderModel> createFolder(String eventId, String name) async {
    try {
      final data = await _client
          .from('dds_folders')
          .insert({'event_id': eventId, 'name': name})
          .select()
          .single();
      return FolderModel.fromJson(data);
    } catch (e, st) {
      _logError('createFolder', e, st);
      rethrow;
    }
  }

  Future<List<FolderModel>> getEventFolders(String eventId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_folders')
          .select()
          .eq('event_id', eventId);
      return data.map((e) => FolderModel.fromJson(e)).toList();
    } catch (e, st) {
      _logError('getEventFolders', e, st);
      rethrow;
    }
  }

  Future<void> deleteFolder(String folderId) async {
    try {
      await _client.from('dds_folders').delete().eq('id', folderId);
    } catch (e, st) {
      _logError('deleteFolder', e, st);
      rethrow;
    }
  }

  Future<void> updateFolder(String folderId, String name) async {
    try {
      await _client
          .from('dds_folders')
          .update({'name': name})
          .eq('id', folderId);
    } catch (e, st) {
      _logError('updateFolder', e, st);
      rethrow;
    }
  }

  // --- PHOTOS ---

  Future<String> uploadPhoto({
    required String eventId,
    required String userId,
    required File file,
    String? folderId,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'events/$eventId/photos/$fileName';

      // 1. Upload to storage (bucket: dds)
      await _client.storage.from('dds').upload(path, file);

      // 2. Get public URL
      final photoUrl = _client.storage.from('dds').getPublicUrl(path);

      // 3. Save metadata to database
      await _client.from('dds_photos').insert({
        'event_id': eventId,
        'folder_id': folderId,
        'user_id': userId,
        'photo_url': photoUrl,
      });

      return photoUrl;
    } catch (e, st) {
      _logError('uploadPhoto', e, st);
      rethrow;
    }
  }

  Future<List<PhotoModel>> getEventPhotos(String eventId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_photos')
          .select()
          .eq('event_id', eventId)
          .order('captured_at', ascending: false);
      return data.map((e) => PhotoModel.fromJson(e)).toList();
    } catch (e, st) {
      _logError('getEventPhotos', e, st);
      rethrow;
    }
  }

  Future<int> getEventPhotoCount(String eventId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_photos')
          .select('id')
          .eq('event_id', eventId);
      return data.length;
    } catch (e, st) {
      _logError('getEventPhotoCount', e, st);
      return 0; // Return 0 on error instead of throwing
    }
  }

  Future<int> getEventMemberCount(String eventId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_event_members')
          .select('id')
          .eq('event_id', eventId);
      return data.length;
    } catch (e, st) {
      _logError('getEventMemberCount', e, st);
      return 0;
    }
  }

  // --- STORAGE HELPERS ---

  Future<String> uploadEventCover(String eventId, File file) async {
    try {
      final path = 'events/$eventId/cover.jpg';
      await _client.storage.from('dds').upload(path, file);
      return _client.storage.from('dds').getPublicUrl(path);
    } catch (e, st) {
      _logError('uploadEventCover', e, st);
      rethrow;
    }
  }

  // --- STATS HELPERS ---

  Future<List<PhotoModel>> getUserPhotos(String userId) async {
    try {
      final List<dynamic> data = await _client
          .from('dds_photos')
          .select()
          .eq('user_id', userId);
      return data.map((e) => PhotoModel.fromJson(e)).toList();
    } catch (e, st) {
      _logError('getUserPhotos', e, st);
      rethrow;
    }
  }

  Future<List<EventModel>> getUserRolls(String userId) async {
    try {
      // Get events where user is a member (includes host if host is a member)
      final List<dynamic> data = await _client
          .from('dds_event_members')
          .select('dds_events(*)')
          .eq('user_id', userId);

      return data
          .where((e) => e['dds_events'] != null)
          .map((e) => EventModel.fromJson(e['dds_events']))
          .toList();
    } catch (e, st) {
      _logError('getUserRolls', e, st);
      rethrow;
    }
  }

  // --- PROFILE PICTURE UPLOAD ---

  Future<String> uploadProfilePicture(String userId, File file) async {
    try {
      final fileName =
          '${userId}_profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = 'profiles/$fileName';

      // Upload to storage (bucket: dds)
      await _client.storage.from('dds').upload(path, file);

      // Get public URL
      final avatarUrl = _client.storage.from('dds').getPublicUrl(path);

      // Ensure profile exists before updating
      await ensureProfileExists();

      // Update profile with avatar URL
      await _client
          .from('dds_profiles')
          .update({'avatar_url': avatarUrl})
          .eq('id', userId);

      return avatarUrl;
    } catch (e, st) {
      _logError('uploadProfilePicture', e, st);
      rethrow;
    }
  }

  Future<XFile?> pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      return image;
    } catch (e, st) {
      _logError('pickImageFromGallery', e, st);
      rethrow;
    }
  }

  Future<XFile?> pickImageFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      return image;
    } catch (e, st) {
      _logError('pickImageFromCamera', e, st);
      rethrow;
    }
  }

  // --- ACCOUNT DELETION ---

  Future<void> deleteAccount(String userId) async {
    try {
      debugPrint('[SupabaseService] Starting account deletion for $userId');

      // Note: In a production app, you would typically need to handle this on the server side
      // with proper authentication and authorization. This is a simplified version.

      // Delete user's photos first (to avoid FK constraints)
      await _client.from('dds_photos').delete().eq('user_id', userId);

      // Delete user's event memberships
      await _client.from('dds_event_members').delete().eq('user_id', userId);

      // Delete user's events (this will cascade to related folders/photos)
      await _client.from('dds_events').delete().eq('host_id', userId);

      // Delete user's profile
      await _client.from('dds_profiles').delete().eq('id', userId);

      // Delete user's credits
      await _client.from('user_credits').delete().eq('user_id', userId);

      // Sign out the user
      await signOut();

      debugPrint('[SupabaseService] Account deletion completed for $userId');
    } catch (e, st) {
      _logError('deleteAccount', e, st);
      rethrow;
    }
  }

  // --- USER CREDITS (for consumable one_event purchases) ---

  /// Get user's credit info (total_purchased, total_used, remaining)
  Future<Map<String, int>> getUserCredits(String userId) async {
    try {
      final data = await _client
          .from('user_credits')
          .select('total_purchased, total_used')
          .eq('user_id', userId)
          .maybeSingle();

      if (data == null) {
        // No credit record yet, return zeros
        return {'total_purchased': 0, 'total_used': 0, 'remaining': 0};
      }

      final totalPurchased = data['total_purchased'] as int? ?? 0;
      final totalUsed = data['total_used'] as int? ?? 0;
      return {
        'total_purchased': totalPurchased,
        'total_used': totalUsed,
        'remaining': totalPurchased - totalUsed,
      };
    } catch (e, st) {
      _logError('getUserCredits', e, st);
      // Return zeros on error
      return {'total_purchased': 0, 'total_used': 0, 'remaining': 0};
    }
  }

  /// Increment total_purchased when user buys one_event
  Future<void> addOneEventCredit(String userId) async {
    try {
      // Check if record exists
      final existing = await _client
          .from('user_credits')
          .select('total_purchased')
          .eq('user_id', userId)
          .maybeSingle();

      if (existing == null) {
        // Create new record
        await _client.from('user_credits').insert({
          'user_id': userId,
          'total_purchased': 1,
          'total_used': 0,
        });
        debugPrint('[SupabaseService] Created credit record for $userId with 1 credit');
      } else {
        // Increment total_purchased
        await _client
            .from('user_credits')
            .update({'total_purchased': existing['total_purchased'] + 1})
            .eq('user_id', userId);
        debugPrint('[SupabaseService] Incremented credits for $userId');
      }
    } catch (e, st) {
      _logError('addOneEventCredit', e, st);
      rethrow;
    }
  }

  /// Increment total_used when user creates an event with one_event
  Future<void> useOneEventCredit(String userId) async {
    try {
      final existing = await _client
          .from('user_credits')
          .select('total_used')
          .eq('user_id', userId)
          .single();

      await _client
          .from('user_credits')
          .update({'total_used': existing['total_used'] + 1})
          .eq('user_id', userId);
      debugPrint('[SupabaseService] Used 1 credit for $userId');
    } catch (e, st) {
      _logError('useOneEventCredit', e, st);
      rethrow;
    }
  }

  // --- UNLIMITED PARTICIPANTS CREDITS ---

  /// Get user's unlimited participants credit info
  Future<Map<String, int>> getUserUnlimitedCredits(String userId) async {
    try {
      final data = await _client
          .from('user_credits')
          .select('unlimited_purchased, unlimited_used')
          .eq('user_id', userId)
          .maybeSingle();

      if (data == null) {
        return {'unlimited_purchased': 0, 'unlimited_used': 0, 'unlimited_remaining': 0};
      }

      final totalPurchased = data['unlimited_purchased'] as int? ?? 0;
      final totalUsed = data['unlimited_used'] as int? ?? 0;
      return {
        'unlimited_purchased': totalPurchased,
        'unlimited_used': totalUsed,
        'unlimited_remaining': totalPurchased - totalUsed,
      };
    } catch (e, st) {
      _logError('getUserUnlimitedCredits', e, st);
      return {'unlimited_purchased': 0, 'unlimited_used': 0, 'unlimited_remaining': 0};
    }
  }

  /// Add unlimited participants credit
  Future<void> addUnlimitedParticipantsCredit(String userId) async {
    try {
      final existing = await _client
          .from('user_credits')
          .select('unlimited_purchased')
          .eq('user_id', userId)
          .maybeSingle();

      if (existing == null) {
        await _client.from('user_credits').insert({
          'user_id': userId,
          'total_purchased': 0,
          'total_used': 0,
          'unlimited_purchased': 1,
          'unlimited_used': 0,
        });
        debugPrint('[SupabaseService] Created unlimited credit record for $userId');
      } else {
        final current = existing['unlimited_purchased'] as int? ?? 0;
        await _client
            .from('user_credits')
            .update({'unlimited_purchased': current + 1})
            .eq('user_id', userId);
        debugPrint('[SupabaseService] Incremented unlimited credits for $userId');
      }
    } catch (e, st) {
      _logError('addUnlimitedParticipantsCredit', e, st);
      rethrow;
    }
  }

  /// Use unlimited participants credit
  Future<void> useUnlimitedParticipantsCredit(String userId) async {
    try {
      final existing = await _client
          .from('user_credits')
          .select('unlimited_used')
          .eq('user_id', userId)
          .single();

      final current = existing['unlimited_used'] as int? ?? 0;
      await _client
          .from('user_credits')
          .update({'unlimited_used': current + 1})
          .eq('user_id', userId);
      debugPrint('[SupabaseService] Used 1 unlimited credit for $userId');
    } catch (e, st) {
      _logError('useUnlimitedParticipantsCredit', e, st);
      rethrow;
    }
  }
}
