import 'package:bloc/bloc.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:crypto_alert/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:equatable/equatable.dart';

part 'account_settings_event.dart';
part 'account_settings_state.dart';

class AccountSettingsBloc
    extends Bloc<AccountSettingsEvent, AccountSettingsState> {
  final GetSessionUseCase getSessionUseCase;
  final GetCurrentSubscriptionUseCase getCurrentSubscriptionUseCase;

  AccountSettingsBloc({
    required this.getSessionUseCase,
    required this.getCurrentSubscriptionUseCase,
  }) : super(AccountSettingsInitial()) {
    on<LoadAccountSettings>((event, emit) async {
      emit(AccountSettingsLoading());
      final sessionResult = await getSessionUseCase(NoParams());
      final subscriptionResult =
          await getCurrentSubscriptionUseCase(NoParams());
      sessionResult.fold(
        (failure) => emit(AccountSettingsError(message: failure.errorMessage)),
        (user) {
          final plan = subscriptionResult.fold((failure) => 'No contratado',
              (subscription) => subscription.subscription.plan.name);
          emit(AccountSettingsLoaded(email: user.email ?? '', plan: plan));
        },
      );
    });
  }
}
