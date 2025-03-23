import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/plans/domain/usecases/get_plans_usecases.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_event.dart';
import 'package:crypto_alert/features/plans/presentation/bloc/plans_state.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:crypto_alert/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/features/subscriptions/domain/usecases/change_plan_usecase.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final GetPlansUseCase getPlansUseCase;
  final GetCurrentSubscriptionUseCase getCurrentSubscriptionUseCase;
  final ChangePlanUseCase changePlanUseCase;

  PlansBloc({
    required this.getPlansUseCase,
    required this.getCurrentSubscriptionUseCase,
    required this.changePlanUseCase,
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

    on<ChangePlan>((event, emit) async {
      if (state is PlansLoaded) {
        final currentState = state as PlansLoaded;
        final failureOrSubscription = await changePlanUseCase(ChangePlanParams(
          userId: currentState.currentSubscription?.subscription.userId,
          newPlanId: event.newPlanId,
          pricingId: event.pricingId,
          paymentMethod: event.paymentMethod,
        ));
        failureOrSubscription.fold(
          (failure) async {
            emit(PlansLoaded(
              currentState.plans,
              currentSubscription: currentState.currentSubscription,
              message: 'Error al cambiar de plan: ${failure.errorMessage}',
            ));
          },
          (updatedSubscription) async {
            // Actualizamos el DTO llamando al usecase getCurrentSubscriptionUseCase
            final failureOrUpdatedSubscription =
                await getCurrentSubscriptionUseCase(NoParams());
            CurrentSubscriptionDto? updatedDto;
            failureOrUpdatedSubscription.fold(
              (failure2) => updatedDto = null,
              (dto) => updatedDto = dto,
            );
            emit(PlansLoaded(
              currentState.plans,
              currentSubscription: updatedDto,
              message: 'Plan cambiado exitosamente',
            ));
          },
        );
      }
    });
  }
}
