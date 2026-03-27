abstract class AppRoutes {
  AppRoutes._();

  static const String initial = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  // Guest Routes
  static const String guestJoin = '/join/:inviteCode';
  static const String guestLogin = '/guest/login';
  static const String guestLanding = '/guest/landing';
  static const String guestConsent = '/guest/consent';
  static const String guestCamera = '/guest/camera';
  static const String captureConfirmation = '/guest/capture-confirmation';

  // Host Routes
  static const String hostDashboard = '/host/dashboard';
  static const String createEvent = '/host/create-event';
  static const String editEvent = '/host/edit-event';
  static const String eventDetails = '/host/event-details';
  static const String hostCamera = '/host/camera';
  static const String hostCameraSelection = '/host/camera-selection';
  static const String hostPhotoReview = '/host/photo-review';

  // Gallery Routes
  static const String revealedGallery = '/gallery/revealed';
  static const String galleryExport = '/gallery/export';
  static const String photobookOrder = '/gallery/photobook';

  // Other
  static const String profileSettings = '/profile/settings';
  static const String subscriptionOptions = '/subscription';
  static const String paywall = '/paywall';
}
