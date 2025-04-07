import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:dartz/dartz.dart';

class RestorePurchasesUseCase implements UseCase<void, NoParams> {
  final InAppPurchaseService _purchaseService;

  RestorePurchasesUseCase(this._purchaseService);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    try {
      await _purchaseService.restorePurchases();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString(), 400));
    }
  }
}
