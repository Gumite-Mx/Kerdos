import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String nombre;
  final String email;
  final String? avatarUrl;
  final int monedas;
  final int rachaActual;
  final int rachaMaxima;
  final DateTime? ultimaFechaActividad;
  final DateTime fechaRegistro;

  UserEntity({
    required this.id,
    required this.nombre,
    required this.email,
    this.avatarUrl,
    this.monedas = 0,
    this.rachaActual = 0,
    this.rachaMaxima = 0,
    this.ultimaFechaActividad,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  UserEntity copyWith({
    String? id,
    String? nombre,
    String? email,
    String? avatarUrl,
    int? monedas,
    int? rachaActual,
    int? rachaMaxima,
    DateTime? ultimaFechaActividad,
    DateTime? fechaRegistro,
  }) {
    return UserEntity(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      monedas: monedas ?? this.monedas,
      rachaActual: rachaActual ?? this.rachaActual,
      rachaMaxima: rachaMaxima ?? this.rachaMaxima,
      ultimaFechaActividad: ultimaFechaActividad ?? this.ultimaFechaActividad,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nombre,
    email,
    avatarUrl,
    monedas,
    rachaActual,
    rachaMaxima,
    ultimaFechaActividad,
    fechaRegistro,
  ];
}
