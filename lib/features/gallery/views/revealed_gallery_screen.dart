import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../controllers/revealed_gallery_controller.dart';

class RevealedGalleryScreen extends StatefulWidget {
  const RevealedGalleryScreen({super.key});

  @override
  State<RevealedGalleryScreen> createState() => _RevealedGalleryScreenState();
}

class _RevealedGalleryScreenState extends State<RevealedGalleryScreen> {
  late final RevealedGalleryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(RevealedGalleryController());
  }

  @override
  void dispose() {
    Get.delete<RevealedGalleryController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () => _controller.fetchEventData(),
            color: AppColors.primary,
            backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                // Header
                _buildHeader(isDark),

                // Stats
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceM,
                    vertical: AppDimensions.spaceS,
                  ),
                  child: Obx(
                    () => Center(
                      child: Text(
                        '${_controller.photoCount} Memories • Unlocked recently',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),

                // Auto-playing Slideshow
                _AutoPlaySlideshow(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceM),

                // Collections
                _CollectionsSection(isDark: isDark),

                // Sticky Sub-header
                _StickySubHeader(isDark: isDark),

                // Photo Grid
                _PhotoGrid(isDark: isDark),

                // Loading indicator at bottom
                _LoadingIndicator(isDark: isDark),
              ],
            ),
          ),

          // FAB
          Positioned(
            bottom: 24,
            right: 24,
            child: FloatingActionButton(
              onPressed: () {},
              backgroundColor: AppColors.primary,
              elevation: 8,
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceM,
          vertical: AppDimensions.spaceM,
        ),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
            0.95,
          ),
          border: Border(
            bottom: BorderSide(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : AppColors.gray200,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Row(
            children: [
              // Back Button
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Icon(
                    Icons.arrow_back,
                    color: isDark ? Colors.white : AppColors.textMainLight,
                  ),
                ),
              ),

              // Title
              Expanded(
                child: Text(
                  _controller.event.value?.name ?? "Loading...",
                  style: AppTextStyles.headingSmall.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // Export Button
              GestureDetector(
                onTap: () {
                  if (_controller.event.value != null) {
                    Get.toNamed(
                      AppRoutes.galleryExport,
                      arguments: _controller.event.value,
                    );
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Icon(
                    Icons.ios_share,
                    color: isDark ? Colors.white : AppColors.textMainLight,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _AutoPlaySlideshow({required bool isDark}) {
    return Obx(() {
      final photos = _controller.photos;

      if (photos.isEmpty) {
        // Fallback to loading state
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              color: isDark ? AppColors.gray800 : AppColors.gray200,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Center(
              child: Text(
                'Loading memories...',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                ),
              ),
            ),
          ),
        );
      }

      final currentIndex = _controller.currentSlideIndex.value;
      final currentPhoto = photos[currentIndex % photos.length];

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
        child: GestureDetector(
          onTap: () => _controller.toggleSlideShowPlayback(),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : AppColors.gray100,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Slideshow container
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppDimensions.radiusMedium),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      children: [
                        // Animated image slideshow
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 800),
                          transitionBuilder: (child, animation) {
                            // Random animation type
                            final animType = currentIndex % 3;

                            if (animType == 0) {
                              // Slide from right
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(1, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              );
                            } else if (animType == 1) {
                              // Slide from left
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(-1, 0),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              );
                            } else {
                              // Fade transition
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            }
                          },
                          child: Image.network(
                            currentPhoto.photoUrl,
                            key: ValueKey(currentPhoto.id),
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: isDark
                                    ? AppColors.gray800
                                    : AppColors.gray200,
                                child: const Center(
                                  child: Icon(Icons.image_not_supported),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: isDark
                                    ? AppColors.gray800
                                    : AppColors.gray200,
                              );
                            },
                          ),
                        ),

                        // Dark overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.4),
                              ],
                            ),
                          ),
                        ),

                        // Play/Pause button
                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _controller.isSlideShowPlaying.value
                                  ? Icons.pause
                                  : Icons.play_arrow,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),

                        // Progress indicator
                        Positioned(
                          bottom: 8,
                          left: 16,
                          right: 16,
                          child: Row(
                            children: List.generate(
                              photos.length > 10 ? 10 : photos.length,
                              (index) {
                                final actualIndex =
                                    currentIndex % photos.length;
                                return Expanded(
                                  child: Container(
                                    height: 2,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: index == actualIndex
                                          ? AppColors.primary
                                          : Colors.white.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(1),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Info section
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceM),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Event Memories',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textMainLight,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${currentIndex + 1} of ${photos.length} photos',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: isDark
                                    ? AppColors.gray400
                                    : AppColors.gray500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusSmall,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _controller.isSlideShowPlaying.value
                                ? 'Playing'
                                : 'Paused',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _CollectionsSection({required bool isDark}) {
    return Obx(() {
      final collections = _controller.collections;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Collections',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: collections.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final collection = collections[index];
                  return Obx(() {
                    final isSelected =
                        _controller.selectedCollection.value ==
                        collection['name'];
                    return _CollectionCard(
                      key: ValueKey('coll_${collection['name']}'),
                      collection: collection,
                      isSelected: isSelected,
                      onTap: () {
                        _controller.selectedCollection.value =
                            collection['name'];
                      },
                      isDark: isDark,
                    );
                  });
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _CollectionCard({
    Key? key,
    required Map<String, dynamic> collection,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 130, // Increased width
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : (isDark ? Colors.white.withOpacity(0.05) : Colors.white),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: isSelected
              ? null
              : Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : AppColors.gray200,
                ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 4,
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.2)
                    : AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                color: isSelected ? Colors.white : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 8), // Reduced spacing
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${collection['name']} Media',
                    maxLines: 2, // Allow wrapping
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 10,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white : AppColors.textMainLight),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${collection['count']} Items',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 9, // Slightly smaller count
                      color: isSelected
                          ? Colors.white.withOpacity(0.8)
                          : (isDark ? AppColors.gray400 : AppColors.gray500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _StickySubHeader({required bool isDark}) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceM,
          vertical: 8, // Reduced from 12
        ),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
            0.95,
          ),
          border: Border(
            bottom: BorderSide(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : AppColors.gray200.withOpacity(0.6),
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  '${_controller.selectedCollection.value} Media',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.gray700 : AppColors.gray200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${_controller.collectionCount}',
                    style: AppTextStyles.caption.copyWith(
                      color: isDark ? AppColors.gray300 : AppColors.gray600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _PhotoGrid({required bool isDark}) {
    return Obx(() {
      final photos = _controller.filteredPhotos;

      if (photos.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceL),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.photo_library_outlined,
                  size: 48,
                  color: isDark ? AppColors.gray600 : AppColors.gray400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No photos yet',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark ? AppColors.gray400 : AppColors.gray600,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
        child: GridView.builder(
          padding: EdgeInsets.zero, // Ensure no extra top padding
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: photos.length,
          itemBuilder: (context, index) {
            final photo = photos[index];
            return _PhotoGridItem(
              photo: photo,
              isDark: isDark,
              onTap: () => _showPhotoPreview(context, photo, isDark),
            );
          },
        ),
      );
    });
  }

  Widget _PhotoGridItem({
    required dynamic photo,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1 / 1.25,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.network(
              photo.photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: isDark ? AppColors.gray800 : AppColors.gray200,
                );
              },
            ),

            // Gradient Overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: MediaQuery.of(context).size.width * 0.5 * 1.25 / 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                  ),
                ),
              ),
            ),

            // User Attribution
            Positioned(
              left: 12,
              bottom: 12,
              child: Row(
                children: [
                  // User Avatar
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Center(
                      child: Text(
                        photo.userId.length >= 2
                            ? photo.userId.substring(0, 2).toUpperCase()
                            : 'G',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // User info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Guest',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _formatTime(photo.capturedAt),
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} ${dateTime.hour >= 12 ? 'PM' : 'AM'}';
  }

  void _showPhotoPreview(BuildContext context, dynamic photo, bool isDark) {
    Get.dialog(
      Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Full Screen Image
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Center(
                child: Image.network(
                  photo.photoUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                        size: 64,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Top Bar: Back Arrow
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Info Overlay
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Captured by Guest',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(photo.capturedAt),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      useSafeArea: false,
    );
  }

  Widget _LoadingIndicator({required bool isDark}) {
    return Obx(() {
      if (!_controller.isLoading.value) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : AppColors.gray200,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                ),
                child: Center(child: _PulsingPlaceholder(isDark: isDark)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : AppColors.gray200,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                ),
                child: Center(child: _PulsingPlaceholder(isDark: isDark)),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _PulsingPlaceholder extends StatefulWidget {
  final bool isDark;

  const _PulsingPlaceholder({required this.isDark});

  @override
  State<_PulsingPlaceholder> createState() => _PulsingPlaceholderState();
}

class _PulsingPlaceholderState extends State<_PulsingPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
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
        return Opacity(
          opacity: _animation.value,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.gray700 : AppColors.gray300,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
