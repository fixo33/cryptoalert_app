import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class GetCurrentSubscriptionUseCase
    implements UseCase<CurrentSubscriptionDto, NoParams> {
  final SubscriptionRepository repository;

  GetCurrentSubscriptionUseCase(this.repository);

  @override
  Future<Either<Failure, CurrentSubscriptionDto>> call(NoParams params) async {
    return await repository.getCurrentSubscription();
  }
}
