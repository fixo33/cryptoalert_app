import 'package:crypto_alert/data/models/alert.dart';

abstract class AbstractAlertApi {
  Future<void> createAlert(Alert alert);
  Future<List<Alert>> getAllAlerts();
  Future<Alert> getAlertById(String id);
  Future<void> updateAlert(String id, Alert alert);
  Future<void> deleteAlert(String id);
}
