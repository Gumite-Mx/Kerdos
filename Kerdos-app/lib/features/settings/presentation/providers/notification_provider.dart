import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/core/services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final notificationPermissionProvider =
    StateNotifierProvider<NotificationPermissionNotifier, bool>((ref) {
      final service = ref.watch(notificationServiceProvider);
      return NotificationPermissionNotifier(service);
    });

class NotificationPermissionNotifier extends StateNotifier<bool> {
  final NotificationService _service;

  NotificationPermissionNotifier(this._service) : super(false) {
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final enabled = await _service.areNotificationsEnabled();
    if (mounted) state = enabled;
  }

  Future<bool> requestPermission() async {
    final granted = await _service.requestPermissions();
    if (mounted) state = granted;
    return granted;
  }
}
