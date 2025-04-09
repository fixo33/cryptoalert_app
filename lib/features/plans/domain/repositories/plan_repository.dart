import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/plans/domain/model/plan.dart';
import 'package:dartz/dartz.dart';

abstract class PlanRepository {
  Future<Either<Failure, List<Plan>>> getPlans();
  Future<Either<Failure, Plan>> getPlanById(String id);
}
