import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/plans/domain/model/plan.dart';
import 'package:crypto_alert/features/plans/data/data_sources/abstract_plan_api.dart';
import 'package:crypto_alert/features/plans/domain/repositories/plan_repository.dart';
import 'package:dartz/dartz.dart';

class PlanRepositoryImpl implements PlanRepository {
  final AbstractPlanApi _planApi;

  PlanRepositoryImpl(this._planApi);

  @override
  Future<Either<Failure, Plan>> getPlanById(String id) async {
    try {
      final result = await _planApi.getPlanById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, List<Plan>>> getPlans() async {
    try {
      final result = await _planApi.getAllPlans();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    }
  }
}
