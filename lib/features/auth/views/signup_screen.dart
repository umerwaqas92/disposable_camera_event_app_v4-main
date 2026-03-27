import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/buttons/icon_button.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/forms/app_password_field.dart';
import '../../../../shared/widgets/forms/app_text_field.dart';
import '../../../data/repositories/supabase_service.dart';
import '../controllers/auth_controller.dart';
import '../../../../shared/utils/snackbar_helper.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool agreeToTerms = true.obs;

  // Password strength
  final RxInt passwordStrength = 0.obs; // 0-4

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  void _checkPasswordStrength(String value) {
    int strength = 0;
    if (value.isEmpty) {
      passwordStrength.value = 0;
      return;
    }
    if (value.length >= 8) strength++;
    if (value.length >= 12) strength++;
    if (RegExp(r'[A-Z]').hasMatch(value)) strength++;
    if (RegExp(r'[0-9]').hasMatch(value)) strength++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) strength++;

    passwordStrength.value = strength.clamp(0, 4);
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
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

  Future<void> _handleSignup() async {
    if (_formKey.currentState!.validate() && agreeToTerms.value) {
      isLoading.value = true;
      try {
        final supabase = Get.find<SupabaseService>();
        await supabase.signUp(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          fullName: _fullNameController.text.trim(),
        );
        Get.offAllNamed(AppRoutes.hostDashboard);
      } catch (e, st) {
        debugPrint('[SignupScreen] Error signing up: $e');
        debugPrint(st.toString());
        SnackbarHelper.error(
          'Signup Failed',
          'Unable to create account. Please try again.',
        );
      } finally {
        isLoading.value = false;
      }
    } else if (!agreeToTerms.value) {
      SnackbarHelper.warning(
        'Terms Required',
        'Please agree to the Terms of Service',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceS,
                vertical: AppDimensions.spaceS,
              ),
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.arrow_back,
                    onPressed: () => Get.back(),
                  ),
                  const SizedBox(width: AppDimensions.spaceS),
                  Expanded(
                    child: Text(
                      'Become a Host',
                      style: AppTextStyles.headingSmall.copyWith(
                        color: isDark
                            ? AppColors.textMainDark
                            : AppColors.textMainLight,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXL),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceM,
                  vertical: AppDimensions.spaceS,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppDimensions.spaceS),

                      // Title
                      Text(
                        'Create your ',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: isDark
                              ? AppColors.textMainDark
                              : AppColors.textMainLight,
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          text: 'Host Account',
                          style: AppTextStyles.displayMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spaceS),

                      Text(
                        'Start capturing every POV at your next event securely.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark ? AppColors.gray400 : AppColors.gray500,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spaceL),

                      // Social Login Buttons
                      if (GetPlatform.isIOS) ...[
                        _SocialSignupButton(
                          icon: Icons.phone_iphone,
                          label: 'Continue with Apple',
                          onTap: () {
                            final authController = Get.find<AuthController>();
                            authController.signInWithApple();
                          },
                        ),
                        const SizedBox(height: AppDimensions.spaceS),
                      ],

                      _SocialSignupButton(
                        customIcon: SizedBox(
                          width: 22,
                          height: 22,
                          child: Center(
                            child: Text(
                              'G',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange[600],
                                height: 1.0, // Line height to prevent vertical offset
                              ),
                            ),
                          ),
                        ),
                        label: 'Continue with Google',
                        onTap: () {
                          final authController = Get.put(AuthController());
                          authController.signInWithGoogle();
                        },
                      ),

                      const SizedBox(height: AppDimensions.spaceL),

                      // Divider
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? AppColors.gray700
                                  : AppColors.gray200,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spaceM,
                            ),
                            child: Text(
                              'or sign up with email',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.gray400,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? AppColors.gray700
                                  : AppColors.gray200,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.spaceL),

                      // Full Name Field
                      AppTextField(
                        label: 'Full Name',
                        hint: 'John Doe',
                        controller: _fullNameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        prefixIcon: const Icon(Icons.person_outline),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppDimensions.spaceM),

                      // Email Field
                      AppTextField(
                        label: 'Email',
                        hint: 'you@example.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                        suffixIcon:
                            _emailController.text.isNotEmpty &&
                                GetUtils.isEmail(_emailController.text)
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              )
                            : null,
                      ),

                      const SizedBox(height: AppDimensions.spaceM),

                      // Password Field with Strength Meter
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppPasswordField(
                            label: 'Password',
                            hint: 'Min. 8 characters',
                            controller: _passwordController,
                            textInputAction: TextInputAction.next,
                            validator: _validatePassword,
                            onChanged: _checkPasswordStrength,
                          ),
                          const SizedBox(height: AppDimensions.spaceXS),
                          // Password Strength Meter
                          Obx(
                            () => Row(
                              children: List.generate(
                                4,
                                (index) => Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: EdgeInsets.only(
                                      right: index < 3 ? 6 : 0,
                                    ),
                                    decoration: BoxDecoration(
                                      color: index < passwordStrength.value
                                          ? (passwordStrength.value <= 1
                                                ? AppColors.error
                                                : passwordStrength.value == 2
                                                ? AppColors.warning
                                                : AppColors.success)
                                          : (isDark
                                                ? AppColors.gray700
                                                : AppColors.gray200),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceXS),
                          Obx(
                            () => Text(
                              passwordStrength.value == 0
                                  ? ''
                                  : passwordStrength.value <= 1
                                  ? 'Weak password'
                                  : passwordStrength.value == 2
                                  ? 'Medium strength'
                                  : passwordStrength.value == 3
                                  ? 'Strong password'
                                  : 'Very strong',
                              style: AppTextStyles.caption.copyWith(
                                color: passwordStrength.value <= 1
                                    ? AppColors.error
                                    : passwordStrength.value == 2
                                    ? AppColors.warning
                                    : AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.spaceM),

                      // Confirm Password Field
                      AppPasswordField(
                        label: 'Confirm Password',
                        hint: 'Re-enter password',
                        controller: _confirmPasswordController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _handleSignup(),
                        validator: _validateConfirmPassword,
                      ),

                      const SizedBox(height: AppDimensions.spaceM),

                      // Privacy Trust Signal
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.spaceS),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusMedium,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock,
                              color: AppColors.primary,
                              size: AppDimensions.iconMedium,
                            ),
                            const SizedBox(width: AppDimensions.spaceS),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTextStyles.caption.copyWith(
                                    height: 1.5,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Secure & Private. ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppColors.textMainDark
                                            : AppColors.textMainLight,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          'Your event data is encrypted and we never share your memories without permission.',
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.gray300
                                            : AppColors.gray600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spaceXL * 1.5),
                    ],
                  ),
                ),
              ),
            ),

            // Action Area
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceM),
              child: Column(
                children: [
                  Obx(
                    () => AppPrimaryButton(
                      text: 'Create Account',
                      onPressed: _handleSignup,
                      isLoading: isLoading.value,
                      width: double.infinity,
                    ),
                  ),

                  const SizedBox(height: AppDimensions.spaceS),

                  // Terms Text
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.caption.copyWith(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                      ),
                      children: [
                        const TextSpan(text: 'By joining, you agree to our '),
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _launchURL(
                              'https://www.freeprivacypolicy.com/live/cb52cc47-9203-426b-98e7-3a2d4a4cb1ec',
                            ),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => _launchURL(
                              'https://www.freeprivacypolicy.com/live/1888c99f-baaf-4ba1-badb-a64cb08f3c02',
                            ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Footer Login Link
            Padding(
              padding: const EdgeInsets.only(
                left: AppDimensions.spaceM,
                right: AppDimensions.spaceM,
                bottom: AppDimensions.spaceL,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isDark
                          ? AppColors.textMainDark
                          : AppColors.textMainLight,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.login),
                    child: Text(
                      'Log In',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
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

class _SocialSignupButton extends StatelessWidget {
  final IconData? icon;
  final Widget? customIcon;
  final String label;
  final Color? iconColor;
  final VoidCallback onTap;

  const _SocialSignupButton({
    this.icon,
    this.customIcon,
    required this.label,
    this.iconColor,
    required this.onTap,
  }) : assert(icon != null || customIcon != null, 'Either icon or customIcon must be provided');

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppDimensions.buttonHeightMedium,
        decoration: BoxDecoration(
          color: isDark ? AppColors.gray800 : Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: Border.all(
            color: isDark ? AppColors.gray700 : AppColors.gray200,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (customIcon != null)
              customIcon!
            else if (icon != null)
              Icon(
                icon,
                color:
                    iconColor ??
                    (isDark ? AppColors.textMainDark : AppColors.textMainLight),
                size: 22,
              ),
            const SizedBox(width: AppDimensions.spaceS),
            Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(
                color: isDark
                    ? AppColors.textMainDark
                    : AppColors.textMainLight,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
