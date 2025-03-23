import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:crypto_alert/features/notifications/domain/usecases/send_test_email_usecase.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import './email_notification_event.dart';
import './email_notification_state.dart';

class EmailNotificationBloc
    extends Bloc<EmailNotificationEvent, EmailNotificationState> {
  final GetSessionUseCase getSessionUseCase;
  final SendTestEmailUseCase sendTestEmailUseCase;

  EmailNotificationBloc({
    required this.getSessionUseCase,
    required this.sendTestEmailUseCase,
  }) : super(EmailNotificationInitial()) {
    on<GetUserSessionEvent>(_onGetUserSession);
    on<SendTestEmailEvent>(_onSendTestEmail);
  }

  Future<void> _onGetUserSession(
    GetUserSessionEvent event,
    Emitter<EmailNotificationState> emit,
  ) async {
    emit(EmailNotificationLoading());
    final result = await getSessionUseCase(NoParams());

    result.fold(
      (failure) => emit(EmailNotificationError(
          message: failure.firstMessage ??
              'Error al obtener los datos del usuario')),
      (user) => emit(UserSessionLoaded(user: user)),
    );
  }

  Future<void> _onSendTestEmail(
    SendTestEmailEvent event,
    Emitter<EmailNotificationState> emit,
  ) async {
    emit(EmailNotificationLoading());
    final result = await sendTestEmailUseCase(event.email);

    result.fold(
      (failure) => emit(EmailNotificationError(
          message: failure.firstMessage ?? 'Error al enviar email de prueba')),
      (_) => emit(EmailNotificationSendSuccess()),
    );
  }
}
