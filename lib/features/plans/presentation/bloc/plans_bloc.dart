import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/plans/domain/usecases/get_plans_usecases.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_event.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_state.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/change_plan_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/buy_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';

class PlansBloc extends Bloc<PlansEvent, PlansState> {
  final GetPlansUseCase getPlansUseCase;
  final GetCurrentSubscriptionUseCase getCurrentSubscriptionUseCase;
  final ChangePlanUseCase changePlanUseCase;
  final BuySubscriptionUseCase buySubscriptionUseCase;
  final InAppPurchaseService inAppPurchaseService;

  PlansBloc({
    required this.getPlansUseCase,
    required this.getCurrentSubscriptionUseCase,
    required this.changePlanUseCase,
    required this.buySubscriptionUseCase,
    required this.inAppPurchaseService,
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
        emit(PlansLoaded(
          currentState.plans,
          currentSubscription: currentState.currentSubscription,
          isProcessing: true,
        ));

        SnackbarHelper.showErrorSnackbar("Processing your plan change...");

        final purchaseToken = inAppPurchaseService.lastPurchaseToken ?? "";
        final failureOrSubscription = await changePlanUseCase(ChangePlanParams(
          userId: currentState.currentSubscription?.subscription.userId,
          newPlanId: event.newPlanId,
          pricingId: event.pricingId,
          paymentMethod: event.paymentMethod,
          purchaseToken: purchaseToken,
        ));
        failureOrSubscription.fold(
          (failure) async {
            emit(PlansLoaded(
              currentState.plans,
              currentSubscription: currentState.currentSubscription,
              message: 'Error al cambiar de plan: ${failure.errorMessage}',
              isProcessing: false,
            ));
            SnackbarHelper.showErrorSnackbar(
                "There was an error changing your plan. Please try again.");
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
              isProcessing: false,
            ));
            SnackbarHelper.showSuccessSnackbar("Plan updated successfully!");
          },
        );
      }
    });

    on<BuySubscription>((event, emit) async {
      if (state is PlansLoaded) {
        final currentState = state as PlansLoaded;
        emit(PlansLoaded(
          currentState.plans,
          currentSubscription: currentState.currentSubscription,
          isProcessingPurchase: true,
        ));

        final result = await buySubscriptionUseCase(BuySubscriptionParams(
          productId: event.productId,
          planId: event.planId,
        ));

        result.fold((failure) {
          emit(PlansLoaded(
            currentState.plans,
            currentSubscription: currentState.currentSubscription,
            message: 'Error en la compra: ${failure.errorMessage}',
            isProcessingPurchase: false,
          ));
          SnackbarHelper.showErrorSnackbar(
              "There was an error processing your purchase. Please try again.");
        }, (_) {
          emit(PlansLoaded(
            currentState.plans,
            currentSubscription: currentState.currentSubscription,
            message: null,
            isProcessingPurchase: false,
          ));
          SnackbarHelper.showSuccessSnackbar(
              "Purchase successful! Your subscription is now active.");
        });
      }
    });
  }
}
