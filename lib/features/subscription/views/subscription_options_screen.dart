import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';

enum SubscriptionPlan { singleEvent, annualHost }

class SubscriptionOptionsScreen extends StatefulWidget {
  const SubscriptionOptionsScreen({super.key});

  @override
  State<SubscriptionOptionsScreen> createState() =>
      _SubscriptionOptionsScreenState();
}

class _SubscriptionOptionsScreenState extends State<SubscriptionOptionsScreen> {
  final Rx<SubscriptionPlan> selectedPlan = SubscriptionPlan.annualHost.obs;

  // Store event data passed from create screen
  final Rx<Map<String, dynamic>> eventData = Rx<Map<String, dynamic>>(
    <String, dynamic>{},
  );

  @override
  void initState() {
    super.initState();
    // Receive event data from previous screen
    if (Get.arguments != null) {
      eventData.value = Get.arguments as Map<String, dynamic>;
    }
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
          // Header
          _buildHeader(isDark),

          // Main Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
              ),
              children: [
                const SizedBox(height: AppDimensions.spaceS),

                // Headline
                _Headline(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceM),

                // Pricing Cards
                Obx(
                  () => Column(
                    children: [
                      _PricingCard(
                        isDark: isDark,
                        plan: SubscriptionPlan.singleEvent,
                        title: 'Single Event Pass (100 Guests)',
                        price: '\$49',
                        period: '/ event',
                        features: const [
                          'Up to 100 participants',
                          'Perfect for weddings or birthdays',
                          'One-time payment',
                        ],
                        isSelected:
                            selectedPlan.value == SubscriptionPlan.singleEvent,
                        onTap: () =>
                            selectedPlan.value = SubscriptionPlan.singleEvent,
                      ),
                      const SizedBox(height: 16),
                      _PricingCard(
                        isDark: isDark,
                        plan: SubscriptionPlan.annualHost,
                        title: 'Unlimited Guests Pass',
                        price: '\$99',
                        period: '/ event',
                        badge: 'Best Value',
                        features: const [
                          'Unlimited participants',
                          'Perfect for large events',
                          'One-time payment',
                        ],
                        isSelected:
                            selectedPlan.value == SubscriptionPlan.annualHost,
                        onTap: () =>
                            selectedPlan.value = SubscriptionPlan.annualHost,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppDimensions.spaceM),

                // Trust Badge
                _TrustBadge(isDark: isDark),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomSection(
        isDark: isDark,
        eventData: eventData,
        selectedPlan: selectedPlan,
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
        color: (isDark ? AppColors.backgroundDark : Colors.white).withOpacity(
          0.95,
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
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
              ),
            ),

            // Title
            Expanded(
              child: Text(
                'Choose Your Plan',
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

class _Headline extends StatelessWidget {
  final bool isDark;

  const _Headline({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppDimensions.spaceS),
        Text(
          'Host memorable events',
          style: AppTextStyles.displayLarge.copyWith(
            color: isDark ? Colors.white : AppColors.textMainLight,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a plan to activate your digital disposable cameras instantly.',
          style: AppTextStyles.labelLarge.copyWith(
            color: isDark ? AppColors.gray400 : AppColors.gray500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PricingCard extends StatelessWidget {
  final bool isDark;
  final SubscriptionPlan plan;
  final String title;
  final String price;
  final String period;
  final String? badge;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onTap;

  const _PricingCard({
    required this.isDark,
    required this.plan,
    required this.title,
    required this.price,
    required this.period,
    this.badge,
    required this.features,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(isDark ? 0.12 : 0.06)
              : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.gray700 : AppColors.gray200),
            width: isSelected ? 2 : 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (badge != null) ...[
                        Row(
                          children: [
                            Text(
                              title,
                              style: AppTextStyles.labelLarge.copyWith(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.textMainLight,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge!,
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Text(
                          title,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: isDark
                                ? Colors.white
                                : AppColors.textMainLight,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            price,
                            style: AppTextStyles.displayLarge.copyWith(
                              color: isDark
                                  ? Colors.white
                                  : AppColors.textMainLight,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            period,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark
                                  ? AppColors.gray400
                                  : AppColors.gray500,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Radio Circle
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.gray600 : AppColors.gray300),
                      width: isSelected ? 6 : 2,
                    ),
                    color: isSelected ? Colors.white : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Divider
            Container(
              height: 1,
              color: isSelected
                  ? AppColors.primary.withOpacity(0.2)
                  : (isDark
                        ? AppColors.gray700.withOpacity(0.5)
                        : AppColors.gray100),
            ),

            const SizedBox(height: 16),

            // Features
            ...features.map(
              (feature) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle : Icons.check,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.gray300 : AppColors.gray600),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        feature,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: isSelected
                              ? (isDark ? AppColors.gray200 : AppColors.gray700)
                              : (isDark
                                    ? AppColors.gray300
                                    : AppColors.gray600),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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

class _TrustBadge extends StatelessWidget {
  final bool isDark;

  const _TrustBadge({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.lock,
          color: isDark ? AppColors.gray500 : AppColors.gray400,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          'Secured by Apple App Store',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray500 : AppColors.gray400,
          ),
        ),
      ],
    );
  }
}

class _BottomSection extends StatelessWidget {
  final bool isDark;
  final Rx<Map<String, dynamic>> eventData;
  final Rx<SubscriptionPlan> selectedPlan;

  const _BottomSection({
    required this.isDark,
    required this.eventData,
    required this.selectedPlan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceM),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.backgroundDark : AppColors.backgroundLight)
            .withOpacity(0.8),
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.gray800 : AppColors.gray200,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Continue Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  // Navigate to host event details screen
                  Get.toNamed(
                    AppRoutes.eventDetails,
                    arguments: {
                      ...eventData.value,
                      'selectedPlan': selectedPlan.value,
                    },
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusLarge,
                    ),
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primary.withOpacity(0.3),
                ),
                child: Text(
                  'Continue to Payment',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Links Row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Link(text: 'Restore Purchases', isDark: isDark),
                Text(
                  ' • ',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark ? AppColors.gray500 : AppColors.gray500,
                  ),
                ),
                _Link(text: 'Terms', isDark: isDark),
                Text(
                  ' • ',
                  style: AppTextStyles.caption.copyWith(
                    color: isDark ? AppColors.gray500 : AppColors.gray500,
                  ),
                ),
                _Link(text: 'Privacy', isDark: isDark),
              ],
            ),

            const SizedBox(height: 8),

            // Auto-renew Notice
            Text(
              'Subscription automatically renews unless auto-renew is turned off at least 24-hours before the end of the current period.',
              style: AppTextStyles.caption.copyWith(
                color: (isDark ? AppColors.gray500 : AppColors.gray400)
                    .withOpacity(0.6),
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  final String text;
  final bool isDark;

  const _Link({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: isDark ? AppColors.gray500 : AppColors.gray500,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
