import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/logro.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';

class ContentRemoteDataSource {
  final SupabaseClient _supabase;

  ContentRemoteDataSource(this._supabase);

  Future<List<Modulo>> getModulos() async {
    try {
      final response = await _supabase
          .from('modulos')
          .select('*')
          .order('orden');
      return response.map((json) => Modulo.fromJson(json)).toList();
    } catch (e) {
      throw ServerFailure('Error al cargar módulos: $e');
    }
  }

  Future<Leccion> getLeccion(String id) async {
    try {
      final response =
          await _supabase.from('lecciones').select('*').eq('id', id).single();
      return Leccion.fromJson(response);
    } catch (e) {
      throw ServerFailure('Error al cargar lección: $e');
    }
  }

  Future<List<Leccion>> getLecciones(String moduloId) async {
    try {
      final response = await _supabase
          .from('lecciones')
          .select('*')
          .eq('modulo_id', moduloId)
          .order('orden');
      return response.map((json) => Leccion.fromJson(json)).toList();
    } catch (e) {
      throw ServerFailure('Error al cargar lecciones: $e');
    }
  }

  Future<List<Leccion>> getAllLecciones() async {
    try {
      final response = await _supabase
          .from('lecciones')
          .select('*')
          .order('orden');
      return response.map((json) => Leccion.fromJson(json)).toList();
    } catch (e) {
      throw ServerFailure('Error al cargar lecciones: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getProgreso(String userId) async {
    try {
      final response = await _supabase
          .from('progreso_lecciones')
          .select('leccion_id, completada, mejor_puntaje')
          .eq('user_id', userId);
      return response;
    } catch (e) {
      throw ServerFailure('Error al cargar progreso: $e');
    }
  }

  Future<void> marcarCompletada(
    String userId,
    String leccionId, {
    int puntaje = 0,
  }) async {
    try {
      await _supabase.functions.invoke(
        'complete-lesson',
        body: {'leccionId': leccionId},
      );
    } catch (e) {
      throw ServerFailure('Error al guardar progreso: $e');
    }
  }

  Future<List<Logro>> getLogros(String userId) async {
    try {
      final logros = await _supabase.from('logros').select('*').order('orden');

      final desbloqueados = await _supabase
          .from('logros_usuario')
          .select('logro_id, desbloqueado_en')
          .eq('user_id', userId);

      final unlockedMap = {
        for (final d in desbloqueados)
          d['logro_id'] as String: d['desbloqueado_en'] as String?,
      };

      return logros.map((json) {
        final logroId = json['id'] as String;
        final unlockedAt = unlockedMap[logroId];
        return Logro.fromSupabase(
          json,
          unlocked: unlockedAt != null,
          desbloqueadoEn: unlockedAt,
        );
      }).toList();
    } catch (e) {
      throw ServerFailure('Error al cargar logros: $e');
    }
  }

  Future<DashboardData> getDashboardData(String userId) async {
    try {
      final perfil =
          await _supabase
              .from('perfiles')
              .select('nombre, racha_actual, monedas, ultima_fecha_actividad')
              .eq('id', userId)
              .single();

      final modulosData = await _supabase
          .from('modulos')
          .select('*, lecciones:lecciones(*)')
          .order('orden');

      final progreso = await _supabase
          .from('progreso_lecciones')
          .select('leccion_id, completada')
          .eq('user_id', userId);

      final completadasIds =
          progreso
              .where((p) => p['completada'] == true)
              .map((p) => p['leccion_id'] as String)
              .toSet();

      int totalLecciones = 0;
      int totalCompletadas = 0;
      final modulosProgreso = <ProgresoModulo>[];

      for (final m in modulosData) {
        final lecciones = m['lecciones'] as List;
        totalLecciones += lecciones.length;
        final completadasEnModulo =
            lecciones.where((l) => completadasIds.contains(l['id'])).length;
        totalCompletadas += completadasEnModulo;
        final progresoModulo =
            lecciones.isEmpty ? 0.0 : completadasEnModulo / lecciones.length;

        modulosProgreso.add(
          ProgresoModulo(
            titulo: m['titulo'] as String,
            progreso: progresoModulo,
            bloqueado: false,
          ),
        );
      }

      final progresoGeneral =
          totalLecciones == 0 ? 0.0 : totalCompletadas / totalLecciones;

      String sigLeccionId = '';
      String sigLeccionTitulo = '';
      String sigLeccionModulo = '';
      int sigLeccionDuracion = 0;

      for (final m in modulosData) {
        final lecciones = m['lecciones'] as List;
        for (final l in lecciones) {
          if (!completadasIds.contains(l['id'])) {
            sigLeccionId = l['id'] as String;
            sigLeccionTitulo = l['titulo'] as String;
            sigLeccionDuracion = (l['duracion_seg'] as int? ?? 0) ~/ 60;
            sigLeccionModulo = m['titulo'] as String;
            break;
          }
        }
        if (sigLeccionTitulo.isNotEmpty) break;
      }

      final fechaStr = perfil['ultima_fecha_actividad'] as String?;

      return DashboardData(
        nombre: perfil['nombre'] as String? ?? 'Usuario',
        rachaActual: perfil['racha_actual'] as int? ?? 0,
        monedas: perfil['monedas'] as int? ?? 0,
        ultimaFechaActividad:
            fechaStr != null ? DateTime.tryParse(fechaStr) : null,
        progresoGeneral: progresoGeneral,
        leccionesCompletadas: totalCompletadas,
        totalLecciones: totalLecciones,
        siguienteLeccionId: sigLeccionId,
        siguienteLeccionTitulo: sigLeccionTitulo,
        siguienteLeccionModulo: sigLeccionModulo,
        siguienteLeccionDuracion: sigLeccionDuracion,
        modulos: modulosProgreso,
      );
    } catch (e) {
      throw ServerFailure('Error al cargar dashboard: $e');
    }
  }
}
