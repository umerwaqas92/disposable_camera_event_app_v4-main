import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../../app/constants/revenue_cat_constants.dart';
import '../../data/repositories/supabase_service.dart';
import '../../features/subscription/views/paywall_screen.dart';
import 'package:get/get.dart';
import '../utils/snackbar_helper.dart';

class SubscriptionController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  // Customer info state
  final Rx<CustomerInfo?> customerInfo = Rx<CustomerInfo?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isInitialized = false.obs;

  // Credits tracking for both products (both are consumables now)
  // one_event: 100 participants
  final RxInt oneEventCreditsRemaining = 0.obs;
  final RxInt oneEventCreditsPurchased = 0.obs;
  final RxInt oneEventCreditsUsed = 0.obs;
  // unlimited_participants: unlimited participants
  final RxInt unlimitedParticipantsCreditsRemaining = 0.obs;
  final RxInt unlimitedParticipantsCreditsPurchased = 0.obs;
  final RxInt unlimitedParticipantsCreditsUsed = 0.obs;

  // Backward compatibility: isPro returns true if user has unlimited participants credits
  RxBool get isPro => (unlimitedParticipantsCreditsRemaining.value > 0).obs;

  // Backward compatibility: hasUnlimitedEvent returns true if user has unlimited participants credits
  RxBool get hasUnlimitedEvent => (unlimitedParticipantsCreditsRemaining.value > 0).obs;

  // Available packages from RevenueCat
  final RxList<Package> availablePackages = <Package>[].obs;
  Package? oneEventPackage;
  Package? unlimitedParticipantsPackage;

  Completer<void>? _initCompleter;

  @override
  void onInit() {
    super.onInit();
    _initCompleter = Completer<void>();
    initPlatformState();
  }

  Future<void> get initialization => _initCompleter?.future ?? Future.value();

  Future<void> initPlatformState() async {
    try {
      await Purchases.setLogLevel(LogLevel.debug);

      PurchasesConfiguration configuration;
      if (Platform.isAndroid) {
        configuration = PurchasesConfiguration(RevenueCatConstants.googleApiKey);
      } else if (Platform.isIOS || Platform.isMacOS) {
        configuration = PurchasesConfiguration(RevenueCatConstants.appleApiKey);
      } else {
        configuration = PurchasesConfiguration(RevenueCatConstants.googleApiKey);
      }

      await Purchases.configure(configuration);

      // Listen for customer info updates
      Purchases.addCustomerInfoUpdateListener((info) {
        customerInfo.value = info;
      });

      // Fetch initial customer info and offerings
      final info = await Purchases.getCustomerInfo();
      customerInfo.value = info;

      // Fetch offerings to get packages
      await _fetchOfferings();

      // Fetch credits from database
      await _fetchCredits();

      isInitialized.value = true;
      _initCompleter?.complete();
    } on PlatformException catch (e) {
      debugPrint('Error initializing RevenueCat: $e');
      isInitialized.value = false;
      _initCompleter?.completeError(e);
    }
  }

  /// Fetch offerings and identify packages
  Future<void> _fetchOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      final defaultOffering = offerings.current;

      if (defaultOffering != null) {
        availablePackages.value = defaultOffering.availablePackages;

        debugPrint('[SubscriptionController] Offering: ${defaultOffering.identifier}');
        debugPrint('[SubscriptionController] Available packages: ${defaultOffering.availablePackages.length}');

        // Debug: Log all available products
        for (final package in defaultOffering.availablePackages) {
          debugPrint('[SubscriptionController] - Package: ${package.identifier}, Product: ${package.storeProduct.identifier}, Price: ${package.storeProduct.priceString}');
        }

        // Identify packages by product ID
        for (final package in defaultOffering.availablePackages) {
          if (package.storeProduct.identifier ==
              RevenueCatConstants.oneEventConsumableProductId) {
            oneEventPackage = package;
            debugPrint('[SubscriptionController] ✓ Found one_event package: ${package.identifier} → Price: ${package.storeProduct.priceString}');
          } else if (package.storeProduct.identifier ==
              RevenueCatConstants.unlimitedParticipantsEventProductId) {
            unlimitedParticipantsPackage = package;
            debugPrint('[SubscriptionController] ✓ Found unlimited_participants package: ${package.identifier} → Price: ${package.storeProduct.priceString}');
          }
        }

        // Warning if packages not found
        if (oneEventPackage == null) {
          debugPrint('[SubscriptionController] ⚠ one_event package NOT found (looking for: ${RevenueCatConstants.oneEventConsumableProductId})');
        }
        if (unlimitedParticipantsPackage == null) {
          debugPrint('[SubscriptionController] ⚠ unlimited_participants package NOT found (looking for: ${RevenueCatConstants.unlimitedParticipantsEventProductId})');
        }
      } else {
        debugPrint('[SubscriptionController] ⚠ No default offering found');
      }
    } catch (e) {
      debugPrint('[SubscriptionController] Error fetching offerings: $e');
    }
  }

  /// Fetch credits from database
  Future<void> _fetchCredits() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) return;

      // Fetch one_event credits (100 participants)
      final credits = await _supabaseService.getUserCredits(user.id);
      oneEventCreditsPurchased.value = credits['total_purchased'] ?? 0;
      oneEventCreditsUsed.value = credits['total_used'] ?? 0;
      oneEventCreditsRemaining.value = credits['remaining'] ?? 0;

      // Fetch unlimited participants credits
      final unlimitedCredits = await _supabaseService.getUserUnlimitedCredits(user.id);
      unlimitedParticipantsCreditsPurchased.value = unlimitedCredits['unlimited_purchased'] ?? 0;
      unlimitedParticipantsCreditsUsed.value = unlimitedCredits['unlimited_used'] ?? 0;
      unlimitedParticipantsCreditsRemaining.value = unlimitedCredits['unlimited_remaining'] ?? 0;

      debugPrint('[SubscriptionController] Credits (100): ${oneEventCreditsRemaining.value} remaining');
      debugPrint('[SubscriptionController] Credits (unlimited): ${unlimitedParticipantsCreditsRemaining.value} remaining');
    } catch (e) {
      debugPrint('[SubscriptionController] Error fetching credits: $e');
    }
  }

  /// Check if user can create an event
  Future<bool> canCreateEvent() async {
    // Check if user has any remaining credits (either type)
    return oneEventCreditsRemaining.value > 0 || unlimitedParticipantsCreditsRemaining.value > 0;
  }

  /// Show paywall and return true if user can now create event
  Future<bool> showPaywallAndCheck() async {
    // Ensure initialized
    if (!isInitialized.value) {
      await initialization;
    }

    // Show paywall as bottom sheet
    final result = await Get.bottomSheet(
      const PaywallScreen(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
    );

    if (result == true) {
      // Refresh credits after purchase
      await _fetchCredits();
      return await canCreateEvent();
    }

    return false;
  }

  /// Purchase one_event consumable package (100 participants)
  Future<bool> purchaseOneEvent() async {
    if (oneEventPackage == null) {
      SnackbarHelper.error('Error', 'One event package not available');
      return false;
    }

    isLoading.value = true;
    try {
      final info = await Purchases.purchasePackage(oneEventPackage!);

      // Add credit to database
      final user = _supabaseService.currentUser;
      if (user != null) {
        await _supabaseService.addOneEventCredit(user.id);
        await _fetchCredits();
      }

      customerInfo.value = info;
      SnackbarHelper.success('Success', 'Event credit (100 participants) added!');
      Navigator.of(Get.overlayContext!).pop(true); // Close bottom sheet with result
      return true;
    } on PlatformException catch (e) {
      var errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
        SnackbarHelper.error('Error', e.message ?? 'Purchase failed');
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Purchase unlimited_participants consumable package
  Future<bool> purchaseUnlimitedEvent() async {
    if (unlimitedParticipantsPackage == null) {
      SnackbarHelper.error('Error', 'Unlimited participants package not available');
      return false;
    }

    isLoading.value = true;
    try {
      final info = await Purchases.purchasePackage(unlimitedParticipantsPackage!);

      // Add credit to database
      final user = _supabaseService.currentUser;
      if (user != null) {
        await _supabaseService.addUnlimitedParticipantsCredit(user.id);
        await _fetchCredits();
      }

      customerInfo.value = info;
      SnackbarHelper.success('Success', 'Unlimited participants event credit added!');
      Navigator.of(Get.overlayContext!).pop(true); // Close bottom sheet with result
      return true;
    } on PlatformException catch (e) {
      var errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
        SnackbarHelper.error('Error', e.message ?? 'Purchase failed');
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Use one event credit (called after event creation with 100 participants)
  Future<void> consumeOneEventCredit() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) {
        debugPrint('[SubscriptionController] No user logged in');
        return;
      }

      await _supabaseService.useOneEventCredit(user.id);
      await _fetchCredits();

      debugPrint('[SubscriptionController] One event credit consumed');
    } catch (e) {
      debugPrint('[SubscriptionController] Error consuming credit: $e');
    }
  }

  /// Use unlimited participants credit (called after event creation with unlimited participants)
  Future<void> consumeUnlimitedParticipantsCredit() async {
    try {
      final user = _supabaseService.currentUser;
      if (user == null) {
        debugPrint('[SubscriptionController] No user logged in');
        return;
      }

      await _supabaseService.useUnlimitedParticipantsCredit(user.id);
      await _fetchCredits();

      debugPrint('[SubscriptionController] Unlimited participants credit consumed');
    } catch (e) {
      debugPrint('[SubscriptionController] Error consuming unlimited credit: $e');
    }
  }

  Future<void> login(String appUserId) async {
    try {
      if (!isInitialized.value) {
        debugPrint('Waiting for RevenueCat initialization...');
        await initialization;
      }
      final logInResult = await Purchases.logIn(appUserId);
      customerInfo.value = logInResult.customerInfo;
      await _fetchCredits();
    } catch (e) {
      debugPrint('Error logging in to RevenueCat: $e');
    }
  }

  Future<void> logout() async {
    try {
      final info = await Purchases.logOut();
      customerInfo.value = info;
      oneEventCreditsRemaining.value = 0;
      oneEventCreditsPurchased.value = 0;
      oneEventCreditsUsed.value = 0;
      unlimitedParticipantsCreditsRemaining.value = 0;
      unlimitedParticipantsCreditsPurchased.value = 0;
      unlimitedParticipantsCreditsUsed.value = 0;
    } catch (e) {
      debugPrint('Error logging out of RevenueCat: $e');
    }
  }

  Future<void> restorePurchases() async {
    isLoading.value = true;
    try {
      final info = await Purchases.restorePurchases();
      customerInfo.value = info;
      await _fetchCredits();
      SnackbarHelper.success('Success', 'Purchases restored successfully');
    } catch (e) {
      debugPrint('Error restoring purchases: $e');
      SnackbarHelper.error('Error', 'Failed to restore purchases');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get formatted price for one_event package
  String? getOneEventPrice() {
    return oneEventPackage?.storeProduct.priceString;
  }

  /// Get formatted price for unlimited_participants package
  String? getUnlimitedEventPrice() {
    return unlimitedParticipantsPackage?.storeProduct.priceString;
  }

  /// Refresh credits and packages
  @override
  Future<void> refresh() async {
    await _fetchOfferings();
    await _fetchCredits();
    final info = await Purchases.getCustomerInfo();
    customerInfo.value = info;
  }

  /// Present paywall (for profile settings)
  Future<void> presentPaywall() async {
    final result = await Get.toNamed('/paywall');
    if (result == true) {
      await refresh();
    }
  }

  /// Present customer center for managing subscriptions
  Future<void> presentCustomerCenter() async {
    try {
      await RevenueCatUI.presentCustomerCenter();
      // Refresh after closing customer center
      await refresh();
    } catch (e) {
      debugPrint('[SubscriptionController] Error presenting customer center: $e');
    }
  }
}
