import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../main.dart' show appFor, AppFor;

class CaptureConfirmationScreen extends StatefulWidget {
  const CaptureConfirmationScreen({super.key});

  @override
  State<CaptureConfirmationScreen> createState() =>
      _CaptureConfirmationScreenState();
}

class _CaptureConfirmationScreenState extends State<CaptureConfirmationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;

  // Get arguments from navigation
  final RxInt photoNumber =
      ((Get.arguments as Map<String, dynamic>?)?['photoNumber'] as int? ?? 24)
          .obs;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _checkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Column(
        children: [
          // Top Bar with Event Name
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              child: Center(
                child: Text(
                  "Sarah's Birthday Bash",
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark
                        ? Colors.white.withOpacity(0.7)
                        : AppColors.textMainLight.withOpacity(0.7),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ),

          // Main Content Area
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceL,
                  vertical: AppDimensions.spaceM,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success Icon
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Transform.scale(
                                scale: _checkAnimation.value,
                                child: const Icon(
                                  Icons.check,
                                  color: AppColors.primary,
                                  size: 48,
                                  weight: 3,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Polaroid Preview with Tilt
                    _PolaroidPreview(
                      photoNumber: photoNumber.value,
                      isDark: isDark,
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Headline
                    Text(
                      'Nice shot!',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: isDark ? Colors.white : AppColors.textMainLight,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: AppDimensions.spaceXS),

                    // Body Text
                    Text(
                      'Your photo has been successfully added to the event album.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDark ? AppColors.gray300 : AppColors.gray600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Actions
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceL),
            child: Column(
              children: [
                // Primary Action - Take Another Shot
                GestureDetector(
                  onTapDown: (_) => HapticFeedback.lightImpact(),
                  onTapUp: (_) {
                    Get.back();
                  },
                  child: Container(
                    width: double.infinity,
                    height: AppDimensions.buttonHeightLarge,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt, color: Colors.white, size: 24),
                        SizedBox(width: AppDimensions.spaceS),
                        Text(
                          'Take Another Shot',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.spaceS),

                // Secondary Action - Dynamic based on appFor mode
                GestureDetector(
                  onTap: () {
                    if (appFor == AppFor.guest) {
                      // Guest mode: Return to consent screen to take more photos
                      Get.back(); // Returns to GuestConsentScreen
                    } else {
                      // Host mode: Go back to home/welcome
                      Get.offAllNamed(AppRoutes.welcome);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: AppDimensions.buttonHeightMedium,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusFull,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        appFor == AppFor.guest ? 'Back to Event' : 'Back to Home',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: isDark ? AppColors.gray300 : AppColors.gray600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: AppDimensions.spaceM),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolaroidPreview extends StatefulWidget {
  final int photoNumber;
  final bool isDark;

  const _PolaroidPreview({required this.photoNumber, required this.isDark});

  @override
  State<_PolaroidPreview> createState() => _PolaroidPreviewState();
}

class _PolaroidPreviewState extends State<_PolaroidPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _tiltController;
  late Animation<double> _tiltAnimation;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _tiltAnimation = Tween<double>(
      begin: -0.03,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _tiltController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _tiltController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        _tiltController.forward();
      },
      onExit: (_) {
        _tiltController.reverse();
      },
      child: AnimatedBuilder(
        animation: _tiltAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _tiltAnimation.value,
            child: Container(
              width: 256,
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF262626) : Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Photo Area
                  Container(
                    padding: const EdgeInsets.all(12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: AspectRatio(
                        aspectRatio: 4 / 5,
                        child: Container(
                          decoration: BoxDecoration(
                            color: widget.isDark
                                ? AppColors.gray700
                                : AppColors.gray200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                'https://lh3.googleusercontent.com/aida-public/AB6AXuAZfNDUE1OEQC651FEWZ_0Xgn6hxqeo-28gM3idGak8yta-o2bmwAfCh5omGcyrA0c95gaYcDKrsUQHZSRoAh4JjzlmZla5SA1nrn748sp5A_ry-2jzenViXUdjPPIyL3FMz5D9ocI6aEzYbTrXTgZbMNidFCOva5IVjnYGqoMtAqzPhl6mDpxENXvzBBmWOs0NvFWv4zbvmYLkWxZPjUgbS7VSTlS7h6YfYSloyWH0WQIZgW7q8K1RLJcuh8yglybgpGKEodlaQ1g',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: widget.isDark
                                        ? AppColors.gray700
                                        : AppColors.gray200,
                                    child: const Icon(
                                      Icons.image,
                                      size: 64,
                                      color: AppColors.gray500,
                                    ),
                                  );
                                },
                              ),
                              // Orange filter overlay
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Photo Number
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '#${widget.photoNumber.toString().padLeft(3, '0')}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.gray400,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
