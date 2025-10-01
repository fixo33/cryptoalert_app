import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/chart_analysis_impl_api.dart';
import 'package:tradevigil/features/image_analysis/data/repositories/chart_analysis_repository_impl.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/upload_and_analyze_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/quota_bloc/quota_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';

void initImageAnalysisInjections() {
  // Register Data Sources
  sl.registerSingleton<AbstractChartAnalysisApi>(
    ChartAnalysisImplApi(sl<DioClient>()),
  );

  // Register Repositories
  sl.registerSingleton<AbstractChartAnalysisRepository>(
    ChartAnalysisRepositoryImpl(sl<AbstractChartAnalysisApi>()),
  );

  // Register Use Cases
  sl.registerSingleton<CreateChartAnalysisUseCase>(
    CreateChartAnalysisUseCase(sl<AbstractChartAnalysisRepository>()),
  );

  sl.registerSingleton<UploadAndAnalyzeUseCase>(
    UploadAndAnalyzeUseCase(sl<AbstractChartAnalysisRepository>()),
  );

  sl.registerSingleton<GetAnalysisHistoryUseCase>(
    GetAnalysisHistoryUseCase(sl<AbstractChartAnalysisRepository>()),
  );

  sl.registerSingleton<GetAnalysisQuotaUseCase>(
    GetAnalysisQuotaUseCase(sl<AbstractChartAnalysisRepository>()),
  );

  sl.registerSingleton<DeleteAnalysisUseCase>(
    DeleteAnalysisUseCase(sl<AbstractChartAnalysisRepository>()),
  );

  // Register BLoCs
  sl.registerFactory<ChartAnalysisBloc>(
    () => ChartAnalysisBloc(
      createAnalysisUseCase: sl<CreateChartAnalysisUseCase>(),
      uploadAndAnalyzeUseCase: sl<UploadAndAnalyzeUseCase>(),
      getQuotaUseCase: sl<GetAnalysisQuotaUseCase>(),
      adManager: sl<AdInterstitialManager>(),
      tokenRepository: sl<TokenRepository>(),
    ),
  );

  sl.registerFactory<AnalysisHistoryBloc>(
    () => AnalysisHistoryBloc(
      getHistoryUseCase: sl<GetAnalysisHistoryUseCase>(),
      deleteAnalysisUseCase: sl<DeleteAnalysisUseCase>(),
    ),
  );

  sl.registerFactory<QuotaBloc>(
    () => QuotaBloc(
      getQuotaUseCase: sl<GetAnalysisQuotaUseCase>(),
    ),
  );

  sl.registerFactory<FavoritesBloc>(
    () => FavoritesBloc(),
  );
}