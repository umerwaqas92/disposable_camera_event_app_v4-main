import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/controllers/subscription_controller.dart';

enum PaywallPlan { oneEvent, unlimitedEvent }

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final Rx<PaywallPlan> selectedPlan = PaywallPlan.oneEvent.obs;

  @override
  void initState() {
    super.initState();
    // Default to one_event selected
    selectedPlan.value = PaywallPlan.oneEvent;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.gray700 : AppColors.gray300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          _buildHeader(isDark),

          // Main Content
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
              ),
              children: [
                const SizedBox(height: AppDimensions.spaceS),

                // Credit Counter (if user has credits)
                _buildCreditCounter(isDark),

                const SizedBox(height: AppDimensions.spaceM),

                // Headline
                _Headline(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceM),

                // Pricing Cards
                Obx(
                  () => _buildPricingCards(isDark),
                ),

                const SizedBox(height: AppDimensions.spaceM),

                // Trust Badge
                _TrustBadge(isDark: isDark),

                const SizedBox(height: 16),
              ],
            ),
          ),

          // Bottom Section
          _BottomSection(
            isDark: isDark,
            selectedPlan: selectedPlan,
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
      child: SafeArea(
        bottom: false,
        child: Text(
          'Choose Your Plan',
          style: AppTextStyles.headingSmall.copyWith(
            color: isDark ? Colors.white : AppColors.textMainLight,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildCreditCounter(bool isDark) {
    final subscriptionController = Get.find<SubscriptionController>();

    return Obx(() {
      final creditsRemaining = subscriptionController.oneEventCreditsRemaining.value;
      final hasUnlimited = subscriptionController.hasUnlimitedEvent.value;

      // Don't show if unlimited or no credits
      if (hasUnlimited || creditsRemaining == 0) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceM,
          vertical: AppDimensions.spaceS,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          border: Border.all(
            color: AppColors.primary.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_activity_outlined,
              color: AppColors.primary,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'You have $creditsRemaining event credit${creditsRemaining == 1 ? '' : 's'} remaining',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildPricingCards(bool isDark) {
    return Column(
      children: [
        _PricingCard(
          isDark: isDark,
          plan: PaywallPlan.oneEvent,
          title: 'Single Event Pass (100 Guests)',
          price: _getOneEventPrice(),
          period: '/ event',
          features: const [
            'Up to 100 participants',
            'Perfect for weddings or birthdays',
            'One-time payment',
          ],
          isSelected: selectedPlan.value == PaywallPlan.oneEvent,
          onTap: () => selectedPlan.value = PaywallPlan.oneEvent,
        ),
        const SizedBox(height: 16),
        _PricingCard(
          isDark: isDark,
          plan: PaywallPlan.unlimitedEvent,
          title: 'Unlimited Guests Pass',
          price: _getUnlimitedEventPrice(),
          period: '/ event',
          badge: 'Best Value',
          features: const [
            'Unlimited participants',
            'Perfect for large events',
            'One-time payment',
          ],
          isSelected: selectedPlan.value == PaywallPlan.unlimitedEvent,
          onTap: () => selectedPlan.value = PaywallPlan.unlimitedEvent,
        ),
      ],
    );
  }

  String _getOneEventPrice() {
    final controller = Get.find<SubscriptionController>();
    final price = controller.getOneEventPrice();
    debugPrint('[Paywall] One event price: $price');
    return price ?? '\$49';
  }

  String _getUnlimitedEventPrice() {
    final controller = Get.find<SubscriptionController>();
    final price = controller.getUnlimitedEventPrice();
    debugPrint('[Paywall] Unlimited price: $price');
    return price ?? '\$99';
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
          style: AppTextStyles.displayMedium.copyWith(
            color: isDark ? Colors.white : AppColors.textMainLight,
            fontSize: 28,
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
  final PaywallPlan plan;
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
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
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
          'Secured',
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
  final Rx<PaywallPlan> selectedPlan;

  const _BottomSection({
    required this.isDark,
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Continue Button
              Obx(() {
                final controller = Get.find<SubscriptionController>();
                final isLoading = controller.isLoading.value;

                return SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : () => _handlePurchase(context),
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
                      disabledBackgroundColor: AppColors.gray400,
                    ),
                    child: Text(
                      isLoading ? 'Processing...' : 'Continue to Payment',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),

              // Links Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Link(
                    text: 'Restore',
                    isDark: isDark,
                    onTap: () => _restorePurchases(),
                  ),
                  Text(
                    ' • ',
                    style: AppTextStyles.caption.copyWith(
                      color: isDark ? AppColors.gray500 : AppColors.gray500,
                    ),
                  ),
                  _Link(
                    text: 'Terms',
                    isDark: isDark,
                    url: 'https://www.freeprivacypolicy.com/live/cb52cc47-9203-426b-98e7-3a2d4a4cb1ec',
                  ),
                  Text(
                    ' • ',
                    style: AppTextStyles.caption.copyWith(
                      color: isDark ? AppColors.gray500 : AppColors.gray500,
                    ),
                  ),
                  _Link(
                    text: 'Privacy',
                    isDark: isDark,
                    url: 'https://www.freeprivacypolicy.com/live/1888c99f-baaf-4ba1-badb-a64cb08f3c02',
                  ),
                ],
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePurchase(BuildContext context) async {
    final controller = Get.find<SubscriptionController>();

    if (controller.isLoading.value) return;

    if (selectedPlan.value == PaywallPlan.oneEvent) {
      await controller.purchaseOneEvent();
    } else {
      await controller.purchaseUnlimitedEvent();
    }

    // Note: Controller handles Get.back(result: true) on success
    // Paywall stays open on failure so user can retry
  }

  Future<void> _restorePurchases() async {
    final controller = Get.find<SubscriptionController>();
    await controller.restorePurchases();
  }
}

class _Link extends StatelessWidget {
  final String text;
  final bool isDark;
  final VoidCallback? onTap;
  final String? url;

  const _Link({
    required this.text,
    required this.isDark,
    this.onTap,
    this.url,
  });

  Future<void> _launchUrl() async {
    if (url != null) {
      final uri = Uri.parse(url!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? (url != null ? _launchUrl : null),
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
