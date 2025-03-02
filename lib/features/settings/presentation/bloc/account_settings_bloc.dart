import 'package:bloc/bloc.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:equatable/equatable.dart';

part 'account_settings_event.dart';
part 'account_settings_state.dart';

class AccountSettingsBloc
    extends Bloc<AccountSettingsEvent, AccountSettingsState> {
  final GetSessionUseCase getSessionUseCase;

  AccountSettingsBloc({required this.getSessionUseCase})
      : super(AccountSettingsInitial()) {
    on<LoadAccountSettings>((event, emit) async {
      emit(AccountSettingsLoading());
      final result = await getSessionUseCase(NoParams());
      result.fold(
        (failure) => emit(AccountSettingsError(message: failure.errorMessage)),
        (user) => emit(AccountSettingsLoaded(email: user.email ?? '')),
      );
    });
  }
}
