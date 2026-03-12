class AppConfig {
  AppConfig._();

  // --- API ---
  static const String baseUrl = 'http://localhost:3000/api';

  // --- Google ---
  // Maps SDK for iOS, Places API, Distance Matrix API
  static const String googleApiKey = 'AIzaSyB1pmJpVjfPkG-mTf7dNFnZSD1yDvlug2s';

  // --- Stripe --- (not yet integrated)
  static const String stripePublishableKey = '';

  // --- App ---
  static const String appName = 'Airport Taxi Hub';
  static const String supportEmail = 'support@airporttaxihub.com';
  static const String supportPhone = '+44 20 1234 5678';

  // Currency
  static const String currencySymbol = '£';
  static const String currencyCode = 'GBP';
}
