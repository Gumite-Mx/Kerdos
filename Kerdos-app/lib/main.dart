import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/app/app.dart';
import 'package:kerdos/app/router/app_router.dart';
import 'package:kerdos/core/services/notification_service.dart';
import 'package:kerdos/supabase/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await NotificationService().initialize();
  NotificationService().requestPermissions();
  runApp(ProviderScope(child: KerdosApp(router: routerProvider)));
}
