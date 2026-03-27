import 'package:disposable_camera_event_app/features/host/views/edit_event_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import 'package:intl/intl.dart';
import '../controllers/event_details_controller.dart';
import '../../../data/models/folder_model.dart';
import '../../../data/models/event_model.dart';

class EventDetailsShareScreen extends StatefulWidget {
  const EventDetailsShareScreen({super.key});

  @override
  State<EventDetailsShareScreen> createState() =>
      _EventDetailsShareScreenState();
}

class _EventDetailsShareScreenState extends State<EventDetailsShareScreen> {
  final EventDetailsController controller = Get.put(EventDetailsController());

  // Vibrant color palette for folders and rules
  final List<Map<String, Color>> _palette = [
    {
      'primary': const Color(0xFFEC7F13),
      'bg': const Color(0xFFFFF7ED),
    }, // Orange
    {'primary': const Color(0xFF3B82F6), 'bg': const Color(0xFFEFF6FF)}, // Blue
    {
      'primary': const Color(0xFFA855F7),
      'bg': const Color(0xFFFAF5FF),
    }, // Purple
    {
      'primary': const Color(0xFF10B981),
      'bg': const Color(0xFFECFDF5),
    }, // Green
    {'primary': const Color(0xFFF43F5E), 'bg': const Color(0xFFFFF1F2)}, // Rose
  ];

