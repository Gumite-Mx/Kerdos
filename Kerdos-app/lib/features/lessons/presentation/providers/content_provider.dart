import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/data/datasources/content_remote_datasource.dart';
import 'package:kerdos/features/lessons/data/repositories/content_repository_impl.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/logro.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:kerdos/features/lessons/domain/repositories/content_repository.dart';
import 'package:kerdos/supabase/supabase_client.dart';

final contentDataSourceProvider = Provider<ContentRemoteDataSource>((ref) {
  return ContentRemoteDataSource(supabase);
});

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  final dataSource = ref.watch(contentDataSourceProvider);
  return ContentRepositoryImpl(dataSource);
});

final leccionProvider = FutureProvider.family<Leccion, String>((ref, id) async {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.getLeccion(id);
});

final modulosProvider = FutureProvider<List<Modulo>>((ref) async {
  final repository = ref.watch(contentRepositoryProvider);
  return repository.getModulos();
});

final leccionesPorModuloProvider = FutureProvider.family<List<Leccion>, String>(
  (ref, moduloId) async {
    final repository = ref.watch(contentRepositoryProvider);
    return repository.getLecciones(moduloId);
  },
);

final modulosConLeccionesProvider =
    FutureProvider<List<(Modulo, List<Leccion>)>>((ref) async {
      final repository = ref.watch(contentRepositoryProvider);
      final modulos = await repository.getModulos();
      final result = <(Modulo, List<Leccion>)>[];
      for (final m in modulos) {
        final lecciones = await repository.getLecciones(m.id);
        result.add((m, lecciones));
      }
      return result;
    });

final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  final repository = ref.watch(contentRepositoryProvider);
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) {
    throw const ServerFailure('Usuario no autenticado');
  }
  return repository.getDashboardData(userId);
});

final logrosProvider = FutureProvider<List<Logro>>((ref) async {
  final repository = ref.watch(contentRepositoryProvider);
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) {
    throw const ServerFailure('Usuario no autenticado');
  }
  return repository.getLogros(userId);
});

final progresoProvider = FutureProvider<Map<String, bool>>((ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) return {};
  final dataSource = ref.watch(contentDataSourceProvider);
  final progreso = await dataSource.getProgreso(userId);
  return {
    for (final p in progreso)
      p['leccion_id'] as String: p['completada'] as bool,
  };
});
