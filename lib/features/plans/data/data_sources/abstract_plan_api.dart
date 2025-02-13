import 'package:crypto_alert/data/models/plan.dart';

abstract class AbstractPlanApi {
  Future<List<Plan>> getAllPlans();
  Future<Plan> getPlanById(String id);
}
