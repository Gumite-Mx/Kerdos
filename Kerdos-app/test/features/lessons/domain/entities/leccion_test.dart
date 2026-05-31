import 'package:flutter_test/flutter_test.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';

void main() {
  group('Leccion', () {
    test('fromJson creates entity correctly', () {
      final json = {
        'id': 'lec-1',
        'modulo_id': 'mod-1',
        'titulo': 'Introducción',
        'orden': 1,
        'duracion_seg': 300,
        'contenido_json': {'texto': 'Hola'},
        'audio_url': 'https://audio.com/1.mp3',
        'imagen_portada_url': 'https://img.com/1.jpg',
      };

      final leccion = Leccion.fromJson(json);

      expect(leccion.id, 'lec-1');
      expect(leccion.moduloId, 'mod-1');
      expect(leccion.titulo, 'Introducción');
      expect(leccion.orden, 1);
      expect(leccion.duracionSeg, 300);
      expect(leccion.contenidoJson, {'texto': 'Hola'});
      expect(leccion.audioUrl, 'https://audio.com/1.mp3');
      expect(leccion.imagenPortadaUrl, 'https://img.com/1.jpg');
    });

    test('fromJson uses defaults for missing fields', () {
      final json = {
        'id': 'lec-1',
        'modulo_id': 'mod-1',
        'titulo': 'Test',
        'orden': 1,
      };

      final leccion = Leccion.fromJson(json);

      expect(leccion.duracionSeg, 0);
      expect(leccion.contenidoJson, {});
      expect(leccion.audioUrl, isNull);
      expect(leccion.imagenPortadaUrl, isNull);
    });

    test('equatable works correctly', () {
      final leccion1 = Leccion(
        id: 'lec-1',
        moduloId: 'mod-1',
        titulo: 'Test',
        orden: 1,
      );

      final leccion2 = Leccion(
        id: 'lec-1',
        moduloId: 'mod-1',
        titulo: 'Test',
        orden: 1,
      );

      final leccion3 = Leccion(
        id: 'lec-2',
        moduloId: 'mod-1',
        titulo: 'Test',
        orden: 2,
      );

      expect(leccion1, equals(leccion2));
      expect(leccion1, isNot(equals(leccion3)));
      expect(leccion1.hashCode, equals(leccion2.hashCode));
    });

    test('fromJson handles non-map contenido_json gracefully', () {
      final json = {
        'id': 'lec-1',
        'modulo_id': 'mod-1',
        'titulo': 'Test',
        'orden': 1,
        'contenido_json': 'string-instead-of-map',
      };

      final leccion = Leccion.fromJson(json);
      expect(leccion.contenidoJson, {});
    });
  });

  group('Modulo', () {
    test('fromJson creates entity correctly', () {
      final json = {
        'id': 'mod-1',
        'titulo': 'Módulo 1',
        'descripcion': 'Descripción',
        'orden': 1,
        'imagen_url': 'https://img.com/mod.jpg',
        'lecciones': ['lec-1', 'lec-2'],
        'fecha_creacion': '2024-01-01T00:00:00.000Z',
      };

      final modulo = Modulo.fromJson(json);

      expect(modulo.id, 'mod-1');
      expect(modulo.titulo, 'Módulo 1');
      expect(modulo.descripcion, 'Descripción');
      expect(modulo.orden, 1);
      expect(modulo.imagenUrl, 'https://img.com/mod.jpg');
      expect(modulo.lecciones, ['lec-1', 'lec-2']);
    });

    test('equatable works correctly', () {
      final modulo1 = Modulo(
        id: 'mod-1',
        titulo: 'M1',
        descripcion: 'D1',
        orden: 1,
        lecciones: const ['lec-1'],
      );

      final modulo2 = Modulo(
        id: 'mod-1',
        titulo: 'M1',
        descripcion: 'D1',
        orden: 1,
        lecciones: const ['lec-1'],
      );

      expect(modulo1, equals(modulo2));
      expect(modulo1.hashCode, equals(modulo2.hashCode));
    });
  });
}
