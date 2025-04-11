import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:dartz/dartz.dart';

class BuySubscriptionParams {
  final String productId;
  final String planId; // Identificador de tu plan en el backend

  BuySubscriptionParams({required this.productId, required this.planId});
}

class BuySubscriptionUseCase implements UseCase<void, BuySubscriptionParams> {
  final InAppPurchaseService _purchaseService;

  BuySubscriptionUseCase(this._purchaseService);

  @override
  Future<Either<Failure, void>> call(BuySubscriptionParams params) async {
    try {
      // Asegurarse de que el servicio está inicializado
      if (!_purchaseService.isAvailable) {
        await _purchaseService.initialize();
      }

      // Iniciar la compra
      await _purchaseService.buySubscription(params.productId);
      return const Right(null);
    } catch (e) {
      return Left(
          ServerFailure('Error al procesar la compra: ${e.toString()}', 400));
    }
  }
}
