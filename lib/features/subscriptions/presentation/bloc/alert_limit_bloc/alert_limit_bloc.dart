import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_alert_limit_status_usecase.dart';
import 'alert_limit_event.dart';
import 'alert_limit_state.dart';

class AlertLimitBloc extends Bloc<AlertLimitEvent, AlertLimitState> {
  final GetAlertLimitStatusUseCase getAlertLimitStatusUseCase;

  AlertLimitBloc(this.getAlertLimitStatusUseCase) : super(AlertLimitInitial()) {
    on<CheckAlertLimitEvent>((event, emit) async {
      emit(AlertLimitLoading());
      final result = await getAlertLimitStatusUseCase.call(NoParams());
      result.fold(
        (failure) => emit(AlertLimitError(failure.errorMessage)),
        (status) {
          if (status.alertsUsed >= status.alertLimit) {
            emit(AlertLimitReached(status));
          } else {
            emit(AlertLimitOk(status));
          }
        },
      );
    });
  }
}
