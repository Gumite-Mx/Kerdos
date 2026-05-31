import 'package:equatable/equatable.dart';

class Modulo extends Equatable {
  final String id;
  final String titulo;
  final String descripcion;
  final int orden;
  final String? iconoUrl;
  final String colorHex;

  const Modulo({
    required this.id,
    required this.titulo,
    this.descripcion = '',
    required this.orden,
    this.iconoUrl,
    this.colorHex = '#4CAF50',
  });

  factory Modulo.fromJson(Map<String, dynamic> json) {
    return Modulo(
      id: json['id'] as String,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String? ?? '',
      orden: json['orden'] as int,
      iconoUrl: json['icono_url'] as String?,
      colorHex: json['color_hex'] as String? ?? '#4CAF50',
    );
  }

  @override
  List<Object?> get props => [
    id,
    titulo,
    descripcion,
    orden,
    iconoUrl,
    colorHex,
  ];
}
