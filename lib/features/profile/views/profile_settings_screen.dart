import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../data/repositories/supabase_service.dart';
import '../../../../app/routes/app_routes.dart';
import '../controllers/profile_controller.dart';
import '../../../shared/controllers/subscription_controller.dart';
import '../../../../shared/utils/snackbar_helper.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final bool isEmbedded;
  const ProfileSettingsScreen({super.key, this.isEmbedded = false});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  @override
  void initState() {
    super.initState();
    Get.put(ProfileController());
  }

  @override
  void dispose() {
    // We don't delete ProfileController here if it's meant to persist in dashboard
    super.dispose();
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      } else {
        SnackbarHelper.error('Error', 'Could not launch $urlString');
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
      SnackbarHelper.error('Error', 'An error occurred while trying to open the link.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.find<ProfileController>();

    final content = Column(
      children: [
        // Header
        _buildHeader(isDark),

        // Main Content
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.refreshData(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
                vertical: AppDimensions.spaceM,
              ),
              children: [
                // Profile Header
                _ProfileHeader(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceM),

                // Stats Row
                _StatsRow(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceL),

                // Subscription Section
                _SubscriptionSection(isDark: isDark),

                const SizedBox(height: AppDimensions.spaceL),

                // Settings Groups
                _SupportLegalSection(isDark: isDark),
                const SizedBox(height: AppDimensions.spaceM),
                _ActionsSection(isDark: isDark),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: Obx(
        () => Stack(
          children: [
            if (widget.isEmbedded) content else content,
            if (controller.isLoading.value)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: widget.isEmbedded
          ? null
          : _BottomNavBar(isDark: isDark),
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
          0.9,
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
            if (!widget.isEmbedded)
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.chevron_left,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ),

            // Title
            Expanded(
              child: Text(
                'Profile & Settings',
                style: AppTextStyles.headingLarge.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (!widget.isEmbedded) const SizedBox(width: 40),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final bool isDark;

  const _ProfileHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    return Obx(
      () => Column(
        children: [
          const SizedBox(height: AppDimensions.spaceM),
          // Profile Photo
          Stack(
            children: [
              GestureDetector(
                onTap: () => controller.uploadProfilePicture(),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: controller.avatarUrl != null
                        ? Image.network(
                            controller.avatarUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildDefaultAvatar(),
                          )
                        : _buildDefaultAvatar(),
                  ),
                ),
              ),
              // Camera button
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () =>
                      Get.find<ProfileController>().uploadProfilePicture(),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark
                            ? AppColors.backgroundDark
                            : AppColors.backgroundLight,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.photo_camera,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Name and Username
          Text(
            controller.displayName,
            style: AppTextStyles.displayMedium.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            controller.email,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: isDark ? AppColors.gray800 : AppColors.gray200,
      child: Icon(
        Icons.person,
        size: 48,
        color: isDark ? AppColors.gray600 : AppColors.gray400,
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final bool isDark;

  const _StatsRow({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _StatCard(
              isDark: isDark,
              value: controller.eventCount.value.toString(),
              label: 'Events',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              isDark: isDark,
              value: controller.photoCount.value.toString(),
              label: 'Photos',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              isDark: isDark,
              value: controller.rollCount.value.toString(),
              label: 'Rolls',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final bool isDark;
  final String value;
  final String label;

  const _StatCard({
    required this.isDark,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
        border: Border.all(
          color: isDark ? AppColors.gray800 : AppColors.gray100,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.displayMedium.copyWith(
              color: isDark ? Colors.white : AppColors.textMainLight,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: AppTextStyles.caption.copyWith(
              color: isDark ? AppColors.gray400 : AppColors.gray500,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountSection extends StatelessWidget {
  final bool isDark;

  const _AccountSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray400 : AppColors.gray500,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark ? AppColors.gray800 : AppColors.gray100,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            children: [
              _SettingsItem(
                isDark: isDark,
                icon: Icons.person,
                title: 'Personal Information',
                onTap: () {},
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.gray800 : AppColors.gray100,
                indent: 68,
              ),
              _SettingsItem(
                isDark: isDark,
                icon: Icons.notifications,
                title: 'Notifications',
                onTap: () {},
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.gray800 : AppColors.gray100,
                indent: 68,
              ),
              _SettingsItem(
                isDark: isDark,
                icon: Icons.lock,
                title: 'Password & Security',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CameraSection extends StatelessWidget {
  final bool isDark;

  const _CameraSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    // Use the central ProfileController for settings
    final controller = Get.find<ProfileController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Camera',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray400 : AppColors.gray500,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark ? AppColors.gray800 : AppColors.gray100,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            children: [
              Obx(
                () => _ToggleItem(
                  isDark: isDark,
                  icon: Icons.save_alt,
                  title: 'Auto-save to Roll',
                  value: controller.autoSaveToRoll.value,
                  onChanged: (value) => controller.autoSaveToRoll.value = value,
                ),
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.gray800 : AppColors.gray100,
                indent: 16,
                endIndent: 16,
              ),
              Obx(
                () => _ToggleItem(
                  isDark: isDark,
                  icon: Icons.flash_on,
                  title: 'Flash Default On',
                  value: controller.flashDefaultOn.value,
                  onChanged: (value) => controller.flashDefaultOn.value = value,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubscriptionSection extends StatelessWidget {
  final bool isDark;

  const _SubscriptionSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubscriptionController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscription',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray400 : AppColors.gray500,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(AppDimensions.spaceM),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark ? AppColors.gray800 : AppColors.gray100,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Obx(
            () => Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: controller.isPro.value
                            ? Colors.amber.withOpacity(0.1)
                            : AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller.isPro.value ? Icons.star : Icons.star_outline,
                        color: controller.isPro.value
                            ? Colors.amber
                            : AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.isPro.value
                                ? 'Pro Member'
                                : 'Free Plan',
                            style: AppTextStyles.labelLarge.copyWith(
                              color: isDark ? Colors.white : AppColors.textMainLight,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            controller.isPro.value
                                ? 'Enjoy unlimited events and premium filters'
                                : 'Upgrade for unlimited events',
                            style: AppTextStyles.caption.copyWith(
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
                  child: ElevatedButton(
                    onPressed: () => controller.presentPaywall(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.isPro.value
                          ? (isDark ? AppColors.gray800 : AppColors.gray100)
                          : AppColors.primary,
                      foregroundColor: controller.isPro.value
                          ? (isDark ? Colors.white : AppColors.textMainLight)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      controller.isPro.value ? 'Manage Subscription' : 'Upgrade to Pro',
                    ),
                  ),
                ),
                if (controller.isPro.value) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => controller.presentCustomerCenter(),
                    child: Text(
                      'Customer Center',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => controller.restorePurchases(),
                    child: Text(
                      'Restore Purchases',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SupportLegalSection extends StatelessWidget {
  final bool isDark;

  const _SupportLegalSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Support & Legal',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray400 : AppColors.gray500,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
            border: Border.all(
              color: isDark ? AppColors.gray800 : AppColors.gray100,
            ),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4),
            ],
          ),
          child: Column(
            children: [
              _SettingsItem(
                isDark: isDark,
                icon: Icons.help_outline,
                title: 'Support',
                onTap: () =>
                    (context
                            .findAncestorStateOfType<
                              _ProfileSettingsScreenState
                            >())
                        ?._launchURL('mailto:dravid.rahul1526@gmail.com'),
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.gray800 : AppColors.gray100,
                indent: 68,
              ),
              _SettingsItem(
                isDark: isDark,
                icon: Icons.description_outlined,
                title: 'Terms & Conditions',
                onTap: () =>
                    (context
                            .findAncestorStateOfType<
                              _ProfileSettingsScreenState
                            >())
                        ?._launchURL(
                          'https://www.freeprivacypolicy.com/live/cb52cc47-9203-426b-98e7-3a2d4a4cb1ec',
                        ),
              ),
              Divider(
                height: 1,
                color: isDark ? AppColors.gray800 : AppColors.gray100,
                indent: 68,
              ),
              _SettingsItem(
                isDark: isDark,
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () =>
                    (context
                            .findAncestorStateOfType<
                              _ProfileSettingsScreenState
                            >())
                        ?._launchURL(
                          'https://www.freeprivacypolicy.com/live/1888c99f-baaf-4ba1-badb-a64cb08f3c02',
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionsSection extends StatelessWidget {
  final bool isDark;

  const _ActionsSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Log Out Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              try {
                final supabase = Get.find<SupabaseService>();
                await supabase.signOut();
                Get.offAllNamed(AppRoutes.welcome);
              } catch (e, st) {
                debugPrint('[ProfileSettingsScreen] Error signing out: $e');
                debugPrint(st.toString());
                SnackbarHelper.error('Error', 'Failed to sign out: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
              foregroundColor: isDark ? Colors.white : AppColors.textMainLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
                side: BorderSide(
                  color: isDark ? AppColors.gray800 : AppColors.gray200,
                ),
              ),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              'Log Out',
              style: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Delete Account Button
        TextButton(
          onPressed: () => Get.find<ProfileController>().deleteAccount(),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(
            'Delete Account',
            style: AppTextStyles.labelLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Version Info
        Text(
          'Version 1.0.2 (Build 420)',
          style: AppTextStyles.caption.copyWith(
            color: isDark ? AppColors.gray500 : AppColors.gray400,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _SettingsItem({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.labelSmall.copyWith(
                  color: isDark ? Colors.white : AppColors.textMainLight,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? AppColors.gray400 : AppColors.gray400,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleItem({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.labelSmall.copyWith(
                color: isDark ? Colors.white : AppColors.textMainLight,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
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

class _BottomNavBar extends StatelessWidget {
  final bool isDark;

  const _BottomNavBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1f1914) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.gray800 : AppColors.gray200,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Gallery Tab
                Expanded(
                  child: GestureDetector(
                    onTap: () {},
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_library,
                          color: isDark ? AppColors.gray500 : AppColors.gray400,
                          size: 26,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gallery',
                          style: AppTextStyles.caption.copyWith(
                            color: isDark
                                ? AppColors.gray500
                                : AppColors.gray400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Camera Button
                Transform.translate(
                  offset: const Offset(0, -24),
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.black : AppColors.textMainLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? AppColors.backgroundDark
                              : AppColors.backgroundLight,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),

                // Profile Tab (Active)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person, color: AppColors.primary, size: 26),
                      const SizedBox(height: 4),
                      Text(
                        'Profile',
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
          ),
          // Safe Area Spacing
          Container(
            height: 20,
            color: isDark ? const Color(0xFF1f1914) : Colors.white,
          ),
        ],
      ),
    );
  }
}
