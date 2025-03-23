import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/plans/domain/model/plan.dart';
import 'package:crypto_alert/features/plans/domain/repositories/plan_repository.dart';
import 'package:dartz/dartz.dart';

class GetPlanByIdUseCase implements UseCase<Plan, String> {
  final PlanRepository planRepository;

  GetPlanByIdUseCase(this.planRepository);

  @override
  Future<Either<Failure, Plan>> call(String params) async {
    return await planRepository.getPlanById(params);
  }
}
