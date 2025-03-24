import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/shared/domain/models/data_request_params.dart';

abstract class AbstractAlertApi {
  Future<void> createAlert(Alert alert);
  Future<List<Alert>> getAllAlerts();
  Future<Alert> getAlertById(String id);
  Future<void> updateAlert(String id, Alert alert);
  Future<void> deleteAlert(String id);

  // Nuevos métodos para endpoints paginados
  Future<PageListResponseDto<Alert>> getUserActiveAlertsPaginated(
      PaginationQueryDto paginationQueryDto);
  Future<PageListResponseDto<Alert>> getUserHistoryAlertsPaginated(
      PaginationQueryDto paginationQueryDto);
}
