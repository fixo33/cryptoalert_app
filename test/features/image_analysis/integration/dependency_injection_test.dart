import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/chart_analysis_impl_api.dart';
import 'package:tradevigil/features/image_analysis/data/repositories/chart_analysis_repository_impl.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/quota_bloc/quota_bloc.dart';
import 'package:tradevigil/features/image_analysis/image_analysis_injections.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';

class MockDioClient extends Mock implements DioClient {}
class MockAdInterstitialManager extends Mock implements AdInterstitialManager {}
class MockTokenRepository extends Mock implements TokenRepository {}

void main() {
  late GetIt sl;

  setUp(() {
    sl = GetIt.instance;
    sl.reset(); // Clear all registrations

    // Register minimal required dependencies for image analysis module
    SharedPreferences.setMockInitialValues({});
    sl.registerSingleton<DioClient>(MockDioClient());
    sl.registerSingleton<AdInterstitialManager>(MockAdInterstitialManager());
  });

  tearDown(() {
    sl.reset();
  });

  group('Image Analysis Dependency Injection', () {
    test('should register all dependencies correctly', () {
      // act
      initImageAnalysisInjections();

      // assert - Data Sources
      expect(sl.isRegistered<AbstractChartAnalysisApi>(), true);
      expect(sl.get<AbstractChartAnalysisApi>(), isA<ChartAnalysisImplApi>());

      // assert - Repositories
      expect(sl.isRegistered<AbstractChartAnalysisRepository>(), true);
      expect(sl.get<AbstractChartAnalysisRepository>(), isA<ChartAnalysisRepositoryImpl>());

      // assert - Use Cases
      expect(sl.isRegistered<CreateChartAnalysisUseCase>(), true);
      expect(sl.isRegistered<GetAnalysisHistoryUseCase>(), true);
      expect(sl.isRegistered<GetAnalysisQuotaUseCase>(), true);
      expect(sl.isRegistered<DeleteAnalysisUseCase>(), true);

      // assert - BLoCs
      expect(sl.isRegistered<ChartAnalysisBloc>(), true);
      expect(sl.isRegistered<AnalysisHistoryBloc>(), true);
      expect(sl.isRegistered<QuotaBloc>(), true);
    });

    test('should create new BLoC instances for factory registrations', () {
      // arrange
      initImageAnalysisInjections();

      // act
      final bloc1 = sl<ChartAnalysisBloc>();
      final bloc2 = sl<ChartAnalysisBloc>();

      // assert - should be different instances (factory registration)
      expect(bloc1, isNot(same(bloc2)));
      expect(bloc1, isA<ChartAnalysisBloc>());
      expect(bloc2, isA<ChartAnalysisBloc>());
    });

    test('should return same repository instances for singleton registrations', () {
      // arrange
      initImageAnalysisInjections();

      // act
      final repo1 = sl<AbstractChartAnalysisRepository>();
      final repo2 = sl<AbstractChartAnalysisRepository>();

      // assert - should be same instance (singleton registration)
      expect(repo1, same(repo2));
      expect(repo1, isA<ChartAnalysisRepositoryImpl>());
    });

    test('should return same use case instances for singleton registrations', () {
      // arrange
      initImageAnalysisInjections();

      // act
      final useCase1 = sl<CreateChartAnalysisUseCase>();
      final useCase2 = sl<CreateChartAnalysisUseCase>();

      // assert - should be same instance (singleton registration)
      expect(useCase1, same(useCase2));
      expect(useCase1, isA<CreateChartAnalysisUseCase>());
    });

    test('should properly inject dependencies into BLoCs', () {
      // arrange
      initImageAnalysisInjections();

      // act
      final chartAnalysisBloc = sl<ChartAnalysisBloc>();
      final historyBloc = sl<AnalysisHistoryBloc>();
      final quotaBloc = sl<QuotaBloc>();

      // assert - BLoCs should be created successfully with dependencies
      expect(chartAnalysisBloc, isA<ChartAnalysisBloc>());
      expect(historyBloc, isA<AnalysisHistoryBloc>());
      expect(quotaBloc, isA<QuotaBloc>());

      // assert - BLoCs should be in initial state
      expect(chartAnalysisBloc.state, isA<ChartAnalysisInitial>());
      expect(historyBloc.state, isA<AnalysisHistoryInitial>());
      expect(quotaBloc.state, isA<QuotaInitial>());
    });

    test('should properly chain dependencies', () {
      // arrange
      initImageAnalysisInjections();

      // act & assert - should resolve entire dependency chain without throwing
      expect(() => sl<ChartAnalysisBloc>(), returnsNormally);
      expect(() => sl<AnalysisHistoryBloc>(), returnsNormally);
      expect(() => sl<QuotaBloc>(), returnsNormally);

      // Verify the dependency chain
      final api = sl<AbstractChartAnalysisApi>();
      final repository = sl<AbstractChartAnalysisRepository>();
      final useCase = sl<CreateChartAnalysisUseCase>();

      expect(api, isA<ChartAnalysisImplApi>());
      expect(repository, isA<ChartAnalysisRepositoryImpl>());
      expect(useCase, isA<CreateChartAnalysisUseCase>());
    });

    test('should not interfere with other registrations when reset', () {
      // arrange
      const testKey = 'test-dependency';
      sl.registerSingleton<String>('test-value', instanceName: testKey);

      // act
      initImageAnalysisInjections();
      sl.unregister<AbstractChartAnalysisApi>();

      // assert
      expect(sl.isRegistered<String>(instanceName: testKey), true);
      expect(sl.isRegistered<AbstractChartAnalysisApi>(), false);
    });

    test('should handle dependency reset and re-registration', () {
      // arrange
      initImageAnalysisInjections();
      expect(sl.isRegistered<ChartAnalysisBloc>(), true);

      // act - reset and re-register
      sl.reset();
      sl.registerSingleton<DioClient>(MockDioClient());
      sl.registerSingleton<AdInterstitialManager>(MockAdInterstitialManager());
      initImageAnalysisInjections();

      // assert
      expect(sl.isRegistered<ChartAnalysisBloc>(), true);
      expect(() => sl<ChartAnalysisBloc>(), returnsNormally);
    });
  });
}