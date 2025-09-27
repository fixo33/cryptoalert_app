import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

// TODO: Ajustar imports reales del proyecto
import 'package:crypto_alert/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:crypto_alert/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';
import 'package:crypto_alert/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';

// Generated mocks will be placed next to this file when running build_runner
@GenerateMocks([GetAnalysisHistoryUseCase, DeleteAnalysisUseCase])
void main() {
  // TODO: Regenerar mocks y completar setup según la estructura real del proyecto

  group('AnalysisHistoryBloc', () {
    // late MockGetAnalysisHistoryUseCase mockGetHistory;
    // late MockDeleteAnalysisUseCase mockDelete;
    // late AnalysisHistoryBloc bloc;

    setUp(() {
      // mockGetHistory = MockGetAnalysisHistoryUseCase();
      // mockDelete = MockDeleteAnalysisUseCase();
      // bloc = AnalysisHistoryBloc(getHistoryUseCase: mockGetHistory, deleteAnalysisUseCase: mockDelete);
    });

    test('initial state is HistoryLoading or HistoryEmpty (adapt to impl)', () {
      // expect(bloc.state, isA<HistoryLoading>());
    });

    test('loads history successfully (happy path)', () async {
      // Arrange: mockGetHistory to return a Page/List of ChartAnalysis
      // Act: add LoadHistory event
      // Assert: expect sequence [HistoryLoading, HistoryLoaded]
    });

    test('handles delete with optimistic update and rollback on failure', () async {
      // Arrange: prepare initial loaded state with items
      // When delete usecase throws/returns failure, ensure bloc emits rollback state
    });

    test('handles network timeout or error state', () async {
      // Arrange: mock getHistory to throw
      // Assert: bloc emits HistoryError with message
    });
  });
}
// Copiado desde el test fuera del paquete y adaptado al package name 'tradevigil'.
import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';

import 'analysis_history_bloc_test.mocks.dart';

@GenerateMocks([GetAnalysisHistoryUseCase, DeleteAnalysisUseCase])
void main() {
  late AnalysisHistoryBloc bloc;
  late MockGetAnalysisHistoryUseCase mockGetHistoryUseCase;
  late MockDeleteAnalysisUseCase mockDeleteUseCase;

  setUp(() {
    mockGetHistoryUseCase = MockGetAnalysisHistoryUseCase();
    mockDeleteUseCase = MockDeleteAnalysisUseCase();

    bloc = AnalysisHistoryBloc(
      getHistoryUseCase: mockGetHistoryUseCase,
      deleteAnalysisUseCase: mockDeleteUseCase,
    );
  });

  final testAnalysis1 = ChartAnalysis(
    id: '1',
    userId: 'user123',
    title: 'Test Analysis 1',
    imageUrls: const ['url1', 'url2'],
    analysisType: ChartAnalysisType.technical,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    isFavorite: false,
  );

  final testAnalysis2 = ChartAnalysis(
    id: '2',
    userId: 'user123',
    title: 'Test Analysis 2',
    imageUrls: const ['url3', 'url4'],
    analysisType: ChartAnalysisType.wyckoff,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
    isFavorite: true,
  );

  final testAnalysisList = [testAnalysis1, testAnalysis2];

  group('AnalysisHistoryBloc', () {
    test('initial state is AnalysisHistoryInitial', () {
      expect(bloc.state, equals(const AnalysisHistoryInitial()));
    });

    group('LoadAnalysisHistoryEvent', () {
      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'emits [AnalysisHistoryLoading, AnalysisHistoryLoaded] when load succeeds',
        build: () {
          when(mockGetHistoryUseCase(any))
              .thenAnswer((_) async => Right(testAnalysisList));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadAnalysisHistoryEvent()),
        expect: () => [
          const AnalysisHistoryLoading(),
          AnalysisHistoryLoaded(
            analyses: testAnalysisList,
            hasReachedMax: false,
            currentPage: 1,
          ),
        ],
      );

      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'emits [AnalysisHistoryLoading, AnalysisHistoryError] when load fails',
        build: () {
          when(mockGetHistoryUseCase(any)).thenAnswer(
              (_) async => const Left(ServerFailure('Network error', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadAnalysisHistoryEvent()),
        expect: () => [
          const AnalysisHistoryLoading(),
          const AnalysisHistoryError('Network error'),
        ],
      );

      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'sets hasReachedMax to true when returned list is smaller than limit',
        build: () {
          when(mockGetHistoryUseCase(any)).thenAnswer(
              (_) async => Right([testAnalysis1])); // Only 1 item, limit is 20
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadAnalysisHistoryEvent()),
        expect: () => [
          const AnalysisHistoryLoading(),
          AnalysisHistoryLoaded(
            analyses: [testAnalysis1],
            hasReachedMax: true,
            currentPage: 1,
          ),
        ],
      );

      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'appends to existing list when loading page 2',
        seed: () => AnalysisHistoryLoaded(
          analyses: [testAnalysis1],
          hasReachedMax: false,
          currentPage: 1,
        ),
        build: () {
          when(mockGetHistoryUseCase(any))
              .thenAnswer((_) async => Right([testAnalysis2]));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadAnalysisHistoryEvent(page: 2)),
        expect: () => [
          AnalysisHistoryLoaded(
            analyses: [testAnalysis1, testAnalysis2],
            hasReachedMax: true,
            currentPage: 2,
          ),
        ],
      );
    });

    group('RefreshAnalysisHistoryEvent', () {
      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'emits AnalysisHistoryRefreshing then triggers new load',
        seed: () => AnalysisHistoryLoaded(
          analyses: testAnalysisList,
          hasReachedMax: false,
          currentPage: 1,
        ),
        build: () {
          when(mockGetHistoryUseCase(any))
              .thenAnswer((_) async => Right(testAnalysisList));
          return bloc;
        },
        act: (bloc) => bloc.add(const RefreshAnalysisHistoryEvent()),
        expect: () => [
          AnalysisHistoryRefreshing(testAnalysisList),
          const AnalysisHistoryLoading(),
          AnalysisHistoryLoaded(
            analyses: testAnalysisList,
            hasReachedMax: false,
            currentPage: 1,
          ),
        ],
      );
    });

    group('DeleteAnalysisEvent', () {
      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'emits updated list and success state when delete succeeds',
        seed: () => AnalysisHistoryLoaded(
          analyses: testAnalysisList,
          hasReachedMax: false,
          currentPage: 1,
        ),
        build: () {
          when(mockDeleteUseCase(any))
              .thenAnswer((_) async => const Right(null));
          return bloc;
        },
        act: (bloc) => bloc.add(const DeleteAnalysisEvent('1')),
        expect: () => [
          AnalysisHistoryLoaded(
            analyses: [testAnalysis2], // testAnalysis1 removed
            hasReachedMax: false,
            currentPage: 1,
          ),
          const AnalysisDeletedSuccess('1'),
        ],
      );

      blocTest<AnalysisHistoryBloc, AnalysisHistoryState>(
        'emits error when delete fails',
        seed: () => AnalysisHistoryLoaded(
          analyses: testAnalysisList,
          hasReachedMax: false,
          currentPage: 1,
        ),
        build: () {
          when(mockDeleteUseCase(any)).thenAnswer(
              (_) async => const Left(ServerFailure('Delete failed', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const DeleteAnalysisEvent('1')),
        expect: () => [
          const AnalysisHistoryError('Delete failed'),
        ],
      );
    });
  });
}
