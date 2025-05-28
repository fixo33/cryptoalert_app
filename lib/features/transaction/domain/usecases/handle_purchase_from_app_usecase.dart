import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';
import 'package:tradevigil/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';

class HandlePurchaseFromAppUseCase
    extends UseCase<Map<String, dynamic>, PurchaseDto> {
  final TransactionRepository transactionRepository;

  HandlePurchaseFromAppUseCase(this.transactionRepository);

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(PurchaseDto params) async {
    return await transactionRepository.handlePurchaseFromApp(params);
  }
}
