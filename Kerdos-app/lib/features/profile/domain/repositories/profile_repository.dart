import 'package:kerdos/features/auth/domain/entities/user.dart';

abstract class ProfileRepository {
  Future<UserEntity> updateName(String nombre);
  Future<String> uploadAvatar(String filePath, String userId);
  Future<UserEntity> updateAvatar(String avatarUrl);
  Future<void> requestAccountDeletion();
  Future<Map<String, dynamic>?> checkDeletionStatus();
}
