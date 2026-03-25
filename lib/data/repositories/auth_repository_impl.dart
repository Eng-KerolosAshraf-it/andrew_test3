import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../core/services/supabase_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseService _supabaseService;

  AuthRepositoryImpl(this._supabaseService);

  @override
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _supabaseService.signIn(
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) {
    return _supabaseService.signUp(
      email: email,
      password: password,
      fullName: fullName,
    );
  }

  @override
  Future<void> signOut() {
    // تأكد إن في SupabaseService اسمها signOut مش logout
    return _supabaseService.signOut();
  }

  @override
  User? get currentUser {
    return _supabaseService.currentUser;
  }
}