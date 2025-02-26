import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/pairs/data/data_sources/abstract_pair_api.dart';
import 'package:crypto_alert/features/pairs/data/data_sources/pair_impl_api.dart';
import 'package:crypto_alert/features/pairs/data/repositories/pair_repository_impl.dart';
import 'package:crypto_alert/features/pairs/domain/repositories/abstract_pair_repository.dart';
import 'package:crypto_alert/features/pairs/domain/usecases/get_pairs_with_asset_image_usecase.dart';
import 'package:crypto_alert/features/pairs/presentation/bloc/pair_select_options_cubit.dart';

void initPairInjections() {
  sl.registerLazySingleton<AbstractPairApi>(() => PairImplApi(sl<DioClient>()));
  sl.registerLazySingleton<AbstractPairRepository>(
      () => PairRepositoryImpl(sl<AbstractPairApi>()));
  sl.registerLazySingleton<GetPairsWithAssetImageUseCase>(
      () => GetPairsWithAssetImageUseCase(sl<AbstractPairRepository>()));
  sl.registerFactory<PairSelectOptionsCubit>(() =>
      PairSelectOptionsCubit(useCase: sl<GetPairsWithAssetImageUseCase>()));
}
