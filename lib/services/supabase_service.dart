import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';

/// Supabase service for backend connectivity
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();
  
  late final SupabaseClient client;
  bool _isInitialized = false;
  
  /// Initialize Supabase client
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
    
    client = Supabase.instance.client;
    _isInitialized = true;
  }
  
  /// Check if user is authenticated
  bool get isAuthenticated => client.auth.currentUser != null;
  
  /// Get current user
  User? get currentUser => client.auth.currentUser;
  
  /// Get current session
  AuthSession? get currentSession => client.auth.currentSession;
  
  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }
  
  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  /// Sign in with phone and OTP
  Future<AuthResponse> signInWithPhone({
    required String phone,
    String? password,
  }) async {
    // For phone auth, we use OTP flow
    return await client.auth.signInWithOtp(
      phone: phone,
    );
  }
  
  /// Verify OTP for phone login
  Future<AuthResponse> verifyPhoneOTP({
    required String phone,
    required String token,
  }) async {
    return await client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
  }
  
  /// Sign out
  Future<void> signOut() async {
    await client.auth.signOut();
  }
  
  /// Reset password
  Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }
  
  /// Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    await client.auth.updateUser(
      UserAttributes(data: data),
    );
  }
  
  /// Listen to auth state changes
  Stream<AuthState> get onAuthStateChanges => client.auth.onAuthStateChange;
}
