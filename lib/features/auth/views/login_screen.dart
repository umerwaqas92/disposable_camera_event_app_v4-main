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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final RxBool isLoading = false.obs;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      isLoading.value = true;
      try {
        final supabase = Get.find<SupabaseService>();
        await supabase.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        Get.offAllNamed(AppRoutes.hostDashboard);
      } catch (e, st) {
        debugPrint('[LoginScreen] Error signing in: $e');
        debugPrint(st.toString());
        SnackbarHelper.error(
          'Login Failed',
          'Invalid email or password. Please try again.',
        );
      } finally {
        isLoading.value = false;
      }
    }
  }

  void _handleAppleLogin() {
    final authController = Get.find<AuthController>();
    authController.signInWithApple();
  }

  void _handleGoogleLogin() {
    final authController = Get.find<AuthController>();
    authController.signInWithGoogle();
  }

  void _handleForgotPassword() {
    Get.toNamed(AppRoutes.forgotPassword, arguments: _emailController.text);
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
                      'Host Login',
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
                    children: [
                      const SizedBox(height: AppDimensions.spaceM),

                      // Logo / Header
                      Container(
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

                      const SizedBox(height: AppDimensions.spaceL),

                      Text(
                        'Welcome Back, Host!',
                        style: AppTextStyles.displayMedium.copyWith(
                          color: isDark
                              ? AppColors.textMainDark
                              : AppColors.textMainLight,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: AppDimensions.spaceXS),

                      Text(
                        'Log in to view your disposable camera gallery and manage events.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark
                              ? const Color(0xFFD0C0B0)
                              : AppColors.textSubLight,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: AppDimensions.spaceXL),

                      // Email Field
                      AppTextField(
                        label: 'Email Address',
                        hint: 'Enter your email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!GetUtils.isEmail(value)) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: AppDimensions.spaceM),

                      // Password Field
                      AppPasswordField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _passwordController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _handleLogin(),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      // Forgot Password Link
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _handleForgotPassword,
                          child: Text(
                            'Forgot Password?',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spaceS),

                      // Login Button
                      Obx(
                        () => AppPrimaryButton(
                          text: 'Log In',
                          onPressed: _handleLogin,
                          isLoading: isLoading.value,
                          width: double.infinity,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spaceL),

                      // Divider
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? const Color(0xFF4A3B2A)
                                  : const Color(0xFFE6E0DB),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spaceM,
                            ),
                            child: Text(
                              'Or continue with',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isDark
                                    ? const Color(0xFFA08C75)
                                    : AppColors.textSubLight,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: isDark
                                  ? const Color(0xFF4A3B2A)
                                  : const Color(0xFFE6E0DB),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.spaceL),

                      // Social Login Buttons
                      Row(
                        children: [
                          if (GetPlatform.isIOS) ...[
                            Expanded(
                              child: _SocialButton(
                                icon: Icons.apple,
                                label: 'Apple',
                                backgroundColor: AppColors.textMainLight,
                                foregroundColor: Colors.white,
                                onPressed: _handleAppleLogin,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceM),
                          ],
                          Expanded(
                            child: _SocialButton(
                              icon: null, // Will use custom Google G icon
                              customIcon: Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                child: Text(
                                  'G',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange[600],
                                    height: 1.0, // Line height to prevent vertical offset
                                  ),
                                ),
                              ),
                              label: 'Google',
                              backgroundColor: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.white,
                              foregroundColor: isDark
                                  ? AppColors.textMainDark
                                  : AppColors.textMainLight,
                              borderColor: isDark
                                  ? AppColors.borderDark
                                  : const Color(0xFFE6E0DB),
                              onPressed: _handleGoogleLogin,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppDimensions.spaceXL),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceM,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'New here? ',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: isDark
                              ? const Color(0xFFA08C75)
                              : AppColors.textSubLight,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.signup),
                        child: Text(
                          'Create an event',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceS),
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.caption.copyWith(
                        color: isDark ? AppColors.gray400 : AppColors.gray500,
                      ),
                      children: [
                        const TextSpan(
                          text: 'By logging in, you agree to our ',
                        ),
                        TextSpan(
                          text: 'Terms',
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
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimensions.spaceM),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData? icon;
  final Widget? customIcon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  const _SocialButton({
    this.icon,
    this.customIcon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    required this.onPressed,
  }) : assert(icon != null || customIcon != null, 'Either icon or customIcon must be provided');

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: AppDimensions.buttonHeightMedium,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLarge),
          border: borderColor != null ? Border.all(color: borderColor!) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (customIcon != null)
              customIcon!
            else if (icon != null)
              Icon(icon, color: foregroundColor, size: 20),
            const SizedBox(width: AppDimensions.spaceXS),
            Text(
              label,
              style: AppTextStyles.buttonMedium.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
