import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/filters/film_stock_filters.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../controllers/host_camera_controller.dart';

class HostCameraScreen extends StatefulWidget {
  const HostCameraScreen({super.key});

  @override
  State<HostCameraScreen> createState() => _HostCameraScreenState();
}

class _HostCameraScreenState extends State<HostCameraScreen> {
  late final HostCameraController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(HostCameraController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera Preview (Full Screen)
          Obx(() {
            // Show error state
            if (controller.cameraError.value.isNotEmpty) {
              return Container(
                color: Colors.black,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.camera_alt_outlined,
                          size: 64,
                          color: Colors.white54,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Camera Unavailable',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.cameraError.value,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        if (controller.cameraError.value.contains(
                              'simulator',
                            ) ||
                            controller.cameraError.value.contains('emulator') ||
                            controller.cameraError.value.contains('No cameras'))
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'Please use a physical device with a camera to test this feature.',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white54,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // Show camera preview
            if (controller.isCameraInitialized.value &&
                controller.cameraController.value != null) {
              return Center(
                child: Obx(() {
                  final filmStock = controller.currentFilmStock;
                  final filter = FilmStockFilters.getFilter(filmStock);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      ColorFiltered(
                        colorFilter: filter,
                        child: CameraPreview(
                          controller.cameraController.value!,
                        ),
                      ),
                      if (FilmStockFilters.hasVignetteEffect(filmStock))
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  radius: 0.85,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.5),
                                  ],
                                  stops: const [0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              );
            }

            // Show loading
            return Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }),

          // 2. Gradients (Top and Bottom)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 160,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.4), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 256,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                ),
              ),
            ),
          ),

          // 3. Central Viewfinder Overlay
          Center(
            child: Opacity(
              opacity: 0.6,
              child: Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // 4. UI Overlays
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  // Top Row: Close, Timer, Flash
                  _TopBar(controller: controller),

                  const SizedBox(height: 20),

                  // Event Name
                  Obx(
                    () => _EventName(
                      eventName: controller.event.value?.name ?? 'Loading...',
                    ),
                  ),

                  const Spacer(),

                  // Folder Selector
                  _FolderSelector(controller: controller),

                  const SizedBox(height: 24),

                  // Shot Counter
                  _ShotCounter(controller: controller),

                  const SizedBox(height: 20),

                  // Shutter Button
                  _ShutterButton(controller: controller),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // 5. Last Photo Thumbnail (bottom-left)
          _LastPhotoThumbnail(controller: controller),

          // 6. Camera Switch Button (bottom-right)
          Positioned(
            right: 20,
            bottom: 40,
            child: Obx(() {
              // Only show if camera is initialized and not uploading
              if (controller.isCameraInitialized.value &&
                  !controller.isUploading.value) {
                return _CircleButton(
                  icon: Icons.flip_camera_ios,
                  onTap: controller.switchCamera,
                  color: AppColors.backgroundLight,
                  iconColor: AppColors.textMainLight,
                  size: 64,
                  iconSize: 32,
                );
              }
              return const SizedBox.shrink();
            }),
          ),

          // 7. Upload Progress Overlay
          Obx(() {
            if (controller.isUploading.value) {
              return Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        controller.uploadStatus.value,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${controller.uploadProgress.value}%',
                        style: AppTextStyles.headingSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final HostCameraController controller;

  const _TopBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircleButton(icon: Icons.close, onTap: () => Get.back()),
        _FilmStockBadge(controller: controller),
        _FlashButton(controller: controller),
      ],
    );
  }
}

class _FlashButton extends StatelessWidget {
  final HostCameraController controller;

  const _FlashButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return _CircleButton(
        icon: controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
        onTap: controller.toggleFlash,
      );
    });
  }
}

class _EventName extends StatelessWidget {
  final String eventName;

  const _EventName({required this.eventName});

  @override
  Widget build(BuildContext context) {
    return Text(
      eventName,
      style: AppTextStyles.labelLarge.copyWith(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.2,
        shadows: const [
          Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
    );
  }
}

class _FolderSelector extends StatelessWidget {
  final HostCameraController controller;

  const _FolderSelector({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedFolder = controller.selectedFolder.value;

      return GestureDetector(
        onTap: () => _showFolderPicker(context, controller),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.backgroundLight,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder, color: AppColors.primary, size: 20),
              const SizedBox(width: 10),
              Text(
                selectedFolder?.name ?? 'Select Folder',
                style: const TextStyle(
                  color: AppColors.textMainLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more, color: Colors.black45, size: 18),
            ],
          ),
        ),
      );
    });
  }

  void _showFolderPicker(
    BuildContext context,
    HostCameraController controller,
  ) {
    Get.bottomSheet(
      _FolderPickerBottomSheet(controller: controller),
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
    );
  }
}

class _FolderPickerBottomSheet extends StatelessWidget {
  final HostCameraController controller;

