import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';

enum BookFormat { softcover, hardcover }

class PhotobookOrderingScreen extends StatefulWidget {
  const PhotobookOrderingScreen({super.key});

  @override
  State<PhotobookOrderingScreen> createState() =>
      _PhotobookOrderingScreenState();
}

class _PhotobookOrderingScreenState extends State<PhotobookOrderingScreen> {
  final Rx<BookFormat> selectedFormat = BookFormat.softcover.obs;
  final RxBool filmBorders = true.obs;
  final RxBool dateStamp = false.obs;
  final RxInt extraCopies = 0.obs;

  double get basePrice =>
      selectedFormat.value == BookFormat.softcover ? 15.0 : 25.0;
  double get extraCopiesPrice => extraCopies.value * 10.0;
  double get totalPrice => basePrice + extraCopiesPrice;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Stack(
        children: [
          // Header
          _buildHeader(isDark),

          // Scrollable Content
          Positioned(
            top: 60,
            left: 0,
            right: 0,
            bottom: 0,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 200),
              children: [
                // Hero Header
                _HeroHeader(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceS),

                // Mystery Preview Card
                _MysteryPreviewCard(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceS),

                // Book Format Section
                _BookFormatSection(
                  isDark: isDark,
                  selectedFormat: selectedFormat,
                ),

                const SizedBox(height: AppDimensions.spaceM),

                // Customization Options
                _CustomizationSection(
                  isDark: isDark,
                  filmBorders: filmBorders,
                  dateStamp: dateStamp,
                ),

                const SizedBox(height: AppDimensions.spaceM),

                // Extra Copies Section
                _ExtraCopiesSection(
                  isDark: isDark,
                  extraCopies: extraCopies,
                ),
              ],
            ),
          ),

          // Sticky Footer
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _StickyFooter(
              isDark: isDark,
              totalPrice: totalPrice,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceM,
        vertical: AppDimensions.spaceS,
      ),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : Colors.white)
            .withOpacity(0.95),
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
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),

            // Title
            Expanded(
              child: Text(
                'Order Photobook',
                style: AppTextStyles.headingSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                  fontWeight: FontWeight.w700,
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
}

class _HeroHeader extends StatelessWidget {
  final bool isDark;

  const _HeroHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your event is developed!',
            style: AppTextStyles.displayMedium.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '36 photos captured by 12 guests on Aug 14.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? AppColors.gray400 : AppColors.textSubLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _MysteryPreviewCard extends StatelessWidget {
  final bool isDark;

  const _MysteryPreviewCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          child: Stack(
            children: [
              // Blurred Background
              Positioned.fill(
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDwBYVgiJ_nKT-yGUX52Wf2kgIrzigfStUzA_tHeoag7LOhxjxVp9E9jYDq88Nwe-pff8VM7UMom934g4UgnLZZqlpBs-5RR8mp0NSDyCxyaj7Sdd4-1ugLjDo1dofVKTMaTjkCqbQgTZ7a2bURvKPvAIlgS3ckPDO0cty1GCMkVbZCezuTKX1ZaXgNeb3OcT1zMLzQ7LaqMrD9SGuKyQ5PBw16F46LLrKEGQLJ6XjinGntSECNT3u7g0XqfFrthbrYb9EvJ56xfjU',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: isDark ? AppColors.gray800 : AppColors.gray200,
                    );
                  },
                ),
              ),

              // Overlay Gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.6),
                    ],
                  ),
                ),
              ),

              // Book Mockup Center
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Book Mockup
                    Transform.rotate(
                      angle: 0.05,
                      child: Container(
                        width: 128,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFf0f0f0),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(4),
                            bottomRight: Radius.circular(4),
                          ),
                          border: const Border(
                            left: BorderSide(
                              color: AppColors.primary,
                              width: 4,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            // Background pattern
                            Positioned.fill(
                              child: Opacity(
                                opacity: 0.3,
                                child: Image.network(
                                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAp9CvqJhDwvoSKTqKV9rECoS68vYeDe7m4FhxG8VEMpWTxS6zvKQ8WCMWMG6uSkGXarYRoCfLAHfHdqDNU_l8kGrSx5a3wOx8ZHFmtgJm_LmJI-WhliWnt7E-so-7PlrhT27_8rAGBWYRZ43SWxv_eWtVbZ3_y0y7-cTUDkHUZFSzyt2IRIzPZ2trXUFzo35DiZWPZktKFgkt1Va6rzgu_tttIQ8rGj0X_yZr7_b43OQOS7tR2uIaI0jwwjQcNms9NNaKVJpdXbc8',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ),
                            ),
                            // Lock icon
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.lock,
                                    color: AppColors.gray400,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.8),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'TOP SECRET',
                                      style: AppTextStyles.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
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
                    const SizedBox(height: 16),
                    // Peek hint
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.visibility,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tap to peek (Spoiler!)',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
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
        ),
      ),
    ),
    );
  }
}

class _BookFormatSection extends StatelessWidget {
  final bool isDark;
  final Rx<BookFormat> selectedFormat;

