import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/data/datasources/content_remote_datasource.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/logro.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:kerdos/features/lessons/domain/repositories/content_repository.dart';

class ContentRepositoryImpl implements ContentRepository {
  final ContentRemoteDataSource _remoteDataSource;

  ContentRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Modulo>> getModulos() {
    return _remoteDataSource.getModulos();
  }

  @override
  Future<Leccion> getLeccion(String id) {
    return _remoteDataSource.getLeccion(id);
  }

  @override
  Future<List<Leccion>> getLecciones(String moduloId) {
    return _remoteDataSource.getLecciones(moduloId);
  }

  @override
  Future<List<Leccion>> getAllLecciones() {
    return _remoteDataSource.getAllLecciones();
  }

  @override
  Future<List<Logro>> getLogros(String userId) {
    return _remoteDataSource.getLogros(userId);
  }

  @override
  Future<DashboardData> getDashboardData(String userId) {
    return _remoteDataSource.getDashboardData(userId);
  }

  @override
  Future<void> marcarLeccionCompletada(
    String userId,
    String leccionId, {
    int puntaje = 0,
  }) {
    return _remoteDataSource.marcarCompletada(
      userId,
      leccionId,
      puntaje: puntaje,
    );
  }
}