  const _FolderPickerBottomSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          ListTile(
            title: const Text(
              'Select Folder',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              onPressed: Get.back,
            ),
          ),

          const Divider(height: 1),

          // Folder list
          Obx(() {
            final folders = controller.folders;
            final selectedFolder = controller.selectedFolder.value;

            if (folders.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No folders yet. Create one to organize your photos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return Column(
              children: folders.map((folder) {
                final isSelected = selectedFolder?.id == folder.id;
                return ListTile(
                  title: Text(
                    folder.name,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    controller.selectFolder(folder);
                    Get.back();
                  },
                );
              }).toList(),
            );
          }),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ShotCounter extends StatelessWidget {
  final HostCameraController controller;

  const _ShotCounter({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final shotsTaken = controller.shotsTaken;
      final totalShots = controller.totalShots;
      final isRollFull = controller.isRollFull;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$shotsTaken',
            style: TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.w800,
              color: isRollFull ? Colors.red : Colors.white,
              height: 1,
              letterSpacing: -2,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '/ $totalShots',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      );
    });
  }
}

class _ShutterButton extends StatelessWidget {
  final HostCameraController controller;

  const _ShutterButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isRollFull = controller.isRollFull;
      return GestureDetector(
        onTap: isRollFull ? null : controller.capturePhoto,
        child: Opacity(
          opacity: isRollFull ? 0.5 : 1.0,
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 5),
              color: Colors.white.withOpacity(0.1),
            ),
            child: Center(
              child: Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final Color? iconColor;
  final double? size;
  final double? iconSize;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.iconColor,
    this.size,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size ?? 44,
        height: size ?? 44,
        decoration: BoxDecoration(
          color: color ?? AppColors.backgroundLight,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: iconColor ?? AppColors.textMainLight,
          size: iconSize ?? 24,
        ),
      ),
    );
  }
}

class _FilmStockBadge extends StatelessWidget {
  final HostCameraController controller;

  const _FilmStockBadge({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final filmStock = controller.currentFilmStock;
      return GestureDetector(
        onTap: () => _showFilmStockPicker(context, controller),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_getFilmStockIcon(filmStock), color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text(
                filmStock,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _showFilmStockPicker(
    BuildContext context,
    HostCameraController controller,
  ) {
    // Get allowed stocks from event, default to all if empty/error
    final allowedStocks = controller.event.value?.allowedFilmStocks ?? [];

    final allFilmStocks = [
      {'name': 'Vintage 90s', 'icon': Icons.vignette},
      {'name': 'Noir B&W', 'icon': Icons.filter_b_and_w},
      {'name': 'Vivid Pop', 'icon': Icons.brightness_high},
      {'name': 'Disposable', 'icon': Icons.camera_alt},
    ];

    // Filter the list if specific stocks are defined
    final filmStocks = allowedStocks.isNotEmpty
        ? allFilmStocks.where((s) => allowedStocks.contains(s['name'])).toList()
        : allFilmStocks;

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Film Stock',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: Get.back,
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Film stock options
            ...filmStocks.map(
              (stock) => Obx(() {
                final isSelected = controller.currentFilmStock == stock['name'];
                return ListTile(
                  leading: Icon(
                    stock['icon'] as IconData,
                    color: isSelected ? AppColors.primary : Colors.grey,
                  ),
                  title: Text(
                    stock['name'] as String,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected ? AppColors.primary : Colors.black,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    controller.changeFilmStock(stock['name'] as String);
                    Get.back();
                  },
                );
              }),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
    );
  }

  IconData _getFilmStockIcon(String filmStock) {
    switch (filmStock) {
      case 'Noir B&W':
        return Icons.filter_b_and_w;
      case 'Vivid Pop':
        return Icons.brightness_high;
      case 'Disposable':
        return Icons.camera_alt;
      case 'Vintage 90s':
      default:
        return Icons.vignette;
    }
  }
}

class _LastPhotoThumbnail extends StatelessWidget {
  final HostCameraController controller;

  const _LastPhotoThumbnail({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      bottom: 40,
      child: Obx(() {
        final lastPhoto = controller.lastPhoto.value;
        final eventId = controller.event.value?.id ?? '';

        // Don't show anything if no photos captured yet
        if (lastPhoto == null) {
          return const SizedBox.shrink();
        }

        // Show last photo thumbnail
        return GestureDetector(
          onTap: () async {
            if (eventId.isNotEmpty) {
              await Get.toNamed(
                AppRoutes.hostPhotoReview,
                arguments: {'eventId': eventId},
              );
              // Refresh local data when returning from review screen
              controller.refreshLocalData();
            }
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ColorFiltered(
                colorFilter: FilmStockFilters.getFilter(
                  lastPhoto.filmStockName,
                ),
                child: Image.file(
                  File(lastPhoto.localPath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                        size: 24,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
