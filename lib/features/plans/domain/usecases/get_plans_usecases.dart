import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/plans/domain/model/plan.dart';
import 'package:crypto_alert/features/plans/domain/repositories/plan_repository.dart';
import 'package:dartz/dartz.dart';

class GetPlansUseCase implements UseCase<List<Plan>, NoParams> {
  final PlanRepository planRepository;

  GetPlansUseCase(this.planRepository);

  @override
  Future<Either<Failure, List<Plan>>> call(NoParams params) async {
    return await planRepository.getPlans();
  }
}
