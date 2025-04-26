import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AbstractAlertApi {
  Future<void> createAlert(Alert alert);
  Future<List<Alert>> getAllAlerts();
  Future<Alert> getAlertById(String id);
  Future<void> updateAlert(String id, Alert alert);
  Future<void> deleteAlert(String id);
  Future<Alert> changeAlertActiveStatus(String id, bool active); // Nuevo método

  // Nuevos métodos para endpoints paginados
  Future<PageListResponseDto<Alert>> getUserActiveAlertsPaginated(
      PaginationQueryDto paginationQueryDto);
  Future<PageListResponseDto<Alert>> getUserHistoryAlertsPaginated(
      PaginationQueryDto paginationQueryDto);
}
