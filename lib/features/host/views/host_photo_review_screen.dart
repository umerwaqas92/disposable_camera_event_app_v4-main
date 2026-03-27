import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/filters/film_stock_filters.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../data/models/local_photo_model.dart';
import '../controllers/host_photo_review_controller.dart';

class HostPhotoReviewScreen extends StatelessWidget {
  const HostPhotoReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HostPhotoReviewController());

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            _Header(controller: controller),

            // Main content
            Expanded(
              child: Obx(() {
                if (controller.event.value == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.totalPhotoCount.value == 0) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 64,
                            color: AppColors.gray300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Photos Yet',
                            style: AppTextStyles.headingLarge.copyWith(
                              color: AppColors.gray600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take photos in the camera to review them here',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.gray400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Subtitle
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceL,
                      ),
                      child: Text(
                        'Review and curate shots from ${controller.event.value!.name}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSubLight,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceM),

                    // Folder sections
                    _FolderSections(controller: controller),
                  ],
                );
              }),
            ),

            // Footer with upload button
            _UploadButton(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final HostPhotoReviewController controller;

  const _Header({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spaceL,
        0, // Removed top padding as SafeArea handled it
        AppDimensions.spaceL,
        AppDimensions.spaceM,
      ),
      decoration: const BoxDecoration(
        color: AppColors.backgroundLight,
        border: Border(bottom: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        children: [
          // Back button
          _CircleButton(icon: Icons.chevron_left, onTap: Get.back),

          const SizedBox(width: AppDimensions.spaceS),

          // Title
          Expanded(
            child: Text(
              'Review Photos',
              style: AppTextStyles.headingLarge,
              textAlign: TextAlign.center,
            ),
          ),

          // Count badge
          _CountBadge(controller: controller),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final HostPhotoReviewController controller;

  const _CountBadge({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = controller.totalPhotoCount.value;
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
          ],
        ),
        child: Center(
          child: Text(
            '$count',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    });
  }
}

class _FolderSections extends StatelessWidget {
  final HostPhotoReviewController controller;

  const _FolderSections({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final folderIds = controller.photosByFolder.keys.toList();

      if (folderIds.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        children: folderIds.map((folderId) {
          final photos = controller.photosByFolder[folderId] ?? [];
          if (photos.isEmpty) return const SizedBox.shrink();

          return _FolderSection(
            folderId: folderId,
            folderName: controller.getFolderName(folderId),
            photos: photos,
            controller: controller,
          );
        }).toList(),
      );
    });
  }
}

class _FolderSection extends StatelessWidget {
  final String? folderId;
  final String folderName;
  final List<LocalPhotoModel> photos;
  final HostPhotoReviewController controller;

  const _FolderSection({
    required this.folderId,
    required this.folderName,
    required this.photos,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceL),
      child: Column(
        children: [
          // Folder header
          _FolderHeader(name: folderName, count: photos.length),

          const SizedBox(height: AppDimensions.spaceM),

          // Photo grid
          _PhotoGrid(
            photos: photos,
            onDelete: (photo) => controller.deletePhoto(photo),
          ),
        ],
      ),
    );
  }
}

class _FolderHeader extends StatelessWidget {
  final String name;
  final int count;

  const _FolderHeader({required this.name, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: Row(
        children: [
          Icon(Icons.folder, color: AppColors.primary, size: 20),
          const SizedBox(width: AppDimensions.spaceS),
          Text(
            name,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceS),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceS,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Text(
              '$count photo${count == 1 ? '' : 's'}',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.gray400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  final List<LocalPhotoModel> photos;
  final Function(LocalPhotoModel) onDelete;

  const _PhotoGrid({required this.photos, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppDimensions.spaceS,
          mainAxisSpacing: AppDimensions.spaceS,
          childAspectRatio: 0.75, // 3:4 aspect ratio
        ),
        itemCount: photos.length,
        itemBuilder: (context, index) {
          return _PhotoGridItem(photo: photos[index], onDelete: onDelete);
        },
      ),
    );
  }
}

class _PhotoGridItem extends StatelessWidget {
  final LocalPhotoModel photo;
  final Function(LocalPhotoModel) onDelete;

  const _PhotoGridItem({required this.photo, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXLarge),
        color: AppColors.gray200,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Photo image with film stock filter applied
          ColorFiltered(
            colorFilter: FilmStockFilters.getFilter(photo.filmStockName),
            child: Image.file(
              File(photo.localPath),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.gray200,
                  child: const Icon(
                    Icons.broken_image,
                    color: AppColors.gray400,
                    size: 32,
                  ),
                );
              },
            ),
          ),

          // Delete button
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => onDelete(photo),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadButton extends StatelessWidget {
  final HostPhotoReviewController controller;

  const _UploadButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 40, top: 48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundLight.withOpacity(0),
            AppColors.backgroundLight,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceL),
        child: Obx(() {
          if (controller.isUploading.value) {
            return _UploadingIndicator(controller: controller);
          } else {
            return ElevatedButton(
              onPressed: controller.totalPhotoCount.value > 0
                  ? controller.uploadAllPhotos
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusXLarge,
                  ),
                ),
                elevation: 0,
                disabledBackgroundColor: AppColors.gray200,
                shadowColor: AppColors.primary.withOpacity(0.4),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Upload All to Event', style: AppTextStyles.buttonLarge),
                  SizedBox(width: 12),
                  Icon(Icons.cloud_upload),
                ],
              ),
            );
          }
        }),
      ),
    );
  }
}

class _UploadingIndicator extends StatelessWidget {
  final HostPhotoReviewController controller;

  const _UploadingIndicator({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final progress = controller.uploadProgress.value;
      final status = controller.uploadStatus.value;

      return Column(
        children: [
          // Progress bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Container(width: double.infinity, color: AppColors.gray100),
                FractionallySizedBox(
                  widthFactor: progress / 100,
                  child: Container(color: AppColors.primary),
                ),
                Center(
                  child: Text(
                    '$progress%',
                    style: AppTextStyles.buttonLarge.copyWith(
                      color: progress > 50 ? Colors.white : AppColors.gray600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.spaceS),

          // Status text
          Text(
            status,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSubLight,
            ),
          ),
        ],
      );
    });
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
          ],
        ),
        child: Icon(
          icon,
          color: AppColors.textMainLight,
          size: AppDimensions.iconMedium,
        ),
      ),
    );
  }
}
