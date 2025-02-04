import 'package:crypto_alert/data/models/plan.dart';

// Mover a domain

abstract class PlanRepository {
  Future<List<Plan>> getAllPlans();
  Future<Plan> getPlanById(String id);
}
