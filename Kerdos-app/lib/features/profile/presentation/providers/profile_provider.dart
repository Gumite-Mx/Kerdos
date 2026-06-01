import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:kerdos/features/profile/domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl();
});

enum ProfileStatus { idle, loading, updating, error }

class ProfileState {
  final ProfileStatus status;
  final String? errorMessage;

  const ProfileState({this.status = ProfileStatus.idle, this.errorMessage});

  ProfileState copyWith({ProfileStatus? status, String? errorMessage}) {
    return ProfileState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(const ProfileState());

  Future<bool> updateName(String nombre) async {
    state = state.copyWith(status: ProfileStatus.updating);
    try {
      await _repository.updateName(nombre);
      state = state.copyWith(status: ProfileStatus.idle);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: ProfileStatus.error,
        errorMessage: 'Error al actualizar nombre: $e',
      );
      return false;
    }
  }

  Future<String?> uploadAndUpdateAvatar(String filePath, String userId) async {
    state = state.copyWith(status: ProfileStatus.updating);
    try {
      final url = await _repository.uploadAvatar(filePath, userId);
      await _repository.updateAvatar(url);
      state = state.copyWith(status: ProfileStatus.idle);
      return url;
    } catch (e) {
      state = state.copyWith(
        status: ProfileStatus.error,
        errorMessage: 'Error al actualizar avatar: $e',
      );
      return null;
    }
  }

  Future<bool> requestDeletion() async {
    state = state.copyWith(status: ProfileStatus.loading);
    try {
      await _repository.requestAccountDeletion();
      state = state.copyWith(status: ProfileStatus.idle);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: ProfileStatus.error,
        errorMessage: 'Error al solicitar eliminación: $e',
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
      final repository = ref.watch(profileRepositoryProvider);
      return ProfileNotifier(repository);
    });
