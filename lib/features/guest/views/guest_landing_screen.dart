import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';

class GuestLandingScreen extends StatelessWidget {
  const GuestLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Background decorative elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: AppDimensions.spaceL),

                // Event Badge
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceS,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusMedium,
                      ),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.1)
                            : AppColors.gray100,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pulsing dot
                        Stack(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.75),
                                    spreadRadius: 4,
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                            // Animated pulse ring
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 1500),
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: 1 + value,
                                  child: Opacity(
                                    opacity: 1 - value,
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onEnd: () {
                                // Restart animation
                              },
                            ),
                            // Note: For continuous animation, we'd use an AnimationController
                            // This is a simplified version
                          ],
                        ),
                        const SizedBox(width: AppDimensions.spaceXS),
                        Text(
                          'JOINING:',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: isDark
                                ? AppColors.gray300
                                : AppColors.gray500,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spaceXS),
                        Flexible(
                          child: Text(
                            'Sarah & Tom\'s Wedding',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? AppColors.textMainDark
                                  : const Color(0xFF1E293B),
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceL,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Hero Camera Icon
                          _HeroCameraIcon(isDark: isDark),

                          const SizedBox(height: AppDimensions.spaceL),

                          // Headline
                          Text(
                            'Add your point of view.',
                            style: AppTextStyles.displayMedium.copyWith(
                              color: isDark
                                  ? AppColors.textMainDark
                                  : const Color(0xFF0F172A),
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: AppDimensions.spaceS),

                          // Subtext
                          Text(
                            'No app download required. Photos are automatically uploaded to the shared guestbook.',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray500,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                          ),

                          const SizedBox(height: AppDimensions.spaceXL),

                          // Action Button
                          AppPrimaryButton(
                            text: 'Enable Camera & Start',
                            onPressed: () =>
                                Get.toNamed(AppRoutes.guestConsent),
                            width: double.infinity,
                            icon: Icons.camera,
                          ),

                          const SizedBox(height: AppDimensions.spaceS),

                          // Privacy Assurance
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.verified_user,
                                size: 14,
                                color: isDark
                                    ? AppColors.gray500
                                    : AppColors.gray400,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Safe & Secure. No other data is accessed.',
                                style: AppTextStyles.caption.copyWith(
                                  color: isDark
                                      ? AppColors.gray500
                                      : AppColors.gray400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Footer
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceL),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Terms',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spaceS,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.gray700
                                  : AppColors.gray300,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(
                            'Privacy',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceXS),
                      Text(
                        '© 2024 POV Camera App',
                        style: AppTextStyles.caption.copyWith(
                          color: isDark ? AppColors.gray600 : AppColors.gray300,
                        ),
                      ),
                    ],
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

class _HeroCameraIcon extends StatefulWidget {
  final bool isDark;

  const _HeroCameraIcon({required this.isDark});

  @override
  State<_HeroCameraIcon> createState() => _HeroCameraIconState();
}

class _HeroCameraIconState extends State<_HeroCameraIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 0.5, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Column(
          children: [
            // Glow effect
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 40 * _pulseAnimation.value,
                      spreadRadius: 10 * _pulseAnimation.value,
                    ),
                  ],
                ),
              ),
            ),
            // Camera icon container
            Transform.translate(
              offset: const Offset(0, -60),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: widget.isDark
                        ? Colors.white.withOpacity(0.1)
                        : AppColors.gray50,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.photo_camera_outlined,
                  color: AppColors.primary,
                  size: 64,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
