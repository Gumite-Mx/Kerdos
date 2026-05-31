import 'package:flutter_test/flutter_test.dart';
import 'package:kerdos/features/home/domain/entities/dashboard_data.dart';
import 'package:kerdos/features/lessons/data/datasources/content_remote_datasource.dart';
import 'package:kerdos/features/lessons/data/repositories/content_repository_impl.dart';
import 'package:kerdos/features/lessons/domain/entities/leccion.dart';
import 'package:kerdos/features/lessons/domain/entities/modulo.dart';
import 'package:mocktail/mocktail.dart';

class MockDataSource extends Mock implements ContentRemoteDataSource {}

void main() {
  late MockDataSource mockDataSource;
  late ContentRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockDataSource();
    repository = ContentRepositoryImpl(mockDataSource);
  });

  group('ContentRepositoryImpl', () {
    test('getModulos delegates to datasource', () async {
      final modulos = [
        Modulo(id: 'mod-1', titulo: 'M1', descripcion: 'D1', orden: 1),
      ];

      when(() => mockDataSource.getModulos()).thenAnswer((_) async => modulos);

      final result = await repository.getModulos();

      expect(result, equals(modulos));
      verify(() => mockDataSource.getModulos()).called(1);
    });

    test('getLeccion delegates to datasource', () async {
      final leccion = Leccion(
        id: 'lec-1',
        moduloId: 'mod-1',
        titulo: 'Test',
        orden: 1,
      );

      when(() => mockDataSource.getLeccion('lec-1'))
          .thenAnswer((_) async => leccion);

      final result = await repository.getLeccion('lec-1');

      expect(result, equals(leccion));
      verify(() => mockDataSource.getLeccion('lec-1')).called(1);
    });

    test('getLecciones delegates to datasource', () async {
      final lecciones = [
        Leccion(id: 'lec-1', moduloId: 'mod-1', titulo: 'L1', orden: 1),
        Leccion(id: 'lec-2', moduloId: 'mod-1', titulo: 'L2', orden: 2),
      ];

      when(() => mockDataSource.getLecciones('mod-1'))
          .thenAnswer((_) async => lecciones);

      final result = await repository.getLecciones('mod-1');

      expect(result, equals(lecciones));
      verify(() => mockDataSource.getLecciones('mod-1')).called(1);
    });

    test('getAllLecciones delegates to datasource', () async {
      final lecciones = [
        Leccion(id: 'lec-1', moduloId: 'mod-1', titulo: 'L1', orden: 1),
      ];

      when(() => mockDataSource.getAllLecciones())
          .thenAnswer((_) async => lecciones);

      final result = await repository.getAllLecciones();

      expect(result, equals(lecciones));
      verify(() => mockDataSource.getAllLecciones()).called(1);
    });

    test('getDashboardData delegates to datasource', () async {
      final data = DashboardData(nombre: 'Test');

      when(() => mockDataSource.getDashboardData('user-1'))
          .thenAnswer((_) async => data);

      final result = await repository.getDashboardData('user-1');

      expect(result, equals(data));
      verify(() => mockDataSource.getDashboardData('user-1')).called(1);
    });

    test('marcarLeccionCompletada delegates to datasource', () async {
      when(
        () => mockDataSource.marcarCompletada('user-1', 'lec-1', puntaje: 100),
      ).thenAnswer((_) async => {});

      await repository.marcarLeccionCompletada('user-1', 'lec-1', puntaje: 100);

      verify(
        () => mockDataSource.marcarCompletada('user-1', 'lec-1', puntaje: 100),
      ).called(1);
    });

    test('marcarLeccionCompletada uses default puntaje', () async {
      when(
        () => mockDataSource.marcarCompletada('user-1', 'lec-1', puntaje: 0),
      ).thenAnswer((_) async => {});

      await repository.marcarLeccionCompletada('user-1', 'lec-1');

      verify(
        () => mockDataSource.marcarCompletada('user-1', 'lec-1', puntaje: 0),
      ).called(1);
    });
  });
}
