import 'package:get/get.dart';
import 'app_routes.dart';
import '../../features/auth/views/login_screen.dart';
import '../../features/auth/views/signup_screen.dart';
import '../../features/auth/views/welcome_screen.dart';
import '../../features/auth/views/forgot_password_screen.dart';
import '../../features/guest/views/capture_confirmation_screen.dart';
import '../../features/guest/views/guest_camera_screen.dart';
import '../../features/guest/views/guest_consent_screen.dart';
import '../../features/guest/views/guest_landing_screen.dart';
import '../../features/guest/views/guest_login_screen.dart';
import '../../features/host/views/edit_event_screen.dart';
import '../../features/host/views/create_event_screen.dart';
import '../../features/host/views/event_details_share_screen.dart';
import '../../../data/models/event_model.dart';
import '../../features/host/views/host_dashboard_screen.dart';
import '../../features/host/views/host_camera_screen.dart';
import '../../features/host/views/host_photo_review_screen.dart';
import '../../features/gallery/views/gallery_export_screen.dart';
import '../../features/gallery/views/photobook_ordering_screen.dart';
import '../../features/gallery/views/revealed_gallery_screen.dart';
import '../../features/profile/views/profile_settings_screen.dart';
import '../../features/subscription/views/subscription_options_screen.dart';
import '../../features/subscription/views/paywall_screen.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: AppRoutes.initial,
      page: () => const WelcomeScreen(),
      // transition: Transition.fadeIn  ,
    ),
    GetPage(
      name: AppRoutes.welcome,
      page: () => const WelcomeScreen(),
      // transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      // transition: Transition.rightToLeft,
    ),
    // Guest Routes
    GetPage(
      name: AppRoutes.guestJoin,
      page: () => const GuestLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.guestLogin,
      page: () => const GuestLoginScreen(),
    ),
    GetPage(
      name: AppRoutes.guestLanding,
      page: () => const GuestLandingScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.guestConsent,
      page: () => const GuestConsentScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.guestCamera,
      page: () => const GuestCameraScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.captureConfirmation,
      page: () => const CaptureConfirmationScreen(),
      transition: Transition.downToUp,
      fullscreenDialog: true,
    ),
    // Host Routes
    GetPage(
      name: AppRoutes.hostDashboard,
      page: () => const HostDashboardScreen(),
      // transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.createEvent,
      page: () => const CreateEventScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.editEvent,
      page: () => EditEventScreen(event: Get.arguments as EventModel),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.eventDetails,
      page: () => const EventDetailsShareScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.hostCamera,
      page: () => const HostCameraScreen(),
      //   transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.hostPhotoReview,
      page: () => const HostPhotoReviewScreen(),
      // transition: Transition.rightToLeft,
    ),
    // Gallery Routes
    GetPage(
      name: AppRoutes.revealedGallery,
      page: () => const RevealedGalleryScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.galleryExport,
      page: () => const GalleryExportScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.photobookOrder,
      page: () => const PhotobookOrderingScreen(),
      // transition: Transition.rightToLeft,
    ),
    // Other
    GetPage(
      name: AppRoutes.profileSettings,
      page: () => const ProfileSettingsScreen(),
      // tra nsition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.subscriptionOptions,
      page: () => const SubscriptionOptionsScreen(),
      // transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.paywall,
      page: () => const PaywallScreen(),
    ),
  ];
}
