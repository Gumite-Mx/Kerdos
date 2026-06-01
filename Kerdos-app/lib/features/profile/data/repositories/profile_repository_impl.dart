import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/profile/domain/repositories/profile_repository.dart';
import 'package:kerdos/supabase/supabase_client.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepositoryImpl() : _supabase = supabase;

  @override
  Future<UserEntity> updateName(String nombre) async {
    await _supabase.rpc('actualizar_perfil', params: {'p_nombre': nombre});
    final user = _supabase.auth.currentUser;
    return UserEntity(
      id: user!.id,
      nombre: nombre,
      email: user.email ?? '',
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
    );
  }

  @override
  Future<String> uploadAvatar(String filePath, String userId) async {
    final file = File(filePath);
    final ext = filePath.split('.').last;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final storagePath = '$userId/$fileName';

    await _supabase.storage
        .from('avatars')
        .upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    return _supabase.storage.from('avatars').getPublicUrl(storagePath);
  }

  @override
  Future<UserEntity> updateAvatar(String avatarUrl) async {
    await _supabase.rpc(
      'actualizar_perfil',
      params: {'p_avatar_url': avatarUrl},
    );
    final user = _supabase.auth.currentUser;
    return UserEntity(
      id: user!.id,
      nombre: user.userMetadata?['full_name'] as String? ?? 'Usuario',
      email: user.email ?? '',
      avatarUrl: avatarUrl,
    );
  }

  @override
  Future<void> requestAccountDeletion() async {
    await _supabase.rpc('solicitar_eliminacion_cuenta');
  }

  @override
  Future<Map<String, dynamic>?> checkDeletionStatus() async {
    try {
      final result = await _supabase.rpc('eliminacion_pendiente');
      return result as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
