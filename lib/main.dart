import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/theme/app_theme.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'shared/controllers/theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/repositories/supabase_service.dart';
import 'data/repositories/local_photo_repository.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'shared/controllers/subscription_controller.dart';
import 'features/guest/controllers/guest_session_controller.dart';
import 'features/auth/views/welcome_screen.dart';

enum AppFor {
  guest,
  host,
}

final appFor = AppFor.host;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://zxhsldbdjzzkkibzezmy.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp4aHNsZGJkanp6a2tpYnplem15Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTM4Njk1MDUsImV4cCI6MjA2OTQ0NTUwNX0.T7r83MLmqmvnJXVzREIXxGE5j3qyXOOz6YDd2ZvKKPs',
  );

  // Inject services
  Get.put(SupabaseService());
  Get.put(LocalPhotoRepository());
  Get.put(AuthController());
  final subscriptionController = Get.put(SubscriptionController());

  // Wait for RevenueCat to initialize before logging in
  final session = Supabase.instance.client.auth.currentSession;
  if (session != null) {
    await subscriptionController.initialization;
    await subscriptionController.login(session.user.id);
  }

  // Inject GuestSessionController for guest mode
  if (appFor == AppFor.guest) {
    Get.put(GuestSessionController());
    debugPrint('[Main] Guest mode: GuestSessionController injected');
  }

  // Determine initial route based on mode and session
  final String initialRoute = _getInitialRoute();

  runApp(MyApp(initialRoute: initialRoute));
}

/// Determines the initial route based on app mode and current state.
String _getInitialRoute() {
  final session = Supabase.instance.client.auth.currentSession;
  debugPrint('[Main] Initial session: ${session != null ? 'Present' : 'None'}');
  debugPrint('[Main] App mode: ${appFor.name}');

  if (appFor == AppFor.host) {
    // Host mode: Check for session, redirect to dashboard or welcome
    return session != null ? AppRoutes.hostDashboard : AppRoutes.welcome;
  } else {
    // Guest mode: If session exists, go to guest consent screen
    if (session != null) {
      debugPrint('[Main] Guest session found, redirecting to guest consent');
      return AppRoutes.guestConsent;
    }

    // Check URL for /join pattern
    // In web, the URL path is available via Uri.base
    try {
      final uri = Uri.base;
      final path = uri.path; // Gets the path without query params

      debugPrint('[Main] Current URL path: $path');

      // Check if URL contains /join/ pattern
      if (path.contains('/join/')) {
        debugPrint('[Main] Detected /join/ URL, using guest join route');
        return AppRoutes.welcome; // Will be handled by routing
      }
    } catch (e) {
      debugPrint('[Main] Error detecting URL: $e');
    }

    // Default to welcome screen for guest mode
    return AppRoutes.welcome;
  }
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    // Initialize ThemeController
    final themeController = Get.put(ThemeController());

    return Obx(
      () => GetMaterialApp(
        title: 'Dispo - Disposable Camera Events',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.isDarkMode.value
            ? ThemeMode.dark
            : ThemeMode.light,
        initialRoute: initialRoute,
        unknownRoute: GetPage(
          name: '/not-found',
          page: () => WelcomeScreen(),
        ),
        routingCallback: (routing) {
          if (appFor == AppFor.guest &&
              (routing?.current == AppRoutes.hostDashboard ||
                  routing?.current == '/')) {
            final session = Supabase.instance.client.auth.currentSession;
            if (session != null) {
              debugPrint(
                  '[Main] Intercepted navigation in guest mode, redirecting to consent');
              Get.offAllNamed(AppRoutes.guestConsent);
            }
          }
        },
        getPages: AppPages.routes,
        defaultTransition: Transition.topLevel,
        // transitionDuration: const Duration(milliseconds: 300),
        builder: (context, child) => child!,
      ),
    );
  }
}
