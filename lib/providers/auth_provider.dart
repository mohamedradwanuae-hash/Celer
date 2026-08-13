import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Authentication state notifier
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final SupabaseService _supabase;
  final UserService _userService;
  
  AuthNotifier(this._supabase, this._userService) : super(const AsyncValue.data(null)) {
    _init();
  }
  
  Future<void> _init() async {
    await _supabase.initialize();
    
    // Listen to auth state changes
    _supabase.onAuthStateChanges.listen((authState) async {
      if (authState.session != null) {
        await loadCurrentUser();
      } else {
        state = const AsyncValue.data(null);
      }
    });
    
    // Check if already logged in
    if (_supabase.isAuthenticated) {
      await loadCurrentUser();
    }
  }
  
  /// Load current user profile
  Future<void> loadCurrentUser() async {
    state = const AsyncValue.loading();
    try {
      final user = await _userService.getCurrentUserProfile();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
  
  /// Sign up with email
  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final response = await _supabase.signUpWithEmail(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role.name,
        },
      );
      
      if (response.user != null) {
        await _userService.createUserProfile(
          fullName: fullName,
          role: role,
        );
        await loadCurrentUser();
        return true;
      }
      return false;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
  
  /// Sign in with email
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        await loadCurrentUser();
        return true;
      }
      return false;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    await _supabase.signOut();
    state = const AsyncValue.data(null);
  }
  
  /// Switch user role (rider/driver mode)
  Future<void> switchRole(UserRole newRole) async {
    final currentUser = state.value;
    if (currentUser == null) return;
    
    try {
      await _userService.updateUserProfile(role: newRole);
      await loadCurrentUser();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  final supabase = ref.read(supabaseServiceProvider);
  final userService = ref.read(userServiceProvider);
  return AuthNotifier(supabase, userService);
});
