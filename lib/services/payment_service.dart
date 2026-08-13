import 'package:flutter_stripe/flutter_stripe.dart';
import '../config/env.dart';

/// Payment service for handling card payments via Stripe
class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();
  
  bool _isInitialized = false;
  
  /// Initialize Stripe
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      Stripe.publishableKey = EnvConfig.stripePublishableKey;
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize Stripe: $e');
    }
  }
  
  /// Add a payment method (card)
  Future<String> addPaymentMethod() async {
    if (!_isInitialized) await initialize();
    
    try {
      // In production, you would need to create a PaymentIntent on the server
      // and get the client secret. This is a simplified version.
      
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );
      
      return paymentMethod.id;
    } catch (e) {
      throw Exception('Failed to add payment method: $e');
    }
  }
  
  /// Process a payment
  Future<bool> processPayment({
    required double amount,
    required String currency,
    required String customerId,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      // In production, this should be done server-side with Edge Functions
      // This is a client-side placeholder
      
      // Create payment intent parameters
      final paymentIntentParams = PaymentIntentParams(
        amount: (amount * 100).toInt(), // Convert to cents
        currency: currency.toLowerCase(),
        paymentMethodTypes: ['card'],
      );
      
      // In real implementation, call your backend to create PaymentIntent
      // and get the client secret
      final clientSecret = await _createPaymentIntentOnServer(
        amount: amount,
        currency: currency,
        customerId: customerId,
      );
      
      // Confirm payment
      final result = await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: const PaymentMethodData(),
      );
      
      return result != null;
    } catch (e) {
      throw Exception('Failed to process payment: $e');
    }
  }
  
  /// Create payment intent on server (placeholder - implement with Edge Function)
  Future<String> _createPaymentIntentOnServer({
    required double amount,
    required String currency,
    required String customerId,
  }) async {
    // In production, call your Supabase Edge Function here
    // Example:
    // final response = await http.post(
    //   Uri.parse('${EnvConfig.supabaseUrl}/functions/v1/create-payment-intent'),
    //   headers: {
    //     'Content-Type': 'application/json',
    //     'Authorization': 'Bearer ${EnvConfig.supabaseAnonKey}',
    //   },
    //   body: jsonEncode({
    //     'amount': amount,
    //     'currency': currency,
    //     'customer_id': customerId,
    //   }),
    // );
    // final data = jsonDecode(response.body);
    // return data['client_secret'];
    
    // Placeholder for development
    await Future.delayed(const Duration(seconds: 1));
    return 'pi_test_client_secret';
  }
  
  /// Save card for future use
  Future<void> saveCard(String paymentMethodId) async {
    // In production, save the payment method ID to the user's profile in Supabase
    print('Saving payment method: $paymentMethodId');
  }
  
  /// Get saved payment methods
  Future<List<String>> getSavedPaymentMethods() async {
    // In production, fetch from Supabase user profile
    return [];
  }
  
  /// Remove a saved payment method
  Future<void> removePaymentMethod(String paymentMethodId) async {
    // In production, remove from Supabase
    print('Removing payment method: $paymentMethodId');
  }
  
  /// Refund a payment
  Future<bool> refundPayment(String paymentIntentId) async {
    try {
      // In production, call your backend to process refund
      return true;
    } catch (e) {
      throw Exception('Failed to refund payment: $e');
    }
  }
}
