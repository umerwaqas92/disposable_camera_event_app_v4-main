import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../main.dart' show appFor, AppFor;
import '../../../../shared/utils/snackbar_helper.dart';

class OnboardingSlide {
  final String imageUrl;
  final String title;
  final String description;

  OnboardingSlide({
    required this.imageUrl,
    required this.title,
    required this.description,
  });
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  final RxInt _currentPage = 0.obs;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCUMb1aUQIsJ2lobVE3Wh9Xpw9mDE5Glqutdu_77ashyqa1V4oZ78P7zttNwTXfZq4T11iOGCGQG8XVH36bgBCD7Vc96D2o6GlOBq5dKiVAOflLii4IHfTNqkIbmn-gQfynxim4mceS6bqRQyCs4IRlRRfPOU-CKT5xa-ZWLk4sGHh1EJ6KdRQwXZR5XrcSiPMy1gp_X_9kbk_u0N9jlyedTHWeb0Opql4nCAopRqIrX_O6OoEM9qS_6S5a5SFI6w2wgR9FSdpbXEw',
      title: 'POV: The best party ever.',
      description: 'Capture the vibe, not just the pose.',
    ),
    OnboardingSlide(
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCtxGOJP3JMuTG1q5wuE5ZKZ1RxAYbNGJ_QMpx_FjSXz52bpaaEtKOUGoqTJEm-po-5Um0I_iWo90WLCw2e-pu7det3BiZa9ZoH21EzJS7J-DaavLsEjSh2P9Cy2NozAztfAYgf52Ti5OE_DQbcUnktZ2l0k0Q6JBLFnBMeQ-m301gfDdoCHd0-Wyb1q6pg4aTHATu-JUDKwUDuyKTJxOeJ-db-10wra-sJ59HQxqzYhz6SYjGne0awDUbr0W0XHtd_KN_u6SaGntc',
      title: 'One shot. No retakes.',
      description: 'Authentic moments only. No filters allowed.',
    ),
    OnboardingSlide(
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCoGSnFrsufM9QCOhuCMtywbdWvx8oUEz_Cs-13U3sBNmy2UT9RJas3bi6ouPjblwL1woXuUo_oKdz1vi5rx7AOt3IKZ7cds28DYOcjmsPd5LLobafcQcMC0P-brvGqksGVdYYpSPtRK4l4k4MB5ACrwjT9gLK8UBhcKKVcuyl5zagmQV180zAMpm97ho0poVTCERdqJPhtJowCVRXlbUwhHVP7gW4SsFsYaCJgA0BSolIatqU0icmu0qbaoqzxn8vW86_ejL6VAnQ',
      title: 'Develops tomorrow at 9AM.',
      description: 'Relive the night together the next morning.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Small delay to ensure initialization is complete
    await Future.delayed(const Duration(milliseconds: 100));
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      if (appFor == AppFor.guest) {
        Get.offAllNamed(AppRoutes.guestConsent);
      } else {
        Get.offAllNamed(AppRoutes.hostDashboard);
      }
    }
  }

  void _showInviteCodeDialog() {
    final TextEditingController codeController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      AlertDialog(
        title: Text(
          'Enter Invite Code',
          style: AppTextStyles.headingSmall.copyWith(
            color: isDark ? AppColors.textMainDark : AppColors.textMainLight,
          ),
        ),
        content: TextField(
          controller: codeController,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: AppTextStyles.headingSmall.copyWith(
            fontFamily: 'monospace',
            letterSpacing: 2,
          ),
          decoration: InputDecoration(
            hintText: 'ABC123',
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: isDark ? AppColors.gray600 : AppColors.gray400,
            ),
            filled: true,
            fillColor: isDark ? AppColors.gray800 : AppColors.gray100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              borderSide: BorderSide.none,
            ),
          ),
          maxLength: 6,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.textSubLight,
              ),
            ),
          ),
          AppPrimaryButton(
            text: 'Join',
            onPressed: () {
              final code = codeController.text.trim().toUpperCase();
              if (code.isNotEmpty && code.length == 6) {
                Get.back();
                // Navigate to guest login with invite code
                Get.toNamed('${AppRoutes.guestLogin}?inviteCode=$code');
              } else {
                SnackbarHelper.error(
                  'Invalid Code',
                  'Please enter a valid 6-character invite code',
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.spaceM,
              ),
              child: Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Carousel
                    SizedBox(
                      height: 420,
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (index) => _currentPage.value = index,
                        itemCount: _slides.length,
                        itemBuilder: (context, index) {
                          final slide = _slides[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spaceS,
                            ),
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusLarge,
                                  ),
                                  child: Stack(
                                    children: [
                                      Image.network(
                                        slide.imageUrl,
                                        width: Get.width * 0.85,
                                        height: 320,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Container(
                                                width: Get.width * 0.85,
                                                height: 320,
                                                color: isDark
                                                    ? AppColors.gray800
                                                    : AppColors.gray200,
                                                child: Icon(
                                                  Icons.image,
                                                  size: 64,
                                                  color: isDark
                                                      ? AppColors.gray600
                                                      : AppColors.gray400,
                                                ),
                                              );
                                            },
                                      ),
                                      Container(
                                        width: Get.width * 0.85,
                                        height: 320,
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
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppDimensions.spaceM),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.spaceS,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slide.title,
                                        style: AppTextStyles.headingSmall
                                            .copyWith(
                                              color: isDark
                                                  ? AppColors.textMainDark
                                                  : AppColors.textMainLight,
                                            ),
                                      ),
                                      const SizedBox(
                                        height: AppDimensions.spaceXS,
                                      ),
                                      Text(
                                        slide.description,
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                              color: isDark
                                                  ? AppColors.textSubDark
                                                  : AppColors.textSubLight,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceM),

                    // Page Indicator
                    Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage.value == index ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage.value == index
                                  ? AppColors.primary
                                  : (isDark
                                        ? AppColors.gray700
                                        : AppColors.gray300),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceL),

                    // Features Grid
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceM,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _FeatureCard(
                              icon: Icons.qr_code_scanner,
                              title: 'INSTANT',
                              description: 'Scan to Join',
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceS),
                          Expanded(
                            child: _FeatureCard(
                              icon: Icons.block,
                              title: 'RAW',
                              description: 'No Retakes',
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceS),
                          Expanded(
                            child: _FeatureCard(
                              icon: Icons.hourglass_top,
                              title: 'DELAY',
                              description: 'Wait for it',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceXL),

                    // Action Buttons - Dynamic based on appFor mode
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceM,
                      ),
                      child: AppPrimaryButton(
                        text: appFor == AppFor.guest ? 'Join event' : 'Host a party',
                        onPressed: () {
                          if (appFor == AppFor.guest) {
                            // Guest mode: Show dialog to enter invite code
                            _showInviteCodeDialog();
                          } else {
                            // Host mode: Navigate to signup
                            Get.toNamed(AppRoutes.signup);
                          }
                        },
                        width: double.infinity,
                      ),
                    ),

                    const SizedBox(height: AppDimensions.spaceM),

                    // Footer - Only show in host mode
                    if (appFor == AppFor.host)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spaceM,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isDark
                                    ? AppColors.textSubDark
                                    : AppColors.textSubLight,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Get.toNamed(AppRoutes.login),
                              child: Text(
                                'Log in',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: AppDimensions.spaceS),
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

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceS),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: isDark ? AppColors.borderDark : const Color(0xFFE6E0DB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: AppDimensions.iconL),
          const SizedBox(height: AppDimensions.spaceXS),
          Text(
            title,
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark ? AppColors.textMainDark : AppColors.textMainLight,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: AppTextStyles.caption.copyWith(
              color: isDark ? AppColors.textSubDark : AppColors.textSubLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
