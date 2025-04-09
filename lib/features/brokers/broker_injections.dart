import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/brokers/data/data_sources/abstract_broker_api.dart';
import 'package:tradevigil/features/brokers/data/data_sources/broker_impl_api.dart';
import 'package:tradevigil/features/brokers/data/repositories/broker_repository_impl.dart';
import 'package:tradevigil/features/brokers/domain/repositories/abstract_broker_repository.dart';
import 'package:tradevigil/features/brokers/domain/usecases/get_broker_select_options_usecase.dart';
import 'package:tradevigil/features/brokers/presentation/bloc/broker_select_options_cubit.dart';

initBrokerInjections() {
  sl.registerLazySingleton<AbstractBrokerRepository>(
      () => BrokerRepositoryImpl(sl<AbstractBrokerApi>()));

  sl.registerLazySingleton<AbstractBrokerApi>(
      () => BrokerImplApi(sl<DioClient>()));

  sl.registerLazySingleton<GetBrokerSelectOptionsUseCase>(
      () => GetBrokerSelectOptionsUseCase(sl<AbstractBrokerRepository>()));

  sl.registerFactory<BrokerSelectOptionsCubit>(
      () => BrokerSelectOptionsCubit(sl<GetBrokerSelectOptionsUseCase>()));
}
