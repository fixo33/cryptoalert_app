import 'package:bloc/bloc.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/features/auth/domain/usecases/register_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

part '../events/signup_event.dart';
part '../states/signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final RegisterUseCase registerUseCase;

  SignupBloc({required this.registerUseCase}) : super(SignupInitial()) {
    on<SignupSubmitted>((event, emit) async {
      emit(SignupLoading());
      final Either<Failure, AuthResponse> result = await registerUseCase(
          RegisterParams(
              email: event.email,
              password: event.password,
              acceptedTerms: event.acceptedTerms));
      result.fold(
        (failure) => emit(SignupFailure(message: failure.firstMessage)),
        (authResponse) => emit(SignupSuccess(authResponse: authResponse)),
      );
    });
  }
}
