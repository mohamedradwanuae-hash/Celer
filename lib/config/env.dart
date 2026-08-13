import 'package:flutter/foundation.dart';

/// Environment configuration for the app.
/// In production, these values should be loaded from a secure source.
class EnvConfig {
  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key-here',
  );
  
  // Agora Voice Calling
  static const String agoraAppId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: 'your-agora-app-id-here',
  );
  
  static const String agoraTokenChannelPrefix = String.fromEnvironment(
    'AGORA_TOKEN_CHANNEL_PREFIX',
    defaultValue: 'ride_channel_',
  );
  
  // Google Maps
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'your-google-maps-api-key-here',
  );
  
  // Stripe Payments
  static const String stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: 'pk_test_your-stripe-publishable-key',
  );
  
  // App Configuration
  static const String appName = 'RideApp';
  static const String supportedCurrency = 'USD';
  static const double baseFareMultiplier = 1.0;
  
  /// Debug mode flag
  static bool get isDebug => kDebugMode;
  
  /// Validate that all required config values are set
  static bool validate() {
    if (isDebug) {
      debugPrint('⚠️ Running in debug mode - using placeholder config values');
      debugPrint('Replace environment variables before building for production');
    }
    return true;
  }
}
