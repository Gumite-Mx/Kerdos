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

    Map<String, dynamic>? perfilData;
    try {
      perfilData =
          await _supabase
              .from('perfiles')
              .select(
                'nombre, avatar_url, monedas, racha_actual, racha_maxima, ultima_fecha_actividad, fecha_registro',
              )
              .eq('id', supabaseUser.id)
              .single();
    } catch (_) {}

    return UserEntity(
      id: supabaseUser.id,
      nombre:
          perfilData?['nombre'] as String? ??
          metadata?['full_name'] as String? ??
          metadata?['name'] as String? ??
          'Usuario',
      email: supabaseUser.email ?? '',
      avatarUrl:
          perfilData?['avatar_url'] as String? ??
          metadata?['avatar_url'] as String?,
      monedas: perfilData?['monedas'] as int? ?? 0,
      rachaActual: perfilData?['racha_actual'] as int? ?? 0,
      rachaMaxima: perfilData?['racha_maxima'] as int? ?? 0,
      ultimaFechaActividad:
          perfilData?['ultima_fecha_actividad'] != null
              ? DateTime.tryParse(
                perfilData!['ultima_fecha_actividad'] as String,
              )
              : null,
      fechaRegistro:
          perfilData?['fecha_registro'] != null
              ? DateTime.tryParse(perfilData!['fecha_registro'] as String) ??
                  DateTime.now()
              : DateTime.now(),
    );
  }

  Stream<UserEntity?> get onAuthChange {
    return _supabase.auth.onAuthStateChange.asyncMap((event) async {
      final supabaseUser = event.session?.user;
      if (supabaseUser == null) return null;

      final metadata = supabaseUser.userMetadata;

      Map<String, dynamic>? perfilData;
      try {
        perfilData =
            await _supabase
                .from('perfiles')
                .select(
                  'nombre, avatar_url, monedas, racha_actual, racha_maxima, ultima_fecha_actividad, fecha_registro',
                )
                .eq('id', supabaseUser.id)
                .single();
      } catch (_) {}

      return UserEntity(
        id: supabaseUser.id,
        nombre:
            perfilData?['nombre'] as String? ??
            metadata?['full_name'] as String? ??
            metadata?['name'] as String? ??
            'Usuario',
        email: supabaseUser.email ?? '',
        avatarUrl:
            perfilData?['avatar_url'] as String? ??
            metadata?['avatar_url'] as String?,
        monedas: perfilData?['monedas'] as int? ?? 0,
        rachaActual: perfilData?['racha_actual'] as int? ?? 0,
        rachaMaxima: perfilData?['racha_maxima'] as int? ?? 0,
        ultimaFechaActividad:
            perfilData?['ultima_fecha_actividad'] != null
                ? DateTime.tryParse(
                  perfilData!['ultima_fecha_actividad'] as String,
                )
                : null,
        fechaRegistro:
            perfilData?['fecha_registro'] != null
                ? DateTime.tryParse(perfilData!['fecha_registro'] as String) ??
                    DateTime.now()
                : DateTime.now(),
      );
    });
  }
}
