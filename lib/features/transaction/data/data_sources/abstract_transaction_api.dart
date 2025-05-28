import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';

abstract class AbstractTransactionApi {
  Future<Map<String, dynamic>> handlePurchaseFromApp(PurchaseDto purchaseDto);
}
