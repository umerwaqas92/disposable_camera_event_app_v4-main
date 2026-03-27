import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../controllers/gallery_export_controller.dart';

class GalleryExportScreen extends StatefulWidget {
  const GalleryExportScreen({super.key});

  @override
  State<GalleryExportScreen> createState() => _GalleryExportScreenState();
}

class _GalleryExportScreenState extends State<GalleryExportScreen> {
  late final GalleryExportController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(GalleryExportController());
  }

  final List<Map<String, dynamic>> cloudServices = [
    {
      'name': 'Google Photos',
      'icon': Icons.photo_library,
      'color': const Color(0xFF2563EB),
      'bgColor': const Color(0xFFEFF6FF),
    },
    {
      'name': 'iCloud Photos',
      'icon': Icons.cloud,
      'color': const Color(0xFF0EA5E9),
      'bgColor': const Color(0xFFE0F2FE),
    },
    {
      'name': 'Dropbox',
      'icon': Icons.inventory_2,
      'color': const Color(0xFF4F46E5),
      'bgColor': const Color(0xFFEEF2FF),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        children: [
          // Header
          _buildHeader(isDark),

          const SizedBox(height: AppDimensions.spaceM),

          // Summary Card
          _SummaryCard(isDark: isDark),

          const SizedBox(height: AppDimensions.spaceL),

          // Download Options Section
          _DownloadOptionsSection(isDark: isDark),

          const SizedBox(height: AppDimensions.spaceL),

          // // Cloud Sync Section
          // _CloudSyncSection(isDark: isDark),

          // const SizedBox(height: AppDimensions.spaceL),

          // Recent Activity / Progress Section
          _ProgressSection(isDark: isDark),

          const SizedBox(height: AppDimensions.spaceL),

          // Footer
          _Footer(isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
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
            color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray200,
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
                  Icons.arrow_back_ios_new,
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),

            // Title
            Expanded(
              child: Text(
                'Export Gallery',
                style: AppTextStyles.headingSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _SummaryCard({required bool isDark}) {
    return Obx(() {
      final event = _controller.event.value;
      if (event == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray100,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    event.name,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isDark ? Colors.white : AppColors.textMainLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primary.withOpacity(0.2)
                              : const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.photo_library,
                              color: AppColors.primary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_controller.photos.length}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '~${(_controller.photos.length * 2.5).toStringAsFixed(1)} MB',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Thumbnail
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                child: Obx(() {
                  final ev = _controller.event.value;
                  final photos = _controller.photos;
                  String? imageUrl = ev?.coverUrl;

                  // Fallback to first photo if cover is missing
                  if ((imageUrl == null || imageUrl.isEmpty) &&
                      photos.isNotEmpty) {
                    imageUrl = photos.first.photoUrl;
                  }

                  if (imageUrl != null && imageUrl.isNotEmpty) {
                    return Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: isDark ? AppColors.gray800 : AppColors.gray200,
                          child: Icon(
                            Icons.broken_image,
                            color: isDark
                                ? AppColors.gray600
                                : AppColors.gray400,
                          ),
                        );
                      },
                    );
                  }

                  return Container(
                    color: isDark ? AppColors.gray800 : AppColors.gray200,
                    child: Icon(
                      Icons.image,
                      color: isDark ? AppColors.gray600 : AppColors.gray400,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _DownloadItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required String buttonText,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray100,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primary.withOpacity(0.3)
                      : const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusSmall,
                  ),
                ),
                child: Icon(icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: isDark ? Colors.white : AppColors.textMainLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: Obx(
              () => ElevatedButton.icon(
                onPressed: _controller.isExporting.value ? null : onPressed,
                icon: _controller.isExporting.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Icon(Icons.download, size: 18),
                label: Text(
                  _controller.isExporting.value ? 'Processing...' : buttonText,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusSmall,
                    ),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _DownloadOptionsSection({required bool isDark}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Download Options',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.gray400,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        _DownloadItem(
          title: 'Export to Photos',
          subtitle: 'Save individual photos to your device gallery',
          icon: Icons.photo_library,
          buttonText: 'Save to Photos',
          onPressed: () => _controller.startExport(),
          isDark: isDark,
        ),
        const SizedBox(height: AppDimensions.spaceM),
        _DownloadItem(
          title: 'Download ZIP Archive',
          subtitle: 'Single compressed file for backups & files',
          icon: Icons.folder_zip,
          buttonText: 'Download ZIP',
          onPressed: () => _controller.startZipExport(),
          isDark: isDark,
        ),
      ],
    );
  }

  Widget _ProgressSection({required bool isDark}) {
    return Obx(() {
      if (!_controller.isExporting.value &&
          _controller.exportProgress.value == 0) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Export Progress',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.gray400,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceM),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _controller.isExporting.value
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                ),
                              )
                            : const Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 18,
                              ),
                        const SizedBox(width: 8),
                        Text(
                          _controller.statusMessage.value,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isDark
                                ? Colors.white
                                : AppColors.textMainLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${(_controller.exportProgress.value * 100).toInt()}%',
                      style: AppTextStyles.caption.copyWith(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Progress Bar
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.gray700 : AppColors.gray100,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: _controller.exportProgress.value,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Converting to physical memories...',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark ? AppColors.gray400 : AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _Footer({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceL),
      child: Column(
        children: [
          Text(
            'Export links and temporary files are valid for 30 days.',
            style: AppTextStyles.caption.copyWith(
              color: isDark ? AppColors.gray500 : AppColors.gray400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Need help?',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
