import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';

class AuthRemoteDataSource {
  final SupabaseClient _supabase;

  AuthRemoteDataSource(this._supabase);

  Future<bool> signInWithGoogle() async {
    try {
      final launched = await _supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'com.kerdos.kerdos://login-callback',
      );
      return launched;
    } catch (e) {
      throw AuthFailure('Error al iniciar sesión: $e');
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<UserEntity?> getCurrentSession() async {
    final session = _supabase.auth.currentSession;
    final supabaseUser = _supabase.auth.currentUser;

    if (session == null || supabaseUser == null) return null;

    final metadata = supabaseUser.userMetadata;
    return UserEntity(
      id: supabaseUser.id,
      nombre:
          metadata?['full_name'] as String? ??
          metadata?['name'] as String? ??
          'Usuario',
      email: supabaseUser.email ?? '',
      avatarUrl: metadata?['avatar_url'] as String?,
    );
  }

  Stream<UserEntity?> get onAuthChange {
    return _supabase.auth.onAuthStateChange.map((event) {
      final supabaseUser = event.session?.user;
      if (supabaseUser == null) return null;

      final metadata = supabaseUser.userMetadata;
      return UserEntity(
        id: supabaseUser.id,
        nombre:
            metadata?['full_name'] as String? ??
            metadata?['name'] as String? ??
            'Usuario',
        email: supabaseUser.email ?? '',
        avatarUrl: metadata?['avatar_url'] as String?,
      );
    });
  }
}
