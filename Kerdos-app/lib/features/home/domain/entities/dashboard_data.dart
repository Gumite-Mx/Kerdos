import 'package:equatable/equatable.dart';

class DashboardData extends Equatable {
  final String nombre;
  final int rachaActual;
  final int monedas;
  final double progresoGeneral;
  final int leccionesCompletadas;
  final int totalLecciones;
  final String siguienteLeccionId;
  final String siguienteLeccionTitulo;
  final String siguienteLeccionModulo;
  final int siguienteLeccionDuracion;
  final DateTime? ultimaFechaActividad;
  final List<ProgresoModulo> modulos;

  const DashboardData({
    required this.nombre,
    this.rachaActual = 0,
    this.monedas = 0,
    this.progresoGeneral = 0.0,
    this.leccionesCompletadas = 0,
    this.totalLecciones = 0,
    this.siguienteLeccionId = '',
    this.siguienteLeccionTitulo = '',
    this.siguienteLeccionModulo = '',
    this.siguienteLeccionDuracion = 0,
    this.ultimaFechaActividad,
    this.modulos = const [],
  });

  @override
  List<Object?> get props => [
    nombre,
    rachaActual,
    monedas,
    progresoGeneral,
    leccionesCompletadas,
    totalLecciones,
    siguienteLeccionId,
    siguienteLeccionTitulo,
    siguienteLeccionModulo,
    siguienteLeccionDuracion,
    ultimaFechaActividad,
    modulos,
  ];
}

class ProgresoModulo extends Equatable {
  final String titulo;
  final double progreso;
  final bool bloqueado;

  const ProgresoModulo({
    required this.titulo,
    this.progreso = 0.0,
    this.bloqueado = false,
  });

  @override
  List<Object?> get props => [titulo, progreso, bloqueado];
}
