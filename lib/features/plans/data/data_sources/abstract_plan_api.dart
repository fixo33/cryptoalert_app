import 'package:crypto_alert/features/plans/domain/model/plan.dart';

abstract class AbstractPlanApi {
  Future<List<Plan>> getAllPlans();
  Future<Plan> getPlanById(String id);
}