  final List<Map<String, dynamic>> rules = [
    {
      'icon': Icons.shutter_speed,
      'color': const Color(0xFF3B82F6),
      'bgColor': const Color(0xFFEFF6FF),
      'title': '15 Shots per Guest',
      'description': 'Make every photo count',
    },
    {
      'icon': Icons.palette,
      'color': const Color(0xFFA855F7),
      'bgColor': const Color(0xFFFAF5FF),
      'title': 'No Filters Allowed',
      'description': 'Raw and authentic moments only',
    },
    {
      'icon': Icons.timer,
      'color': const Color(0xFFEC7F13),
      'bgColor': const Color(0xFFFFF7ED),
      'title': 'Reveals Tomorrow',
      'description': 'Photos unlock at 9:00 AM',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Obx(() {
        if (controller.event.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Stack(
          children: [
            // Main Content
            RefreshIndicator(
              onRefresh: () => controller.fetchEventData(),
              color: AppColors.primary,
              backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 160),
                children: [
                  // Header
                  _buildHeader(isDark),

                  // Event Cover Image
                  _EventCover(isDark: isDark),

                  const SizedBox(height: AppDimensions.spaceM),

                  // QR Code Card
                  _QRCodeCard(isDark: isDark),

                  const SizedBox(height: AppDimensions.spaceS),

                  // Event Folders Section
                  _FoldersSection(isDark: isDark),

                  const SizedBox(height: AppDimensions.spaceS),

                  // Event Rules Section
                  _RulesSection(isDark: isDark),

                  const SizedBox(height: AppDimensions.spaceS),

                  // Gallery Preview
                  _GalleryPreview(isDark: isDark),
                ],
              ),
            ),

            // Fixed Bottom Buttons
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomButtons(isDark: isDark),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceS,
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
                'Event Details',
                style: AppTextStyles.headingSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Settings Button removed as requested
            const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }

  Widget _EventCover({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              Image.network(
                (controller.event.value?.coverUrl != null &&
                        controller.event.value!.coverUrl!.isNotEmpty)
                    ? controller.event.value!.coverUrl!
                    : 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&q=80&w=800',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: isDark ? AppColors.gray800 : AppColors.gray200,
                  );
                },
              ),

              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.8),
                    ],
                  ),
                ),
              ),

              // Content
              Positioned(
                left: AppDimensions.spaceM,
                right: AppDimensions.spaceM,
                bottom: AppDimensions.spaceM,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live Badge
                    if (controller.isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _PulsingDot(),
                            const SizedBox(width: 6),
                            const Text(
                              'Live Now',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    // Event Name
                    Text(
                      controller.event.value?.name ?? '',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Date
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.white.withOpacity(0.8),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat(
                            'MMM dd • hh:mm a',
                          ).format(controller.event.value!.startTime),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: Colors.white.withOpacity(0.8),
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
      ),
    );
  }

  Widget _PulsingDot() {
    return _PulsingDotWidget();
  }

  Widget _QRCodeCard({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1917) : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isDark ? AppColors.gray700 : AppColors.gray100,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Scan to join the camera roll',
              style: AppTextStyles.labelSmall.copyWith(
                color: isDark ? AppColors.gray400 : AppColors.gray500,
              ),
            ),
            const SizedBox(height: 16),
            // QR Code - Hidden as requested
            // Container(
            //   padding: const EdgeInsets.all(12),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            //     border: Border.all(color: AppColors.gray100),
            //   ),
            //   child: Image.network(
            //     'https://lh3.googleusercontent.com/aida-public/AB6AXuAtHWW7aFWgUITetoypC4mTbhIMhVQuZWVW0H9KFjNtJDy063De3OJTMhVCDOyb4CUrhkYcchWZUoICD3-umI5Slvux3JzCs3lvwdpeN6UvQAdESSW_jmJ_fmSQUifHLH3rxfV9mFqhXjcbtTV53xrkyUUsAhWwnhgMSFoaa2pEm2fAzVN6wZsNkrq2-mTDtVbkQ2R4ZLbAIVxI2Rdx73iTnb1DXy2vP5Q98Zh8TnbDMPoE5r4S4cbFO2v_j2t4TxMJvmFNYTFUxeo',
            //     width: 160,
            //     height: 160,
            //     errorBuilder: (context, error, stackTrace) {
            //       return Container(
            //         width: 160,
            //         height: 160,
            //         color: AppColors.gray100,
            //         child: Icon(
            //           Icons.qr_code_2,
            //           size: 64,
            //           color: AppColors.gray400,
            //         ),
            //       );
            //     },
            //   ),
            // ),
            //             // const SizedBox(height: 20),
            // Access Code - Hidden as requested
            // Column(
            //   children: [
            //     Text(
            //       'Access Code',
            //       style: AppTextStyles.caption.copyWith(
            //         color: AppColors.gray400,
            //         fontWeight: FontWeight.w700,
            //         letterSpacing: 1.5,
            //       ),
            //     ),
            //     const SizedBox(height: 4),
            //     Text(
            //       controller.event.value?.inviteCode ?? '',
            //       style: AppTextStyles.displayMedium.copyWith(
            //         color: isDark ? Colors.white : AppColors.textMainLight,
            //         fontFamily: 'monospace',
            //         letterSpacing: 4,
            //       ),
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 24),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => controller.copyInviteCode(),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.gray700 : AppColors.gray100,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            controller.linkCopied.value
                                ? Icons.check
                                : Icons.content_copy,
                            size: 20,
                            color: isDark
                                ? Colors.white
                                : AppColors.textMainLight,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            controller.linkCopied.value
                                ? 'Copied!'
                                : 'Copy Code',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textMainLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => controller.shareEvent(),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.ios_share,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Share Link',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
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

  void _showEditFolderSheet(
    BuildContext context,
    FolderModel folder,
    bool isDark,
  ) {
    final textController = TextEditingController(text: folder.name);
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: AppDimensions.spaceL,
          right: AppDimensions.spaceL,
          top: AppDimensions.spaceL,
          bottom:
              MediaQuery.of(context).viewInsets.bottom + AppDimensions.spaceL,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppDimensions.radiusLarge),
            topRight: Radius.circular(AppDimensions.radiusLarge),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.gray700 : AppColors.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Text(
              'Edit Folder',
              style: AppTextStyles.headingSmall.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Change the name of this folder.',
              style: AppTextStyles.caption.copyWith(
                color: isDark ? AppColors.gray400 : AppColors.gray500,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: textController,
              autofocus: true,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textMainLight,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Reception, Ceremony',
                hintStyle: TextStyle(
                  color: isDark ? AppColors.gray600 : AppColors.gray400,
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF2C2219) : AppColors.gray100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    controller.updateFolder(folder.id, textController.text);
                    Get.back();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _FoldersSection({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Event Folders',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
              GestureDetector(
                onTap: () => _showNewFolderSheet(context, isDark),
                child: Row(
                  children: [
                    Icon(Icons.add, size: 16, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'New Folder',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Folders Card
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1917) : Colors.white,
              borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
              border: Border.all(
                color: isDark ? AppColors.gray700 : AppColors.gray100,
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
              ],
            ),
            child: Column(
              children: [
                // Guest Selection Toggle
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spaceM),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : AppColors.gray100,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Allow Guest Selection',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textMainLight,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Guests can choose which folder to upload their photos to',
                              style: AppTextStyles.caption.copyWith(
                                color: isDark
                                    ? AppColors.gray400
                                    : AppColors.gray500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.toggleGuestSelection(
                          !(controller.event.value?.allowGuestFolderSelection ??
                              false),
                        ),
                        child: Obx(
                          () => Container(
                            width: 44,
                            height: 24,
                            decoration: BoxDecoration(
                              color:
                                  (controller
                                          .event
                                          .value
                                          ?.allowGuestFolderSelection ??
                                      false)
                                  ? AppColors.primary
                                  : (isDark
                                        ? AppColors.gray700
                                        : AppColors.gray200),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AnimatedAlign(
                              duration: const Duration(milliseconds: 200),
                              alignment:
                                  (controller
                                          .event
                                          .value
                                          ?.allowGuestFolderSelection ??
                                      false)
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Folder List
                ...controller.folders.asMap().entries.map((entry) {
                  final index = entry.key;
                  final folder = entry.value;
                  final colorSet = _palette[index % _palette.length];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceM,
                      vertical: 4,
                    ),
                    child: _FolderItem(
                      folder: folder,
                      isDark: isDark,
                      primaryColor: colorSet['primary']!,
                      bgColor: colorSet['bg']!,
                      onEdit: () =>
                          _showEditFolderSheet(context, folder, isDark),
                      showDelete: index != 0,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _FolderItem({
    required FolderModel folder,
    required bool isDark,
    required Color primaryColor,
    required Color bgColor,
    required VoidCallback onEdit,
    required bool showDelete,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceS),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        children: [
          // Folder Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? primaryColor.withOpacity(0.15) : bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.folder, color: primaryColor, size: 24),
          ),
          const SizedBox(width: 12),
          // Folder Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  folder.name,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${controller.getFolderPhotoCount(folder.id)} photos',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark ? AppColors.gray400 : AppColors.gray500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (showDelete)
            GestureDetector(
              onTap: onEdit,
              child: Icon(
                Icons.edit,
                color: isDark ? AppColors.gray500 : AppColors.gray300,
                size: 20,
              ),
            )
          else
            const SizedBox(width: 20),
          const SizedBox(width: 16),
          if (showDelete)
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: isDark ? AppColors.gray500 : AppColors.gray300,
                size: 24,
              ),
              onPressed: () => _showDeleteConfirmation(context, folder, isDark),
            )
          else
            IconButton(
              onPressed: onEdit,
              icon: Icon(
                Icons.edit,
                color: isDark ? AppColors.gray500 : AppColors.gray300,
                size: 24,
              ),
            ),
        ],
      ),
    );
  }

  void _showNewFolderSheet(BuildContext context, bool isDark) {
    final textController = TextEditingController();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppDimensions.radiusLarge),
            topRight: Radius.circular(AppDimensions.radiusLarge),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.gray700 : AppColors.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Text(
              'Add New Folder',
              style: AppTextStyles.headingSmall.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Give your new folder a name to help guests organize their photos.',
              style: AppTextStyles.caption.copyWith(
                color: isDark ? AppColors.gray400 : AppColors.gray500,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: textController,
              autofocus: true,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.textMainLight,
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Reception, Ceremony',
                hintStyle: TextStyle(
                  color: isDark ? AppColors.gray600 : AppColors.gray400,
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF2C2219) : AppColors.gray100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusMedium,
                  ),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  if (textController.text.isNotEmpty) {
                    controller.addFolder(textController.text);
                    Get.back();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Create Folder',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    FolderModel folder,
    bool isDark,
  ) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppDimensions.spaceL),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppDimensions.radiusLarge),
            topRight: Radius.circular(AppDimensions.radiusLarge),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.gray700 : AppColors.gray200,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Delete Folder?',
              style: AppTextStyles.headingSmall.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to delete "${folder.name}"? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.gray400 : AppColors.gray500,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.removeFolder(folder.id);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMedium,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Delete',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _RulesSection({required bool isDark}) {
    final event = controller.event.value;
    if (event == null) return const SizedBox.shrink();

    // 1. Reveal Rule
    String revealDescription;
    if (event.revealTiming == RevealTiming.instant) {
      revealDescription = 'Photos appear immediately';
    } else if (event.revealTiming == RevealTiming.nextDay) {
      revealDescription = 'Photos unlock tomorrow at 9 AM';
    } else {
      revealDescription = event.revealAt != null
          ? 'Photos unlock at ${DateFormat('h:mm a, MMM d').format(event.revealAt!)}'
          : 'Custom reveal time';
    }

    // 2. Film Stock Rule
    final allowedStocks = event.allowedFilmStocks;
    final String filtersDescription = allowedStocks.isNotEmpty
        ? allowedStocks.join(', ')
        : 'All filters allowed';

    // 3. Roll Size Rule
    final String rollSizeDescription = '${event.rollSize} photos per guest';

    final dynamicRules = [
      {
        'icon': Icons.shutter_speed,
        'color': const Color(0xFF3B82F6),
        'bgColor': const Color(0xFFEFF6FF),
        'title': 'Roll Size',
        'description': rollSizeDescription,
      },
      {
        'icon': Icons.palette,
        'color': AppColors.primary,
        'bgColor': AppColors.primary.withOpacity(0.05),
        'title': 'Allowed Filters',
        'description': filtersDescription,
      },
      {
        'icon': Icons.timer,
        'color': const Color(0xFFF59E0B),
        'bgColor': const Color(0xFFFFF7ED),
        'title': 'Reveal Time',
        'description': revealDescription,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Event Rules',
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...dynamicRules.map(
            (rule) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RuleItem(rule: rule, isDark: isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _RuleItem({required Map<String, dynamic> rule, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1917) : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isDark ? AppColors.gray700 : AppColors.gray100,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: rule['bgColor'],
              shape: BoxShape.circle,
            ),
            child: Icon(rule['icon'], color: rule['color'], size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rule['title'],
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isDark ? Colors.white : AppColors.textMainLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  rule['description'],
                  style: AppTextStyles.caption.copyWith(
                    color: isDark ? AppColors.gray400 : AppColors.gray500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _GalleryPreview({required bool isDark}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Gallery Preview',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${controller.totalPhotoCount.value} Photos Taken',
                style: AppTextStyles.caption.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Locked Preview Grid
          Row(
            children: List.generate(
              4,
              (index) => Container(
                width: 80,
                height: 80,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.gray800 : AppColors.gray200,
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusSmall,
                  ),
                  border: Border.all(
                    color: isDark ? AppColors.gray700 : AppColors.gray100,
                  ),
                ),
                child: Icon(Icons.lock, color: AppColors.gray400, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _BottomButtons({required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
          0.9,
        ),
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white.withOpacity(0.05) : AppColors.gray200,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // View Gallery Button
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 12,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.timer, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'View Gallery (Locked)',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Edit Settings Button
            GestureDetector(
              onTap: () async {
                final eventId = controller.event.value?.id;
                await Get.to(EditEventScreen(event: controller.event.value!));
                if (eventId != null) {
                  await controller.fetchEventById(eventId);
                }
              },
              child: Text(
                'Edit Event Settings',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? AppColors.gray400 : AppColors.gray500,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingDotWidget extends StatefulWidget {
  @override
  State<_PulsingDotWidget> createState() => _PulsingDotWidgetState();
}

class _PulsingDotWidgetState extends State<_PulsingDotWidget>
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
                color: Colors.white.withOpacity(0.75),
                shape: BoxShape.circle,
              ),
              child: Transform.scale(
                scale: _animation.value * 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        );
      },
    );
  }
}
