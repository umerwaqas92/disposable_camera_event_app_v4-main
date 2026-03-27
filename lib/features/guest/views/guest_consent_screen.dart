import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/icon_button.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../controllers/guest_session_controller.dart';

class GuestConsentScreen extends StatefulWidget {
  const GuestConsentScreen({super.key});

  @override
  State<GuestConsentScreen> createState() => _GuestConsentScreenState();
}

class _GuestConsentScreenState extends State<GuestConsentScreen> {
  final RxBool agreedToTerms = false.obs;
  late final GuestSessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<GuestSessionController>();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceS,
                vertical: AppDimensions.spaceS,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A120B) : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back_ios_new,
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

            // Main Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                ),
                children: [
                  const SizedBox(height: AppDimensions.spaceS),

                  // Headline
                  Text(
                    'You are joining...',
                    style: AppTextStyles.displayMedium.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceS),

                  // Event Card - Dynamic content from GuestSessionController
                  Obx(() {
                    final event = _controller.currentEvent.value;

                    // Show loading state if no event yet
                    if (event == null) {
                      return Container(
                        padding: const EdgeInsets.all(AppDimensions.spaceL),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }

                    return Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceM),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2219) : Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusLarge,
                        ),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : AppColors.gray100,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.name,
                                  style: AppTextStyles.headingLarge.copyWith(
                                    color: isDark
                                        ? Colors.white
                                        : AppColors.textMainLight,
                                  ),
                                ),
                                const SizedBox(height: AppDimensions.spaceXS),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      color: AppColors.primary,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Hosted by ${_controller.isEventActive ? 'Host' : 'Event Host'}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: isDark
                                            ? AppColors.gray400
                                            : AppColors.textSubLight,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.key,
                                      color: AppColors.primary,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'CODE: #${event.inviteCode}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: isDark
                                            ? AppColors.gray400
                                            : AppColors.textSubLight,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceM),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMedium,
                            ),
                            child: event.coverUrl != null
                                ? Image.network(
                                    event.coverUrl!,
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return _buildPlaceholderImage(isDark);
                                    },
                                  )
                                : _buildPlaceholderImage(isDark),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: AppDimensions.spaceM),

                  // Privacy Section Title
                  Text(
                    'Safe & Private Capture',
                    style: AppTextStyles.headingSmall.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your privacy is built-in by design.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark
                          ? AppColors.gray400
                          : AppColors.textSubLight,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceM),

                  // Privacy Feature Cards
                  _PrivacyCard(
                    icon: Icons.location_off,
                    title: 'No GPS Tracking',
                    description: 'Location data is never recorded.',
                  ),

                  const SizedBox(height: AppDimensions.spaceS),

                  _PrivacyCard(
                    icon: Icons.fingerprint,
                    title: 'Anonymous Metadata',
                    description: 'EXIF data is stripped instantly.',
                  ),

                  const SizedBox(height: AppDimensions.spaceS),

                  _PrivacyCard(
                    icon: Icons.hourglass_bottom,
                    title: 'Auto-Expiry',
                    description: 'Event album locks in 24 hours.',
                  ),

                  const SizedBox(height: AppDimensions.spaceL),

                  // Consent Checkbox
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.spaceS),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(
                          () => GestureDetector(
                            onTap: () =>
                                agreedToTerms.value = !agreedToTerms.value,
                            child: Container(
                              width: 24,
                              height: 24,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: agreedToTerms.value
                                    ? AppColors.primary
                                    : (isDark
                                          ? AppColors.gray700
                                          : AppColors.gray300),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: agreedToTerms.value
                                      ? AppColors.primary
                                      : (isDark
                                            ? AppColors.gray600
                                            : AppColors.gray300),
                                  width: 2,
                                ),
                              ),
                              child: agreedToTerms.value
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 16,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spaceS),
                        Expanded(
                          child: Text(
                            'I agree to share photos taken in this session with the event host and understand they will be visible to other guests.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.gray300
                                  : const Color(0xFF4E463F),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceL * 2),
                ],
              ),
            ),

            // Fixed Bottom Action Area
            Container(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1A120B) : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : AppColors.gray100,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Obx(
                      () => AppPrimaryButton(
                        text: 'Accept & Open Camera',
                        onPressed: agreedToTerms.value
                            ? () => Get.toNamed(AppRoutes.guestCamera)
                            : null,
                        width: double.infinity,
                        icon: Icons.photo_camera,
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceS),

                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.gray400
                              : AppColors.textSubLight,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage(bool isDark) {
    return Container(
      width: 96,
      height: 96,
      color: isDark ? AppColors.gray800 : AppColors.gray200,
      child: Icon(
        Icons.image,
        color: isDark ? AppColors.gray600 : AppColors.gray400,
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PrivacyCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isDark ? Colors.transparent : AppColors.gray200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: AppDimensions.iconMedium,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark ? AppColors.gray400 : AppColors.textSubLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
