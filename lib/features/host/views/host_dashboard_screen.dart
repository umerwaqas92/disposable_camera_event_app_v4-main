import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../profile/views/profile_settings_screen.dart';
import '../controllers/host_dashboard_controller.dart';
import '../../../data/models/event_model.dart';
import 'package:intl/intl.dart';

enum EventStatus { upcoming, active, developing, revealed, revealsIn }

class HostDashboardScreen extends StatefulWidget {
  const HostDashboardScreen({super.key});

  @override
  State<HostDashboardScreen> createState() => _HostDashboardScreenState();
}

class _HostDashboardScreenState extends State<HostDashboardScreen> {
  final controller = Get.put(HostDashboardController());
  final RxInt currentTab = 0.obs; // 0 = Events, 1 = Profile
  final RxInt selectedEventTab = 0.obs; // 0 = Active, 1 = Past

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Obx(
        () => Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: currentTab.value,
                children: [
                  // Tab 0: Events
                  TickerMode(
                    enabled: currentTab.value == 0,
                    child: _buildEventsTab(isDark),
                  ),

                  // Tab 1: Profile
                  TickerMode(
                    enabled: currentTab.value == 1,
                    child: const ProfileSettingsScreen(isEmbedded: true),
                  ),
                ],
              ),
            ),

            // Floating Action Button (Only show on Events tab)
            if (currentTab.value == 0)
              Positioned(
                bottom: 100,
                right: 24,
                child: FloatingActionButton(
                  onPressed: () => Get.toNamed(AppRoutes.createEvent),
                  backgroundColor: AppColors.primary,
                  elevation: 8,
                  child: const Icon(Icons.add, size: 28, color: Colors.white),
                ),
              ),

            // Bottom Navigation
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomNavigationBar(
                currentIndex: currentTab.value,
                onTap: (index) => currentTab.value = index,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsTab(bool isDark) {
    return Column(
      children: [
        // Header
        _buildHeader(isDark),

        // Segmented Control
        _buildSegmentedControl(isDark),

        // Events List
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            final events = selectedEventTab.value == 0
                ? controller.activeEvents
                : controller.pastEvents;

            if (events.isEmpty) {
              return Center(
                child: Text(
                  'No ${selectedEventTab.value == 0 ? 'active' : 'past'} events found',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.gray500,
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.fetchEvents(),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                  vertical: AppDimensions.spaceS,
                ),
                itemCount: events.length + 1,
                itemBuilder: (context, index) {
                  if (index == events.length)
                    return const SizedBox(height: 120);
                  final event = events[index];
                  return _EventCard(
                    event: event,
                    isDark: isDark,
                    controller: controller,
                    onTap: () {
                      if (selectedEventTab.value == 0) {
                        Get.toNamed(
                          AppRoutes.eventDetails,
                          arguments: {'eventId': event.id},
                        );
                      } else {
                        Get.toNamed(
                          AppRoutes.revealedGallery,
                          arguments: {'eventId': event.id},
                        );
                      }
                    },
                  );
                },
              ),
            );
          }),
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
                'My Events',
                style: AppTextStyles.headingLarge.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceM,
      ),
      child: Obx(
        () => Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF3A2E24) : const Color(0xFFE6E2DE),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => selectedEventTab.value = 0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selectedEventTab.value == 0
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Active',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: selectedEventTab.value == 0
                              ? Colors.white
                              : AppColors.gray600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => selectedEventTab.value = 1,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selectedEventTab.value == 1
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSmall,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Past',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: selectedEventTab.value == 1
                              ? Colors.white
                              : AppColors.gray600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final bool isDark;
  final VoidCallback onTap;
  final HostDashboardController controller;

  const _EventCard({
    required this.event,
    required this.isDark,
    required this.onTap,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    EventStatus status;
    if (event.isUpcoming) {
      status = EventStatus.upcoming;
    } else if (event.isCapturing) {
      status = EventStatus.active;
    } else if (event.isDeveloping) {
      status = EventStatus.developing;
    } else {
      status = EventStatus.revealed;
    }

    // Optional: Use revealsIn if we want to show countdown
    String? revealsInText;
    if (status == EventStatus.developing) {
      final diff = event.computedRevealAt.difference(DateTime.now());
      if (diff.inHours > 0) {
        revealsInText = 'REVEALS IN ${diff.inHours}H';
        status = EventStatus.revealsIn;
      } else if (diff.inMinutes > 0) {
        revealsInText = 'REVEALS IN ${diff.inMinutes}M';
        status = EventStatus.revealsIn;
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.spaceM),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2219) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppColors.gray800 : AppColors.gray100,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StatusBadge(status: status, label: revealsInText),
                  const SizedBox(height: 12),
                  Text(
                    event.name,
                    style: AppTextStyles.headingSmall.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: AppColors.gray500,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${DateFormat('MMM dd').format(event.startTime)} • Ends in 4h', // TODO: Calculate actual ends in
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Obx(
                        () => _StatItem(
                          icon: Icons.group_outlined,
                          value: controller.getGuestCount(event.id).toString(),
                          isDark: isDark,
                          status: status,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Obx(
                        () => _StatItem(
                          icon: Icons.photo_camera_outlined,
                          value: controller.getPhotoCount(event.id).toString(),
                          isDark: isDark,
                          status: status,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _EventCover(
                    coverUrl:
                        (event.coverUrl != null && event.coverUrl!.isNotEmpty)
                        ? (event.coverUrl!.startsWith('http')
                              ? event.coverUrl!
                              : 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&q=80&w=800')
                        : 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&q=80&w=800',
                    status: status,
                    isDark: isDark,
                    fullWidth: true,
                  ),
                ),
              ),
            ),
            if (status == EventStatus.active ||
                status == EventStatus.upcoming) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed(
                      AppRoutes.hostCamera,
                      arguments: {'eventId': event.id},
                    );
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_camera,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Open Camera',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final EventStatus status;
  final String? label;

  const _StatusBadge({required this.status, this.label});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case EventStatus.upcoming:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.gray200,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today, size: 14, color: AppColors.gray600),
              const SizedBox(width: 4),
              Text(
                'UPCOMING',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.gray600,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case EventStatus.active:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingDot(),
              const SizedBox(width: 4),
              Text(
                'ACTIVE',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case EventStatus.developing:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.gray200,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            border: Border.all(color: AppColors.gray300),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock, size: 14, color: AppColors.gray600),
              const SizedBox(width: 4),
              Text(
                'DEVELOPING',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.gray600,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case EventStatus.revealed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, size: 14, color: AppColors.success),
              const SizedBox(width: 4),
              Text(
                'REVEALED',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      case EventStatus.revealsIn:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timelapse, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                label ?? 'DEVELOPING',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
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
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(_controller);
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
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.75),
                shape: BoxShape.circle,
              ),
              child: Transform.scale(
                scale: _animation.value * 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.3),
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

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final bool isDark;
  final EventStatus status;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.isDark,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isPastEvent =
        status == EventStatus.developing || status == EventStatus.revealed;

    // For past events, don't show the camera icon, just show the count
    if (isPastEvent && icon == Icons.photo_camera_outlined) {
      return Text(
        value,
        style: AppTextStyles.bodyMedium.copyWith(
          color: isDark ? Colors.white : AppColors.textMainLight,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      );
    }

    return Row(
      children: [
        Icon(
          icon,
          color: isPastEvent ? AppColors.gray400 : AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: isDark ? Colors.white : AppColors.textMainLight,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

class _EventCover extends StatelessWidget {
  final String coverUrl;
  final EventStatus status;
  final bool isDark;
  final bool fullWidth;

  const _EventCover({
    required this.coverUrl,
    required this.status,
    required this.isDark,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isBlurred =
        status == EventStatus.developing || status == EventStatus.revealsIn;

    return ClipRRect(
      borderRadius: fullWidth
          ? BorderRadius.circular(16)
          : const BorderRadius.only(
              topRight: Radius.circular(AppDimensions.radiusMedium),
              bottomRight: Radius.circular(AppDimensions.radiusMedium),
            ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            coverUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: isDark ? AppColors.gray800 : AppColors.gray200,
              child: Icon(
                Icons.image,
                color: isDark ? AppColors.gray600 : AppColors.gray400,
              ),
            ),
          ),
          if (isBlurred)
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(
                  status == EventStatus.developing ? 0.2 : 0.1,
                ),
              ),
              child: BackdropFilter(
                filter: ColorFilter.mode(
                  Colors.black.withOpacity(
                    status == EventStatus.developing ? 0.3 : 0.15,
                  ),
                  BlendMode.srcOver,
                ),
                child: Container(color: Colors.transparent),
              ),
            ),
          if (isBlurred)
            Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  status == EventStatus.developing
                      ? Icons.visibility_off
                      : Icons.hourglass_top,
                  color: Colors.white.withOpacity(0.9),
                  size: 32,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const _BottomNavigationBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2219) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.gray800 : AppColors.gray200,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 8, // Reduced from 12
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem(
                icon: Icons.event_note,
                label: 'Events',
                isActive: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavBarItem(
                icon: Icons.person,
                label: 'Profile',
                isActive: currentIndex == 1,
                onTap: () => onTap(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primary : AppColors.gray400,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: isActive ? AppColors.primary : AppColors.gray400,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
