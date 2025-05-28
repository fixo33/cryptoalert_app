import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';

abstract class TransactionRepository {
  Future<Either<Failure, Map<String, dynamic>>> handlePurchaseFromApp(
      PurchaseDto purchaseDto);
}