  const _BookFormatSection({
    required this.isDark,
    required this.selectedFormat,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Book Format',
            style: AppTextStyles.headingSmall.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Obx(
                  () => GestureDetector(
                    onTap: () => selectedFormat.value = BookFormat.softcover,
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceM),
                      decoration: BoxDecoration(
                        color: selectedFormat.value == BookFormat.softcover
                            ? AppColors.primary.withOpacity(
                                isDark ? 0.15 : 0.08)
                            : (isDark
                                ? AppColors.surfaceDark
                                : Colors.white),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLarge),
                        border: Border.all(
                          color: selectedFormat.value == BookFormat.softcover
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.gray700
                                  : AppColors.gray200),
                          width:
                              selectedFormat.value == BookFormat.softcover ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: selectedFormat.value ==
                                          BookFormat.softcover
                                      ? AppColors.primary
                                          .withOpacity(0.2)
                                      : (isDark
                                          ? AppColors.gray800
                                          : AppColors.gray100),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.auto_stories,
                                  color: selectedFormat.value ==
                                          BookFormat.softcover
                                      ? AppColors.primary
                                      : (isDark
                                          ? AppColors.gray400
                                          : AppColors.gray500),
                                  size: 20,
                                ),
                              ),
                              if (selectedFormat.value == BookFormat.softcover)
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Softcover',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textMainLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Perfect bound',
                            style: AppTextStyles.labelSmall.copyWith(
                              color:
                                  isDark ? AppColors.gray400 : AppColors.gray500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '\$15.00',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                  () => GestureDetector(
                    onTap: () => selectedFormat.value = BookFormat.hardcover,
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spaceM),
                      decoration: BoxDecoration(
                        color: selectedFormat.value == BookFormat.hardcover
                            ? AppColors.primary.withOpacity(
                                isDark ? 0.15 : 0.08)
                            : (isDark
                                ? AppColors.surfaceDark
                                : Colors.white),
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLarge),
                        border: Border.all(
                          color: selectedFormat.value == BookFormat.hardcover
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.gray700
                                  : AppColors.gray200),
                          width: selectedFormat.value ==
                                  BookFormat.hardcover
                              ? 2
                              : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: selectedFormat.value ==
                                          BookFormat.hardcover
                                      ? AppColors.primary
                                          .withOpacity(0.2)
                                      : (isDark
                                          ? AppColors.gray800
                                          : AppColors.gray100),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.menu_book,
                                  color: selectedFormat.value ==
                                          BookFormat.hardcover
                                      ? AppColors.primary
                                      : (isDark
                                          ? AppColors.gray400
                                          : AppColors.gray500),
                                  size: 20,
                                ),
                              ),
                              if (selectedFormat.value == BookFormat.hardcover)
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Hardcover',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textMainLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Premium finish',
                            style: AppTextStyles.labelSmall.copyWith(
                              color:
                                  isDark ? AppColors.gray400 : AppColors.gray500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '\$25.00',
                            style: AppTextStyles.labelLarge.copyWith(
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
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CustomizationSection extends StatelessWidget {
  final bool isDark;
  final RxBool filmBorders;
  final RxBool dateStamp;

  const _CustomizationSection({
    required this.isDark,
    required this.filmBorders,
    required this.dateStamp,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Finishing Touches',
            style: AppTextStyles.headingSmall.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          // Film Borders Toggle
          Obx(
            () => _ToggleItem(
              isDark: isDark,
              icon: Icons.crop_free,
              title: 'Film Borders',
              subtitle: 'Classic white borders',
              value: filmBorders.value,
              onChanged: (value) => filmBorders.value = value,
            ),
          ),
          const SizedBox(height: 12),
          // Date Stamp Toggle
          Obx(
            () => _ToggleItem(
              isDark: isDark,
              icon: Icons.calendar_today,
              title: 'Date Stamp',
              subtitle: 'Orange retro style',
              value: dateStamp.value,
              onChanged: (value) => dateStamp.value = value,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleItem({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isDark ? AppColors.gray700 : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.backgroundDark
                  : AppColors.backgroundLight,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Icon(
              icon,
              color: isDark ? AppColors.gray300 : AppColors.gray600,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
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
          // Toggle Switch
          GestureDetector(
            onTap: () => onChanged(!value),
            child: Container(
              width: 44,
              height: 24,
              decoration: BoxDecoration(
                color: value ? AppColors.primary : AppColors.gray200,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.all(2),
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
        ],
      ),
    );
  }
}

class _ExtraCopiesSection extends StatelessWidget {
  final bool isDark;
  final RxInt extraCopies;

  const _ExtraCopiesSection({
    required this.isDark,
    required this.extraCopies,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceM),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(isDark ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.content_copy,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Extra copies for guests?',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (extraCopies.value > 0) {
                        extraCopies.value--;
                      }
                    },
                    child: Icon(
                      Icons.remove,
                      color: AppColors.gray400,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Obx(
                    () => SizedBox(
                      width: 16,
                      child: Text(
                        extraCopies.value.toString(),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isDark ? Colors.white : AppColors.textMainLight,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => extraCopies.value++,
                    child: Icon(
                      Icons.add,
                      color: AppColors.primary,
                      size: 18,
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
}

class _StickyFooter extends StatelessWidget {
  final bool isDark;
  final double totalPrice;

  const _StickyFooter({
    required this.isDark,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.gray800 : AppColors.gray100,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Price Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Total',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '\$${totalPrice.toStringAsFixed(2)}',
                      style: AppTextStyles.headingLarge.copyWith(
                        color: isDark ? Colors.white : AppColors.textMainLight,
                        fontWeight: FontWeight.w700,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
                  ),
                  child: Text(
                    'Free Shipping',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Order Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLarge),
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primary.withOpacity(0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Order to Print',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward,
                      color: Colors.white,
                      size: 20,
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
}
