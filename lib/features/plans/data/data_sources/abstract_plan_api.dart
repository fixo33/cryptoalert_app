import 'package:tradevigil/features/plans/domain/model/plan.dart';

abstract class AbstractPlanApi {
  Future<List<Plan>> getAllPlans();
  Future<Plan> getPlanById(String id);
}
