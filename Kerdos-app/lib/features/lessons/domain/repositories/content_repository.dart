import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/logro.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';

abstract class ContentRepository {
  Future<List<Modulo>> getModulos();

  Future<Leccion> getLeccion(String id);

  Future<List<Leccion>> getLecciones(String moduloId);

  Future<List<Leccion>> getAllLecciones();

  Future<List<Logro>> getLogros(String userId);

  Future<DashboardData> getDashboardData(String userId);

  Future<void> marcarLeccionCompletada(
    String userId,
    String leccionId, {
    int puntaje = 0,
  });
}
