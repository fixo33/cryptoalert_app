import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/transaction/data/data_sources/abstract_transaction_api.dart';
import 'package:tradevigil/features/transaction/domain/model/purchase_dto.dart';
import 'package:dio/dio.dart';

class TransactionImplApi extends AbstractTransactionApi {
  final DioClient _dioClient;

  TransactionImplApi(this._dioClient);

  @override
  Future<Map<String, dynamic>> handlePurchaseFromApp(
      PurchaseDto purchaseDto) async {
    try {
      final response = await _dioClient.dio.post(
        '/transactions/purchase-from-app',
        data: purchaseDto.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Error al procesar la compra',
        e.response?.statusCode,
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
