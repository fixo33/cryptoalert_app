import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/plans/domain/model/plan.dart';
import 'package:dartz/dartz.dart';

abstract class PlanRepository {
  Future<Either<Failure, List<Plan>>> getPlans();
  Future<Either<Failure, Plan>> getPlanById(String id);
}