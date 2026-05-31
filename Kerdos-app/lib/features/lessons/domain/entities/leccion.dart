import 'package:equatable/equatable.dart';

class Leccion extends Equatable {
  final String id;
  final String moduloId;
  final String titulo;
  final int orden;
  final int duracionSeg;
  final Map<String, dynamic> contenidoJson;
  final String? audioUrl;
  final String? imagenPortadaUrl;

  const Leccion({
    required this.id,
    required this.moduloId,
    required this.titulo,
    required this.orden,
    this.duracionSeg = 0,
    this.contenidoJson = const {},
    this.audioUrl,
    this.imagenPortadaUrl,
  });

  factory Leccion.fromJson(Map<String, dynamic> json) {
    return Leccion(
      id: json['id'] as String,
      moduloId: json['modulo_id'] as String,
      titulo: json['titulo'] as String,
      orden: json['orden'] as int,
      duracionSeg: json['duracion_seg'] as int? ?? 0,
      contenidoJson:
          json['contenido_json'] is Map<String, dynamic>
              ? json['contenido_json'] as Map<String, dynamic>
              : {},
      audioUrl: json['audio_url'] as String?,
      imagenPortadaUrl: json['imagen_portada_url'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    moduloId,
    titulo,
    orden,
    duracionSeg,
    contenidoJson,
    audioUrl,
    imagenPortadaUrl,
  ];
}
