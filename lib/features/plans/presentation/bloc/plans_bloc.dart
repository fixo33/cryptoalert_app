import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/plans/domain/usecases/get_plans_usecases.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_event.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_state.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:crypto_alert/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final GetPlansUseCase getPlansUseCase;
  final GetCurrentSubscriptionUseCase getCurrentSubscriptionUseCase;

  PlansBloc({
    required this.getPlansUseCase,
    required this.getCurrentSubscriptionUseCase,
  }) : super(PlansInitial()) {
    on<LoadPlans>((event, emit) async {
      emit(PlansLoading());
      final failureOrPlans = await getPlansUseCase(NoParams());
      await failureOrPlans.fold(
        (failure) async => emit(PlansError(failure.errorMessage)),
        (plans) async {
          // Obtener suscripción actual (si existe y el usuario está logueado)
          final failureOrSubscription =
              await getCurrentSubscriptionUseCase(NoParams());
          CurrentSubscriptionDto? subscription;
          failureOrSubscription.fold(
            (failure) => subscription = null,
            (dto) => subscription = dto,
          );
          emit(PlansLoaded(plans, currentSubscription: subscription));
        },
      );
    });
  }
}
