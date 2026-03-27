import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/utils/snackbar_helper.dart';

/// Controller for managing temporary guest session state.
///
/// Guests have temporary sessions that are not persisted to localStorage.
/// The session exists only while the browser tab is open.
class GuestSessionController extends GetxController {
  // Reactive state
  final Rx<String?> eventId = Rx<String?>(null);
  final Rx<String?> inviteCode = Rx<String?>(null);
  final Rx<EventModel?> currentEvent = Rx<EventModel?>(null);
  final RxBool isAuthenticated = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final SupabaseClient _supabase = Supabase.instance.client;
  late final SupabaseService _supabaseService;

  @override
  void onInit() {
    super.onInit();
    try {
      _supabaseService = Get.find<SupabaseService>();
      // Check for existing session
      if (_supabase.auth.currentSession != null) {
        isAuthenticated.value = true;
        debugPrint('[GuestSessionController] Existing session found, authenticated = true');
      }
    } catch (e) {
      debugPrint('[GuestSessionController] SupabaseService not found, initializing...');
      // Will be initialized when needed
    }
  }

  /// Validates an invite code and fetches the associated event.
  ///
  /// Returns true if the invite code is valid, false otherwise.
  Future<bool> validateInviteCode(String code) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      debugPrint('[GuestSessionController] Validating invite code: $code');

      // Query events table for the invite code
      final eventData = await _supabase
          .from('dds_events')
          .select()
          .eq('invite_code', code.toUpperCase())
          .maybeSingle();

      if (eventData == null) {
        errorMessage.value = 'Invalid invite code. Please check and try again.';
        debugPrint('[GuestSessionController] Invalid invite code: $code');
        return false;
      }

      // Store invite code and event details
      inviteCode.value = code.toUpperCase();
      eventId.value = eventData['id'];
      currentEvent.value = EventModel.fromJson(eventData);

      debugPrint('[GuestSessionController] Valid invite code for event: ${currentEvent.value?.name}');
      return true;
    } catch (e) {
      errorMessage.value = 'Failed to validate invite code. Please try again.';
      debugPrint('[GuestSessionController] Error validating invite code: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Signs in a guest using Google OAuth.
  ///
  /// This creates a temporary Supabase session but does NOT create
  /// a persistent profile record. The guest session is only valid
  /// while the browser tab is open.
  Future<void> guestSignInWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      const webClientId =
          '554102211545-1dkptjrlpggup4dllifnktkvucjjkp9q.apps.googleusercontent.com';

      if (GetPlatform.isWeb) {
        // On Web, use Supabase's native OAuth flow which is more reliable
        await _supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: Uri.base.origin, // Returns to the same page
        );
        // Note: For Web OAuth, the code execution might stop here due to redirect
        // or continue if it's a popup. Supabase handles the session automatically.
        return;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: webClientId,
        scopes: [
          'openid',
          'email',
          'profile',
        ],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('[GuestSessionController] Google sign-in cancelled by user');
        return;
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null) {
        throw Exception('No Access Token found.');
      }
      if (idToken == null) {
        throw Exception('No ID Token found.');
      }

      // Sign in to Supabase with Google tokens
      await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      // Mark as authenticated (skip profile creation for guests)
      isAuthenticated.value = true;

      // Add guest to event members
      final userId = _supabase.auth.currentUser?.id;
      if (userId != null && eventId.value != null) {
        try {
          await _supabase.from('dds_event_members').insert({
            'event_id': eventId.value,
            'user_id': userId,
            'role': 'guest',
          });
          debugPrint('[GuestSessionController] Added guest to event members');
        } catch (e) {
          // Guest might already be a member, or we can ignore this error
          debugPrint('[GuestSessionController] Note: $e');
        }
      }

      SnackbarHelper.success('Success', 'Successfully joined event');

      // Navigate to consent screen
      Get.toNamed(AppRoutes.guestConsent);
    } catch (e) {
      if (e.toString().contains('cancelled')) {
        debugPrint('[GuestSessionController] Google sign-in cancelled');
        return;
      }

      errorMessage.value = 'Google sign-in failed. Please try again.';
      debugPrint('[GuestSessionController] Google sign-in error: $e');

      SnackbarHelper.error('Error', 'Google sign-in failed. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Clears the guest session and signs out from Supabase.
  Future<void> clearSession() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint('[GuestSessionController] Error signing out: $e');
    }

    eventId.value = null;
    inviteCode.value = null;
    currentEvent.value = null;
    isAuthenticated.value = false;
    errorMessage.value = '';

    debugPrint('[GuestSessionController] Session cleared');
  }

  /// Returns true if the current event is active (can capture photos).
  bool get isEventActive {
    final event = currentEvent.value;
    if (event == null) return false;
    return event.isCapturing;
  }

  /// Returns true if the event photos have been revealed.
  bool get isEventRevealed {
    final event = currentEvent.value;
    if (event == null) return false;
    return event.isRevealed;
  }

  /// Returns the host's profile name if available.
  Future<String> getHostName() async {
    final event = currentEvent.value;
    if (event == null) return 'Host';

    try {
      final profile = await _supabaseService.getProfile(event.hostId);
      if (profile != null && profile.fullName?.isNotEmpty == true) {
        return profile.fullName!;
      }
    } catch (e) {
      debugPrint('[GuestSessionController] Error fetching host profile: $e');
    }

    return 'Host';
  }
}
