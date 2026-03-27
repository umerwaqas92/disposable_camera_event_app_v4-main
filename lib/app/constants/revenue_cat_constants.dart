class RevenueCatConstants {
  // Use --dart-define to override API keys for production:
  // flutter run --dart-define=REVENUECAT_GOOGLE_KEY=prod_key --dart-define=REVENUECAT_APPLE_KEY=prod_key
  static const googleApiKey = String.fromEnvironment(
    'REVENUECAT_GOOGLE_KEY',
    defaultValue: 'goog_zHdTpPboNkQnHWtrUHeBWyCnpjM',
  );
  static const appleApiKey = String.fromEnvironment(
    'REVENUECAT_APPLE_KEY',
    defaultValue: 'appl_uVSjGCXZfPErNNHBwyQtQwvKtIV',
  );

  // Default offering ID (contains both one-time and unlimited products)
  static const defaultOffering = 'default';

  // Product IDs - must match RevenueCat dashboard exactly
  // Both products are now consumables (credits tracked in database)
  static const oneEventConsumableProductId = 'disposable_camera_events_one_event';
  static const unlimitedParticipantsEventProductId = 'disposable_camera_one_event_unlimited_participants';
}
