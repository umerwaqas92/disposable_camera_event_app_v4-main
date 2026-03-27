import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../shared/controllers/subscription_controller.dart';
import '../../../shared/utils/snackbar_helper.dart';

class AuthController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final SupabaseClient supabase = Supabase.instance.client;

  /// Signs in with Google OAuth
  ///
  /// This method handles the complete Google Sign-In flow:
  /// 1. Prompts user to select Google account
  /// 2. Gets authentication tokens
  /// 3. Signs in to Supabase using those tokens
  /// 4. Ensures user profile exists in database
  /// 5. Navigates to home screen
  Future<void> signInWithGoogle() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      /// Web Client ID that you registered with Google Cloud.
      const webClientId =
          '554102211545-m0kb43dqodgjae0eo8sq69jt3pur0a86.apps.googleusercontent.com';

      /// iOS Client ID for native iOS sign-in
      const iosClientId =
          '554102211545-ushmpbh5jht4cv6c91u2rirg770epnq4.apps.googleusercontent.com';

      if (GetPlatform.isWeb) {
        // On Web, use Supabase's native OAuth flow
        await supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: Uri.base.origin,
        );
        return;
      }

      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: GetPlatform.isIOS ? iosClientId : null,
        serverClientId: webClientId,
        scopes: [
          'openid',
          'email',
          'profile',
        ],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in
        debugPrint('[AuthController] Google sign-in was cancelled by user');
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
      await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      // Login to RevenueCat
      if (supabase.auth.currentUser != null) {
        await Get.find<SubscriptionController>()
            .login(supabase.auth.currentUser!.id);
      }

      // Ensure profile exists for the user
      final supabaseService = Get.find<SupabaseService>();
      await supabaseService.ensureProfileExists();

      SnackbarHelper.success(
          'Success', 'Successfully signed in with Google');

      // Navigate to home
      Get.offAllNamed(AppRoutes.hostDashboard);
    } catch (e) {
      if (e.toString().contains('cancelled')) {
        // User cancelled the sign-in, don't show error
        debugPrint('[AuthController] Google sign-in cancelled');
        return;
      }

      errorMessage.value = 'Google sign-in failed. Please try again.';
      debugPrint('[AuthController] Google sign-in error: $e');

      SnackbarHelper.error(
        'Error',
        'Google sign-in failed. If the problem persists, contact support',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Sends a password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      SnackbarHelper.error(
        'Invalid Email',
        'Please enter a valid email address',
      );
      return;
    }

    isLoading.value = true;
    try {
      final supabaseService = Get.find<SupabaseService>();
      await supabaseService.resetPasswordForEmail(email.trim());

      SnackbarHelper.info(
        'Email Sent',
        'Password reset instructions have been sent to $email',
      );
    } catch (e) {
      debugPrint('[AuthController] Password reset error: $e');
      SnackbarHelper.error(
        'Error',
        'Failed to send reset email. Please try again.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Signs in with Apple ID
  ///
  /// This method handles Apple Sign-In with platform-specific flows:
  /// - iOS/macOS: Uses native Sign in with Apple
  /// - Android: Uses OAuth web flow
  Future<void> signInWithApple() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      if (Platform.isIOS) {
        // Native Apple sign-in for iOS/macOS
        final rawNonce = supabase.auth.generateRawNonce();
        final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
        final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: hashedNonce,
        );
        final idToken = credential.identityToken;
        if (idToken == null) {
          throw const AuthException('Could not find ID Token.');
        }
        await supabase.auth.signInWithIdToken(
          provider: OAuthProvider.apple,
          idToken: idToken,
          nonce: rawNonce,
        );
      } else {
        // OAuth flow for other platforms (e.g., Android)
        await supabase.auth.signInWithOAuth(
          OAuthProvider.apple,
          redirectTo: Platform.isAndroid ? 'my.scheme://my-host' : null,
          authScreenLaunchMode: Platform.isAndroid
              ? LaunchMode.externalApplication
              : LaunchMode.platformDefault,
        );
      }

      // Login to RevenueCat
      if (supabase.auth.currentUser != null) {
        await Get.find<SubscriptionController>()
            .login(supabase.auth.currentUser!.id);
      }

      // Ensure profile exists for the user
      final supabaseService = Get.find<SupabaseService>();
      await supabaseService.ensureProfileExists();

      SnackbarHelper.success(
          'Success', 'Successfully signed in with Apple');

      // Navigate to home
      Get.offAllNamed(AppRoutes.hostDashboard);
    } catch (e) {
      SnackbarHelper.error(
        'Error',
        'Apple sign-in failed. If the problem persists, contact support',
      );
      errorMessage.value = 'Apple sign-in failed. Please try again.';
      debugPrint('Apple sign-in error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
