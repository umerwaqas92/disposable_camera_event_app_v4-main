import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/icon_button.dart';
import '../controllers/guest_session_controller.dart';

/// Guest login screen with Google-only authentication.
///
/// This screen is shown when guests access an event via invite code URL.
/// It validates the invite code and authenticates guests using Google OAuth.
/// No persistent account is created - the session is temporary.
class GuestLoginScreen extends StatefulWidget {
  const GuestLoginScreen({super.key});

  @override
  State<GuestLoginScreen> createState() => _GuestLoginScreenState();
}

class _GuestLoginScreenState extends State<GuestLoginScreen> {
  late final GuestSessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<GuestSessionController>();

    // Extract invite code from URL parameters
    final params = Get.parameters;
    final inviteCode = params['inviteCode'];

    if (inviteCode != null && inviteCode.isNotEmpty) {
      // Validate the invite code on load
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.validateInviteCode(inviteCode);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceS,
                vertical: AppDimensions.spaceS,
              ),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back,
                    onPressed: () => Get.back(),
                  ),
                  const SizedBox(width: AppDimensions.spaceS),
                  Expanded(
                    child: Text(
                      'Join Event',
                      style: AppTextStyles.headingSmall.copyWith(
                        color: isDark
                            ? AppColors.textMainDark
                            : AppColors.textMainLight,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXL),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                  vertical: AppDimensions.spaceS,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppDimensions.spaceM),

                    // Event Badge / Icon
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.event_available,
                        color: AppColors.primary,
                        size: 48,
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Event Info Section
                    Obx(() {
                      final event = _controller.currentEvent.value;
                      final isLoading = _controller.isLoading.value;
                      final hasError = _controller.errorMessage.value.isNotEmpty;

                      if (isLoading) {
                        return Column(
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: AppDimensions.spaceM),
                            Text(
                              'Loading event details...',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isDark
                                    ? AppColors.textSubDark
                                    : AppColors.textSubLight,
                              ),
                            ),
                          ],
                        );
                      }

                      if (hasError) {
                        return Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppDimensions.spaceM),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMedium,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: AppColors.error,
                                  ),
                                  const SizedBox(width: AppDimensions.spaceS),
                                  Expanded(
                                    child: Text(
                                      _controller.errorMessage.value,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppDimensions.spaceM),
                            Text(
                              'Please check your invite code and try again.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isDark
                                    ? AppColors.textSubDark
                                    : AppColors.textSubLight,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      }

                      if (event == null) {
                        return Text(
                          'Enter an invite code to join this event.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: isDark
                                ? AppColors.textSubDark
                                : AppColors.textSubLight,
                          ),
                          textAlign: TextAlign.center,
                        );
                      }

                      return Column(
                        children: [
                          Text(
                            'You\'re invited to',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: isDark
                                  ? AppColors.textSubDark
                                  : AppColors.textSubLight,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceS),
                          Text(
                            event.name,
                            style: AppTextStyles.displayMedium.copyWith(
                              color: isDark
                                  ? AppColors.textMainDark
                                  : AppColors.textMainLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppDimensions.spaceS),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spaceM,
                              vertical: AppDimensions.spaceS,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLarge,
                              ),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.qr_code,
                                  size: 16,
                                  color: isDark
                                      ? AppColors.textSubDark
                                      : AppColors.textSubLight,
                                ),
                                const SizedBox(width: AppDimensions.spaceXS),
                                Text(
                                  'CODE: ${event.inviteCode}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: isDark
                                        ? AppColors.textSubDark
                                        : AppColors.textSubLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),

                    const SizedBox(height: AppDimensions.spaceXL * 2),

                    // Description
                    Text(
                      'Sign in with Google to start capturing photos',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.textSubDark
                            : AppColors.textSubLight,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Google Sign-In Button (Only)
                    Obx(
                      () => _GoogleSignInButton(
                        onPressed: _controller.isAuthenticated.value ||
                                _controller.currentEvent.value == null
                            ? null
                            : _controller.guestSignInWithGoogle,
                        isLoading: _controller.isLoading.value,
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Privacy Note
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceM),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: isDark
                                ? AppColors.textSubDark
                                : AppColors.textSubLight,
                          ),
                          const SizedBox(width: AppDimensions.spaceS),
                          Expanded(
                            child: Text(
                              'Your sign-in is temporary and only lasts while this tab is open. No account is created.',
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? AppColors.textSubDark
                                    : AppColors.textSubLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceM),
                  ],
                ),
              ),
            ),

            // Footer - Terms
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
              ),
              child: Text(
                'By signing in, you agree to share photos with this event.',
                style: AppTextStyles.caption.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceM),
          ],
        ),
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _GoogleSignInButton({
    required this.onPressed,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        height: AppDimensions.buttonHeightMedium,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isDark ? AppColors.borderDark : const Color(0xFFE6E0DB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              )
            else ...[
              // Google G icon
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                child: Text(
                  'G',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange[600],
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'Continue with Google',
                style: AppTextStyles.buttonMedium.copyWith(
                  color: isDark ? AppColors.textMainDark : AppColors.textMainLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
