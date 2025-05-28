import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/transaction/data/data_sources/abstract_transaction_api.dart';
import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';
import 'package:tradevigil/features/transaction/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final AbstractTransactionApi _transactionApi;

  TransactionRepositoryImpl(this._transactionApi);

  @override
  Future<Either<Failure, Map<String, dynamic>>> handlePurchaseFromApp(
      PurchaseDto purchaseDto) async {
    try {
      final result = await _transactionApi.handlePurchaseFromApp(purchaseDto);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }
}
