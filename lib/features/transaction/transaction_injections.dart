import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/transaction/data/data_sources/abstract_transaction_api.dart';
import 'package:tradevigil/features/transaction/data/data_sources/transaction_impl_api.dart';
import 'package:tradevigil/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:tradevigil/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:tradevigil/features/transaction/domain/usecases/handle_purchase_from_app_usecase.dart';

void initTransactionInjections() {
  sl.registerLazySingleton<AbstractTransactionApi>(
      () => TransactionImplApi(sl<DioClient>()));

  sl.registerLazySingleton<TransactionRepository>(
      () => TransactionRepositoryImpl(sl<AbstractTransactionApi>()));

  sl.registerLazySingleton<HandlePurchaseFromAppUseCase>(
      () => HandlePurchaseFromAppUseCase(sl<TransactionRepository>()));
}
