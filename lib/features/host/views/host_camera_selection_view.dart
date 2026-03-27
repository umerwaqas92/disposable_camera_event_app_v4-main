import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../controllers/host_dashboard_controller.dart';
import '../../../data/models/event_model.dart';

class HostCameraSelectionView extends StatelessWidget {
  const HostCameraSelectionView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HostDashboardController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Selection Header
        _buildHeader(isDark),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceM,
              vertical: AppDimensions.spaceM,
            ),
            children: [
              Text(
                'ACTIVE EVENTS',
                style: AppTextStyles.labelLarge.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray600,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceM),
              Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.activeEvents.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Text(
                        'No active events found',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                    ),
                  );
                }

                return Column(
                  children: controller.activeEvents
                      .map(
                        (event) =>
                            _CameraEventCard(event: event, isDark: isDark),
                      )
                      .toList(),
                );
              }),
              const SizedBox(height: AppDimensions.spaceL),

              // Info box
              Container(
                padding: const EdgeInsets.all(AppDimensions.spaceM),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Select an active event to start taking photos. Photos will be hidden until the reveal date.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isDark
                              ? AppColors.gray200
                              : AppColors.textMainLight,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceM,
      ),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : AppColors.backgroundLight)
            .withOpacity(0.95),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.gray800 : AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Select Camera',
                style: AppTextStyles.headingLarge.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceS),
            _HeaderIcon(icon: Icons.search, isDark: isDark),
            const SizedBox(width: AppDimensions.spaceS),
            _HeaderIcon(icon: Icons.notifications_none, isDark: isDark),
          ],
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final bool isDark;

  const _HeaderIcon({required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2219) : Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
        ],
      ),
      child: Icon(
        icon,
        color: isDark ? Colors.white : AppColors.textMainLight,
        size: 20,
      ),
    );
  }
}

class _CameraEventCard extends StatelessWidget {
  final EventModel event;
  final bool isDark;

  const _CameraEventCard({required this.event, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HostDashboardController>();

    // Get real photo count from controller
    final photoCount = controller.getPhotoCount(event.id);
    final isFull = photoCount >= event.rollSize;
    final isLive = true;
    final coverUrl = event.coverUrl ?? '';
    final name = event.name;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2219) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isDark ? AppColors.gray800 : AppColors.gray100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Banner Image
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (coverUrl.isNotEmpty)
                  Image.network(
                    coverUrl,
                    fit: BoxFit.cover,
                    color: isFull ? Colors.black.withOpacity(0.2) : null,
                    colorBlendMode: isFull ? BlendMode.darken : null,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: isDark ? AppColors.gray800 : AppColors.gray200,
                      child: Icon(
                        Icons.image_not_supported,
                        color: isDark ? AppColors.gray600 : AppColors.gray400,
                      ),
                    ),
                  )
                else
                  Container(
                    color: isDark ? AppColors.gray800 : AppColors.gray200,
                    child: Icon(
                      Icons.image_not_supported,
                      color: isDark ? AppColors.gray600 : AppColors.gray400,
                    ),
                  ),
                if (isLive)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LivePulseDot(),
                          const SizedBox(width: 6),
                          Text(
                            'LIVE',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Info
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceM),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.headingSmall.copyWith(
                          color: isDark
                              ? Colors.white
                              : AppColors.textMainLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isFull ? Icons.block : Icons.photo_camera,
                            size: 16,
                            color: isDark
                                ? AppColors.gray400
                                : AppColors.gray600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isFull
                                ? 'Roll full'
                                : '${event.rollSize - photoCount} shots remaining',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceM),
                // Select button
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: isFull
                          ? null
                          : () => Get.toNamed(
                              AppRoutes.hostCamera,
                              arguments: {'eventId': event.id},
                            ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isFull
                            ? (isDark ? AppColors.gray800 : AppColors.gray200)
                            : AppColors.primary,
                        disabledBackgroundColor: isDark
                            ? AppColors.gray800
                            : AppColors.gray200,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: isDark
                            ? AppColors.gray500
                            : AppColors.gray400,
                        elevation: isFull ? 0 : 4,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                        ),
                      ),
                      child: Text(
                        isFull ? 'Full' : 'Select',
                        style: AppTextStyles.labelLarge.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceS),
                // Review button
                SizedBox(
                  width: 90,
                  height: 40,
                  child: OutlinedButton(
                    onPressed: () => Get.toNamed(
                      AppRoutes.hostPhotoReview,
                      arguments: {'eventId': event.id},
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    child: Text(
                      'Review',
                      style: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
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

class _LivePulseDot extends StatefulWidget {
  @override
  State<_LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<_LivePulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: 0.5, end: 1.2).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Transform.scale(
                scale: _animation.value * 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        );
      },
    );
  }
}
